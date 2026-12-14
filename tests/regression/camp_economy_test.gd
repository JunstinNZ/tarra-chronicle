extends SceneTree
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): run.call_deferred()
func settle():
	await process_frame
	await process_frame
	var start = Time.get_ticks_msec()
	while root.get_node("GameSession").loading and Time.get_ticks_msec()-start<30000: await process_frame
	check(not root.get_node("GameSession").loading,"Camp/battle transition completes")
func run():
	var session = root.get_node("GameSession")
	check(CampaignEconomy.commit({"version":1,"economy_version":1,"gold":1000,"unit_xp":{},"cleared":[],"tutorial_completed":true,"skill_fragments":{}}),"Create isolated economy fixture")
	session.open_hub()
	await settle()
	var camp = current_scene
	check(camp.name=="CampScreen" and camp.party.size()==6,"Editable camp has six party tiles")
	var kain: UnitDefinition = camp.party[0]
	camp.unit_details.show_unit(camp._details_model(0))
	check(camp.unit_details.content.get_node("SkillsScroll/Skills").get_child_count()==2,"New party sheet shows only basic action and learned Link1")
	check(not camp.unit_details.content.get_node("Header/Identity/Status").visible,"Healthy sheet omits weapon and element metadata")
	check(camp.unit_details.content.get_node("Header/Identity/Type").text=="ALLY · Sword","Sheet identity omits footprint metadata")
	camp.unit_details.close()
	camp._select(4)
	check("Cleric" in camp.body.get_node("Summary/Row/Info/Identity").text,"Walter's class display is Cleric, without changing the Holy element")
	camp._select(0)
	var base_attack = kain.attack
	camp._training()
	check(camp.get_node("Dialog").visible,"Training requires explicit purchase confirmation")
	camp._cancel()
	check(CampaignEconomy.read().gold==1000,"Cancel spends nothing")
	camp._training()
	camp._purchase()
	camp._purchase()
	var data = CampaignEconomy.read()
	var rules = CampaignEconomy.RULES
	# Expectations derive from the authored shop Resource so tuning camp_shop.tres does not require test edits.
	var trained_level: int = ProgressionRules.level_for_xp(rules.training_xp)
	var trained_cost: int = rules.training_cost+rules.training_cost_per_level*(trained_level-1)
	check(data.gold==1000-rules.training_cost and int(data.unit_xp[str(kain.unit_key)])==rules.training_xp,"Training pays once and grants selected-unit XP")
	check(data.unit_xp.size()==1 and trained_level>1 and camp._details_model(0).level==trained_level,"Other allies do not gain training XP")
	check(CampaignEconomy.training_cost(data,kain)==trained_cost and trained_cost>rules.training_cost,"Level two training costs more than level one")
	camp._training()
	check(camp.pending_cost==125 and camp.dialog.get_node("Buy").text=="Buy for 125 G","Confirmation displays the current unit's actual charge")
	camp._cancel()
	var before_stale_quote = FileAccess.get_file_as_bytes(CampaignEconomy.SAVE_PATH)
	check(not CampaignEconomy.purchase(kain,-1,100) and FileAccess.get_file_as_bytes(CampaignEconomy.SAVE_PATH)==before_stale_quote,"A stale training quote cannot charge a higher amount silently")
	var expected_prices: Array = []
	for owned in range(3):
		var multiplier: float = 1.0+rules.fragment_cost_per_level*(trained_level-1)+rules.fragment_cost_per_owned*owned
		expected_prices.append(ceili(float(rules.link_2_fragment_cost)*multiplier/10.0)*10)
	var gold_after_fragments: int = 1000-rules.training_cost-expected_prices[0]-expected_prices[1]-expected_prices[2]
	check(kain.attack==base_attack,"Training never mutates shared definitions")
	for i in range(3):
		if i==1:
			var before_stale_fragment = FileAccess.get_file_as_bytes(CampaignEconomy.SAVE_PATH)
			check(not CampaignEconomy.purchase(kain,1,expected_prices[0]) and FileAccess.get_file_as_bytes(CampaignEconomy.SAVE_PATH)==before_stale_fragment,"A stale fragment quote cannot charge an escalated price")
		check(CampaignEconomy.fragment_cost(CampaignEconomy.read(),kain,1)==expected_prices[i] and (i==0 or expected_prices[i]>expected_prices[i-1]),"Fragment cost rises with selected unit level and owned pieces")
		check(CampaignEconomy.purchase(kain,1),"Purchase one skill fragment")
	data = CampaignEconomy.read()
	check(data.gold==gold_after_fragments and CampaignEconomy.unlocked(data,kain,1),"Escalating prices debit correctly and unlock selected unit/skill")
	camp._refresh()
	camp.unit_details.show_unit(camp._details_model(0))
	check(camp.unit_details.content.get_node("SkillsScroll/Skills").get_child_count()==3,"Learned Link2 appears after purchase")
	camp.unit_details.close()
	check(not CampaignEconomy.unlocked(data,camp.party[1],1),"Another ally remains locked")
	check(not CampaignEconomy.purchase(kain,1) and CampaignEconomy.read().gold==gold_after_fragments,"Learned skill cannot charge again")
	var low_data = data.duplicate(true)
	low_data.unit_xp[str(kain.unit_key)]=0
	low_data.skill_fragments.clear()
	var previous_training = 0
	var previous_fragment = 0
	for level in range(1,31):
		low_data.unit_xp[str(kain.unit_key)]=ProgressionRules.total_for_level(level)
		var training_price = CampaignEconomy.training_cost(low_data,kain)
		var fragment_price = CampaignEconomy.fragment_cost(low_data,kain,1)
		check(training_price>previous_training and fragment_price>previous_fragment,"Both prices increase across the full level range")
		previous_training=training_price
		previous_fragment=fragment_price
	check(CampaignEconomy.training_cost(data,camp.party[1])==100,"Training another level one ally keeps its own lower price")
	data.gold=0
	CampaignEconomy.commit(data)
	var bytes = FileAccess.get_file_as_bytes(CampaignEconomy.SAVE_PATH)
	check(not CampaignEconomy.purchase(kain) and FileAccess.get_file_as_bytes(CampaignEconomy.SAVE_PATH)==bytes,"Insufficient funds leave save byte-identical")
	camp._refresh()
	camp._depart()
	await settle()
	var battle = current_scene
	check(battle.progress.economy_enabled,"Campaign battle uses gold rewards")
	var ally: Dictionary = battle.units[battle._by_id(0)]
	check(ally.skills[1].effect!=SkillDefinition.Effect.NONE and ally.skills[2].effect==SkillDefinition.Effect.NONE,"Battle uses only purchased link skills")
	var xp_before = battle.progress.unit_xp.duplicate(true)
	var enemy: Dictionary = battle.units.filter(func(u):return u.enemy)[0]
	battle.snapshot={"fixture":true}
	battle._hurt(enemy.id,99999)
	var gold = CampaignEconomy.read().gold
	check(gold==CampaignEconomy.kill_gold(enemy.definition,1) and battle.snapshot.is_empty(),"Kill gold commits and blocks pre-reward Undo")
	battle.progress.award_enemy(enemy)
	check(CampaignEconomy.read().gold==gold,"Same enemy pays once")
	var summon = enemy.duplicate(true)
	summon.id=9000
	summon.summoned=true
	battle.progress.award_enemy(summon)
	check(CampaignEconomy.read().gold==gold,"Summoned enemies cannot farm gold")
	battle.wave=battle.waves.size()
	battle.progress.award_wave()
	var first_gold = CampaignEconomy.read().gold
	check(first_gold==gold+CampaignEconomy.wave_gold(1)+CampaignEconomy.clear_gold(1,true),"First clear grants wave, clear and first-clear bonus")
	battle.progress.award_wave()
	check(CampaignEconomy.read().gold==first_gold,"Same clear cannot pay twice")
	check(battle.progress.unit_xp==xp_before,"Kills and clears grant no direct XP in economy mode")
	check(CampaignEconomy.read().skill_fragments==data.skill_fragments,"Battle saves preserve purchased ownership")
	session.open_hub()
	await settle()
	check(current_scene._details_model(0).level==trained_level and session.hub_stage==2,"Earned level and next stage persist through camp return")
	check(current_scene.body.get_node("Journey/Row/Text/Stage").item_count==2,"Cleared stages remain replayable for gold")
	# Legacy migration preserves XP and all already available skill slots.
	var legacy = {"version":1,"unit_xp":{str(kain.unit_key):300},"cleared":["stage_001"],"tutorial_completed":true}
	CampaignEconomy.commit(legacy)
	session.open_hub()
	await settle()
	data = CampaignEconomy.read()
	check(int(data.unit_xp[str(kain.unit_key)])==300 and data.cleared==legacy.cleared,"Migration preserves earned progression")
	check(CampaignEconomy.unlocked(data,kain,2) and data.gold==0,"Existing players retain authored skills without invented gold")
	current_scene._options()
	check(paused,"Camp options pause and remain usable")
	current_scene.get_node("Options").close()
	check(not paused,"Closing options releases pause")
	print("CAMP / GOLD / PURCHASES / SKILL OWNERSHIP / MIGRATION: %d failures" % failures)
	quit(1 if failures else 0)
