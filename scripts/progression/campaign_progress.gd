extends Node

const SAVE_PATH = "user://campaign_progress_v1.json"
var unit_xp: Dictionary = {}
var cleared: Array = []
var paid_waves: Dictionary = {}
var encounter: String = ""
var tutorial_completed: bool = false
var loaded: bool = false
var economy_enabled: bool = false
var gold: int = 0
var encounter_rewards: Dictionary = {"kills":0,"waves":0,"clear":0,"first_clear":0}
var battle: Node

func initialize(owner_battle: Node):
	battle = owner_battle
	if loaded: return
	loaded = true
	if not battle.progression_enabled or not FileAccess.file_exists(SAVE_PATH): return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not data is Dictionary or data.get("version") != 1: return
	economy_enabled = data.get("economy_version",0)==1
	gold = maxi(0,int(data.get("gold",0)))
	tutorial_completed = bool(data.get("tutorial_completed",false))
	if data.get("unit_xp") is Dictionary:
		for key in data.unit_xp:
			if typeof(data.unit_xp[key]) in [TYPE_FLOAT,TYPE_INT]: unit_xp[str(key)] = clampi(int(data.unit_xp[key]),0,ProgressionRules.total_for_level(30))
	if data.get("cleared") is Array:
		for key in data.cleared:
			if key is String and key not in cleared: cleared.append(key)

func resume_stage(campaign: CampaignDefinition) -> StageDefinition:
	var ordered: Array[StageDefinition] = campaign.stages.duplicate()
	ordered.sort_custom(func(a: StageDefinition, b: StageDefinition): return a.stage_number < b.stage_number)
	for stage in ordered:
		if str(stage.stage_key) not in cleared: return stage
	# A completed campaign replays its last authored stage.
	return ordered.back() if not ordered.is_empty() else null

func begin_encounter():
	encounter = str(Time.get_ticks_usec())
	paid_waves.clear()
	encounter_rewards = {"kills":0,"waves":0,"clear":0,"first_clear":0}
	refresh_wallet()

func refresh_wallet():
	battle.get_node("BattleRewards").update_wallet(gold,encounter_rewards,encounter,battle.progression_enabled and economy_enabled)

func credit_gold(amount: int, category: String):
	gold += amount
	encounter_rewards[category] = int(encounter_rewards.get(category,0))+amount
	refresh_wallet()

func level_for(definition: UnitDefinition) -> int:
	if not battle.progression_enabled: return definition.base_level
	return maxi(definition.base_level,ProgressionRules.level_for_xp(int(unit_xp.get(str(definition.unit_key),0))))

func award_wave():
	if not battle.progression_enabled: return
	if economy_enabled:
		var key = "wave/%s/%s" % [battle.active_stage.stage_key,battle.waves[battle.wave-1].wave_key]
		if paid_waves.has(key): return
		paid_waves[key] = true
		credit_gold(CampaignEconomy.wave_gold(battle.stage_number),"waves")
		if battle.wave==battle.waves.size():
			var first = str(battle.active_stage.stage_key) not in cleared
			var base: int = CampaignEconomy.clear_gold(battle.stage_number,false)
			credit_gold(base,"clear")
			if first: credit_gold(CampaignEconomy.clear_gold(battle.stage_number,true)-base,"first_clear")
			if first: cleared.append(str(battle.active_stage.stage_key))
		battle.snapshot.clear()
		save()
		return
	var amount: int = battle.waves[battle.wave-1].reward_xp
	award(amount,"wave/%s/%s" % [battle.active_stage.stage_key,battle.waves[battle.wave-1].wave_key])
	if battle.wave == battle.waves.size() and str(battle.active_stage.stage_key) not in cleared:
		cleared.append(str(battle.active_stage.stage_key))
		save()

func award_enemy(unit: Dictionary):
	if unit.enemy and unit.definition != null and not unit.get("summoned",false):
		if economy_enabled:
			if not battle.progression_enabled: return
			var key = "enemy/%s/%d/%d" % [battle.active_stage.stage_key,battle.wave,unit.id]
			if paid_waves.has(key): return
			paid_waves[key] = true
			var amount: int = CampaignEconomy.kill_gold(unit.definition,battle.stage_number)
			credit_gold(amount,"kills")
			battle.effects_layer.spawn({"kind":"gold","p":battle._center(unit.p,unit.size),"number_offset":Vector2(0,-28),"color":Color("f0cd70"),"text":"+%d G" % amount,"font_size":27,"max":1.05})
			battle.snapshot.clear()
			save()
			return
		award(unit.definition.xp_reward,"enemy/%s/%d/%d" % [battle.active_stage.stage_key,battle.wave,unit.id])

func award(amount: int, key: String):
	if not battle.progression_enabled: return
	if paid_waves.has(key): return
	paid_waves[key] = true
	for entry in battle._party_setup:
		var unit_key := str(entry.definition.unit_key)
		unit_xp[unit_key] = mini(ProgressionRules.total_for_level(30),int(unit_xp.get(unit_key,0))+amount)
		var index: int = battle._by_id(entry.id)
		if index < 0: continue
		var model: Dictionary = battle.units[index]
		var old_max: int = model.max_hp
		var old_hp: int = model.hp
		ProgressionRules.apply(model,level_for(entry.definition))
		model["xp"] = unit_xp[unit_key]
		model.hp = mini(model.max_hp,old_hp+model.max_hp-old_max) if old_hp>0 else 0
	# Reward commits are a boundary: an old Undo cannot replay a rewarded wave.
	battle.snapshot.clear()
	save()

func save():
	if economy_enabled:
		var data = CampaignEconomy.read()
		data.merge({"version":1,"economy_version":1,"gold":gold,"unit_xp":unit_xp,"cleared":cleared,"tutorial_completed":tutorial_completed},true)
		if not CampaignEconomy.commit(data): push_warning("Could not save campaign economy.")
		return
	var temp_path := SAVE_PATH+".tmp"
	var file := FileAccess.open(temp_path,FileAccess.WRITE)
	if file == null:
		push_warning("Could not save campaign progress.")
		return
	file.store_string(JSON.stringify({"version":1,"unit_xp":unit_xp,"cleared":cleared,"tutorial_completed":tutorial_completed}))
	file.close()
	var error := DirAccess.rename_absolute(temp_path,SAVE_PATH)
	if error != OK: push_warning("Could not commit campaign progress.")
