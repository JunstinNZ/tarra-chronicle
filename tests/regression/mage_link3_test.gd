extends SceneTree
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	var b = load("res://tests/tools/instant_battle.tscn").instantiate()
	root.add_child(b)
	await process_frame
	b.set_process(false)
	b.effects_layer.set_script(load("res://tests/tools/quiet_effects.gd"))
	CampaignEconomy.commit({"version":1,"economy_version":1,"gold":5000,"unit_xp":{},"skill_fragments":{},"cleared":[]})
	for key in ["lucian","guard"]:
		var definition: UnitDefinition = load("res://data/units/allies/"+key+".tres")
		check(not CampaignEconomy.unlocked(CampaignEconomy.read(),definition,2),"New Mage Link3 is initially locked")
		for piece in range(3): check(CampaignEconomy.purchase(definition,2),"Mage Link3 fragments are purchasable")
		check(CampaignEconomy.unlocked(CampaignEconomy.read(),definition,2),"Three fragments learn Mage Link3")
		var before := CampaignEconomy.read()
		check(not CampaignEconomy.purchase(definition,2) and CampaignEconomy.read()==before,"Learned Mage Link3 cannot charge again")
		var owner = b._unit(0,"Attacker",Vector2i(2,2),false,1000,0,-1)
		var caster = b._from_definition(1,definition,Vector2i(2,5),false)
		caster.matk = 100
		var target = b._unit(100,"Far target",Vector2i(2,7),true,1000,0,-1)
		target.mdef = 0
		target.element = SkillDefinition.Element.NONE
		var off_axis = b._unit(101,"Off axis",Vector2i(3,3),true,1000,0,-1)
		b.units = [owner,caster,target,off_axis]
		var context := {"leaders":[0,2],"participants":[0,1,2,3,4],"owners":{0:0,1:0,2:2,3:0,4:0},"edges":[]}
		var group := {"leaders":[0,2],"victims":[100]}
		var ability: SkillDefinition = definition.link_skill_3
		check(CombatRules.unlocked_link_slots(context,caster.id)==3,"Three same-side Linkers permit slot3")
		b.combat_log.clear()
		await b._perform_links(group,context,[{"caster":1,"skill":ability,"link_count":3}],false)
		check(target.hp>=890 and target.hp<=910,"Actual Mage Link3 damages far cross target at MATK x1")
		check(off_axis.hp==1000 and owner.hp==1000,"Actual Mage Link3 excludes off-axis targets and allied origin")
		for locale in ["en","ko","zh_TW","es","pt_BR"]:
			root.get_node("LanguageSettings").set_language(locale,false)
			check(locale=="en" or GameText.text(ability.display_name)!=ability.display_name,"Mage Link3 names translate in supported languages")
	b.queue_free()
	await process_frame
	print("MAGE LINK3 PURCHASE / DAMAGE / LOCALIZATION: %d failures" % failures)
	quit(1 if failures else 0)
