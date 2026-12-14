extends SceneTree

# Reproducible real-move heuristic, not an optimal player or measured human win rate.
var b
var results: Array = []
var seed_count := 3
var seed_base := 1000
var offsets: Array = [-2,0,2]
var enemy_offsets: Array = [0]
var progression_mode := false
var economy_mode := false
var no_links := false
var turn_cap := 100
var output_path := "res://docs/simulation/campaign_balance.json"

func _initialize(): run.call_deferred()

func paths_for(unit: Dictionary) -> Dictionary:
	var paths: Dictionary = {unit.p:[]}
	var queue: Array = [unit.p]
	var cursor := 0
	while cursor<queue.size():
		var p: Vector2i = queue[cursor]
		cursor += 1
		if paths[p].size()>=10: continue
		for d in b.DIRS:
			var next: Vector2i = p+d
			if not b._inside(next) or next in b.board.blocked_cells or paths.has(next): continue
			var index: int = b._at(next)
			if index>=0 and b.units[index].enemy: continue
			paths[next] = paths[p]+[next]
			queue.append(next)
	return paths

func score(models: Array, warnings: Array) -> float:
	var damage: Dictionary = {}
	var total := 0.0
	var groups: Array = PincerRules.build(models,false,6,8,[])
	for group in groups:
		var context: Dictionary = LinkRules.build(models,group.leaders,false,6,8,[])
		var activations: Array = []
		for id in context.participants:
			var caster: Dictionary = models.filter(func(u): return u.id==id)[0]
			for slot in range(mini(CombatRules.unlocked_link_slots(context,id),caster.skills.size())):
				var skill: SkillDefinition = caster.skills[slot]
				if skill.effect!=SkillDefinition.Effect.NONE: activations.append({"caster":id,"skill":skill})
		for id in group.leaders:
			var caster: Dictionary = models.filter(func(u): return u.id==id)[0]
			if BasicAttackRules.healing(caster): continue
			caster = CombatRules.pincer_caster(caster,activations)
			for target_id in BasicAttackRules.pincer_targets(models,caster,group.victims):
				var target: Dictionary = models.filter(func(u): return u.id==target_id)[0]
				damage[target_id] = damage.get(target_id,0)+CombatRules.damage(caster,target,1.0,BasicAttackRules.magical(caster),1.0,BasicAttackRules.profile(caster))
		for activation in activations:
			var skill: SkillDefinition = activation.skill
			if skill.effect not in [SkillDefinition.Effect.PHYSICAL_DAMAGE,SkillDefinition.Effect.MAGIC_DAMAGE]: continue
			var caster: Dictionary = CombatRules.pincer_caster(models.filter(func(u): return u.id==activation.caster)[0],activations)
			for id in CombatRules.targets(models,caster,skill,context.participants,group.victims,context):
				var target: Dictionary = models.filter(func(u): return u.id==id)[0]
				damage[id] = damage.get(id,0)+CombatRules.damage(caster,target,skill.power,skill.effect==SkillDefinition.Effect.MAGIC_DAMAGE,1.0,skill)
	for target in models:
		if target.enemy:
			total += minf(target.hp,damage.get(target.id,0))*3.0
			if damage.get(target.id,0)>=target.hp: total += 40.0
		else:
			var nearest := 100
			for enemy in models:
				if enemy.enemy: nearest = mini(nearest,absi(target.p.x-enemy.p.x)+absi(target.p.y-enemy.p.y))
			total -= nearest*0.7
			if target.p in warnings: total -= 10.0+(1.0-float(target.hp)/target.max_hp)*25.0
	return total

func choose_move() -> Dictionary:
	var warnings: Array = []
	for unit in b.units:
		if b.encounter_director.handles(unit): warnings.append_array(b.encounter_director.intent(unit).cells)
		elif unit.enemy and BossRules.is_king(unit): warnings.append_array(b.enemy_ai.king_intent(unit).cells)
		elif b.enemy_ai.is_teacher(unit): warnings.append_array(b.enemy_ai.teacher_intent(unit).cells)
	var originals: Array = b.units.duplicate(true)
	var best := {"id":-1,"path":[],"score":score(originals,warnings)}
	for unit in originals:
		if not StatusRules.can_control(unit): continue
		var paths: Dictionary = paths_for(unit)
		for destination in paths:
			if paths[destination].is_empty(): continue
			var models: Array = originals.duplicate(true)
			var actor: Dictionary = models.filter(func(u): return u.id==unit.id)[0]
			for cell in paths[destination]:
				for other in models:
					if other.id!=actor.id and other.p==cell: other.p = actor.p
				actor.p = cell
			var value: float = score(models,warnings)-paths[destination].size()*0.04
			if value>best.score: best = {"id":unit.id,"path":paths[destination],"score":value}
	return best

func micro_report() -> Array:
	var rows: Array = []
	for stage in b.campaign.stages:
		for offset in [-2,0,2]:
			var level: int = clampi(stage.recommended_level+offset,1,30)
			for wave in stage.waves:
				for definition in wave.enemies:
					var enemy: Dictionary = b._from_definition(100,definition,Vector2i.ZERO,true)
					ProgressionRules.apply(enemy,maxi(wave.enemy_level,level) if stage.scale_to_party else wave.enemy_level)
					enemy.max_hp = roundi(enemy.max_hp*wave.hp_multiplier)
					enemy.atk = roundi(enemy.atk*wave.offense_multiplier)
					enemy.matk = roundi(enemy.matk*wave.offense_multiplier)
					var attacker := {"atk":0,"matk":0,"weapon":SkillDefinition.Weapon.NONE,"element":SkillDefinition.Element.NONE}
					var physical: Array = []
					for data in b.unit_catalog.slice(0,6):
						if data.role not in [UnitDefinition.Role.SWORD,UnitDefinition.Role.AXE,UnitDefinition.Role.BOW]: continue
						var model: Dictionary = b._from_definition(0,data,Vector2i.ZERO,false)
						ProgressionRules.apply(model,level)
						physical.append(model.atk)
					attacker.atk = roundi(float(physical.reduce(func(a,v): return a+v,0))/physical.size())
					var pair: int = 2*CombatRules.damage(attacker,enemy,1.0,false,1.0)
					rows.append({"stage":stage.stage_number,"wave":str(wave.wave_key),"enemy":str(definition.unit_key),"party_level":level,"enemy_level":enemy.level,"hp":enemy.max_hp,"neutral_pair_damage":pair,"neutral_pair_pincers":ceili(float(enemy.max_hp)/maxi(1,pair)),"boss":definition.is_boss})
	return rows

func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed-base="): seed_base=int(arg.get_slice("=",1))
		if arg=="--no-links": no_links = true
		if arg=="--progression": progression_mode = true
		if arg=="--economy": economy_mode = true
		if arg.begins_with("--seeds="): seed_count = maxi(1,int(arg.get_slice("=",1)))
		if arg.begins_with("--offsets="):
			offsets = []
			for value in arg.get_slice("=",1).split(","): offsets.append(int(value))
		if arg.begins_with("--enemy-offsets="):
			enemy_offsets = []
			for value in arg.get_slice("=",1).split(","): enemy_offsets.append(int(value))
		if arg.begins_with("--output="): output_path = arg.get_slice("=",1)
		if arg.begins_with("--turn-cap="): turn_cap = maxi(1,int(arg.get_slice("=",1)))
	b = load("res://tests/tools/instant_battle.tscn").instantiate()
	root.add_child(b)
	await process_frame
	b.set_process(false)
	b.effects_layer.set_script(load("res://tests/tools/quiet_effects.gd"))
	AudioServer.set_bus_mute(0,true)
	if progression_mode:
		await live_campaigns()
		b.queue_free()
		await process_frame
		quit()
		return
	var micro: Array = micro_report()
	var ally_baselines: Array = []
	for data in b.unit_catalog.slice(0,6):
		var unit: Dictionary = b._from_definition(0,data,Vector2i.ZERO,false)
		var target := {"def":24,"mdef":24,"element":0,"weapon":0}
		ally_baselines.append({"key":str(data.unit_key),"hp":unit.max_hp,"atk":unit.atk,"matk":unit.matk,"neutral_basic":CombatRules.damage(unit,target,1.0,BasicAttackRules.magical(unit),1.0,BasicAttackRules.profile(unit)),"link_heal_power_1":unit.matk if data.role==UnitDefinition.Role.HOLY else 0})
	for stage in b.campaign.stages:
		for offset in offsets:
			for enemy_offset in enemy_offsets:
				for seed_index in range(seed_count):
					b.stage_number = stage.stage_number
					b.active_stage = stage
					var private_waves: Array[WaveDefinition] = []
					b.waves = private_waves
					for original in stage.waves:
						var wave_data: WaveDefinition = original.duplicate()
						wave_data.enemy_level = clampi(original.enemy_level+int(enemy_offset),1,30)
						b.waves.append(wave_data)
					b.start_wave = 1
					b.test_party_level = clampi(stage.recommended_level+int(offset),1,30)
					# Formation and initial AI intent must consume the same seeded stream.
					b.rng.seed = seed_base+seed_index
					b._restart(false)
					var turns := 0
					var blocked_moves := 0
					var min_allies := 6
					var wave_turns: Dictionary = {}
					var healing := 0
					var received := 0
					while not b.ended and turns<turn_cap:
						if no_links:
							for model in b.units:
								if not model.enemy: model.skills=[]
						var move: Dictionary = choose_move()
						if move.id>=0:
							var index: int = b._by_id(move.id)
							b._begin(b.units[index].p)
							for cell in move.path:
								if not b._try_drag_step(cell): blocked_moves += 1
							b.last_mover_id = move.id
							b.dragging = false
							b.selected = -1
						var active_wave: int = b.wave
						if no_links:
							for model in b.units:
								if not model.enemy: model.skills=[]
						await b._resolve_turn()
						wave_turns[active_wave] = int(wave_turns.get(active_wave,0))+1
						for event in b.combat_log:
							if event.kind in ["heal","regen"]: healing += int(event.amount)
							if event.kind in ["attack","encounter_hit","boss_physical","boss_magic"] and event.get("target",100)>=0 and event.get("target",100)<100: received += int(event.amount)
						turns += 1
						min_allies = mini(min_allies,b.units.filter(func(u): return not u.enemy and u.hp>0).size())
						await process_frame
					var row := {"stage":stage.stage_number,"party_level":b.test_party_level,"links_enabled":not no_links,"level_offset":offset,"enemy_offset":enemy_offset,"wave_actions":wave_turns,"healing":healing,"incoming_logged_damage":received,"seed":seed_base+seed_index,"cleared":b.is_victory(),"wave_reached":b.wave,"turns":turns,"survivors":b.units.filter(func(u): return not u.enemy).size(),"minimum_allies":min_allies,"blocked_moves":blocked_moves}
					results.append(row)
					print(JSON.stringify(row))
					var file := FileAccess.open(output_path,FileAccess.WRITE)
					file.store_string(JSON.stringify({"method":"real one-unit cardinal drag/swap heuristic; animations bypassed; fixed-level independent stages; not human win rates","ally_baselines":ally_baselines,"micro":micro,"runs":results},"\t"))
	b.queue_free()
	await process_frame
	quit()

func live_campaigns():
	var campaigns: Array = []
	for seed_index in range(seed_count):
		b.progression_enabled = true
		b.test_party_level = 0
		b.progress.unit_xp.clear()
		b.progress.economy_enabled = economy_mode
		b.progress.gold = 0
		if economy_mode:
			CampaignEconomy.commit({"version":1,"economy_version":1,"gold":0,"skill_fragments":{},"unit_xp":{},"cleared":[],"tutorial_completed":true})
		b.progress.cleared.clear()
		b.progress.paid_waves.clear()
		b.stage_number = 1
		b.active_stage = b.campaign.find_stage(1)
		b.waves = b.active_stage.waves.duplicate()
		b.start_wave = 1
		b.rng.seed = seed_base+seed_index
		b._restart(false)
		var stages: Array = []
		for stage in b.campaign.stages:
			var starting_level: int = b.progress.level_for(b.unit_catalog[0])
			var actions := 0
			var retries := 0
			while true:
				while not b.ended and actions<turn_cap*2:
					var move: Dictionary = choose_move()
					if move.id>=0:
						b._begin(b.units[b._by_id(move.id)].p)
						for cell in move.path: b._try_drag_step(cell)
						b.last_mover_id = move.id
						b.dragging = false
						b.selected = -1
					await b._resolve_turn()
					actions += 1
					await process_frame
				if b.is_victory(): break
				if retries>=1 or actions>=turn_cap*2: break
				retries += 1
				if economy_mode: shop(stage.recommended_level)
				b._restart(false)
			var cleared: bool = b.is_victory()
			stages.append({"stage":stage.stage_number,"start_level":starting_level,"end_level":b.progress.level_for(b.unit_catalog[0]),"cleared":cleared,"actions":actions,"retries":retries,"survivors":b.units.filter(func(u): return not u.enemy).size(),"gold":b.progress.gold if economy_mode else 0})
			print(JSON.stringify({"seed":seed_base+seed_index,"progression_stage":stages.back()}))
			if not cleared: break
			if stage!=b.campaign.stages.back():
				if economy_mode: shop(b.campaign.find_stage(stage.stage_number+1).recommended_level)
				b.continue_campaign()
		var saved = JSON.parse_string(FileAccess.get_file_as_string(b.progress.SAVE_PATH))
		var completed: bool = b.progress.cleared.size()==b.campaign.stages.size()
		var row := {"seed":seed_base+seed_index,"completed":completed,"stages":stages,"saved_cleared":saved.get("cleared",[]) if saved is Dictionary else [],"save_version":saved.get("version",0) if saved is Dictionary else 0,"resume_stage":b.progress.resume_stage(b.campaign).stage_number}
		campaigns.append(row)
		var file := FileAccess.open(output_path,FileAccess.WRITE)
		var method = "gold-only rewards, between-attempt training/fragment buyer, legal greedy drag/swap, one retry per stage, no explicit cleared-stage farming; isolated validation save" if economy_mode else "real saved XP, level-ups, legal greedy drag/swap moves, wave attrition and Next Stage; one retry allowed; isolated validation save"
		file.store_string(JSON.stringify({"method":method,"campaigns":campaigns},"\t"))

func shop(target_level: int):
	# A simple between-attempt buyer; never spends during combat or edits definitions.
	for attempt in range(100):
		var data = CampaignEconomy.read()
		var party: Array = b.unit_catalog.slice(0,6).duplicate()
		party.sort_custom(func(a,c): return int(data.unit_xp.get(str(a.unit_key),0))<int(data.unit_xp.get(str(c.unit_key),0)))
		var bought := false
		for unit in party:
			if ProgressionRules.level_for_xp(int(data.unit_xp.get(str(unit.unit_key),0)))<target_level:
				bought = CampaignEconomy.purchase(unit)
				break
		if not bought:
			for unit in party:
				for slot in [1,2]:
					if unit.skills[slot].effect!=SkillDefinition.Effect.NONE and not CampaignEconomy.unlocked(data,unit,slot):
						bought = CampaignEconomy.purchase(unit,slot)
						break
				if bought: break
		if not bought: break
	var saved = CampaignEconomy.read()
	b.progress.unit_xp = saved.unit_xp.duplicate(true)
	b.progress.gold = int(saved.gold)

