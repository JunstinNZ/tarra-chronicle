extends "res://tests/tools/campaign_simulation.gd"

# Uses real rewards/purchases/combat; never writes the player's normal profile.
var purchases: Array = []

func run():
	var policy := "balanced"
	var stop_at_clear := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--policy="): policy = arg.get_slice("=",1)
		if arg.begins_with("--seed-base="): seed_base = int(arg.get_slice("=",1))
		if arg.begins_with("--output="): output_path = arg.get_slice("=",1)
		if arg=="--stop-at-clear": stop_at_clear = true
	b = load("res://tests/tools/instant_battle.tscn").instantiate()
	root.add_child(b)
	await process_frame
	b.set_process(false)
	b.effects_layer.set_script(load("res://tests/tools/quiet_effects.gd"))
	AudioServer.set_bus_mute(0,true)
	CampaignEconomy.commit({"version":1,"economy_version":1,"gold":0,"skill_fragments":{},"unit_xp":{},"cleared":[],"tutorial_completed":true})
	b.progression_enabled = true
	b.test_party_level = 0
	b.progress.loaded = true
	b.progress.economy_enabled = true
	b.progress.unit_xp.clear()
	b.progress.cleared.clear()
	b.progress.gold = 0
	b.rng.seed = seed_base
	var attempts: Array = []
	var failures := 0
	var farm_next := false
	for battle_index in range(20*b.campaign.stages.size()):
		var last: int = b.campaign.stages.size()
		var next_stage: int = mini(last,b.progress.cleared.size()+1)
		var stage_number_to_play: int = maxi(1,next_stage-1) if farm_next else next_stage
		if b.progress.cleared.size()==last: stage_number_to_play = last
		farm_next = false
		var target_level: int = b.campaign.find_stage(next_stage).recommended_level
		target_level = mini(30,target_level+floori(float(failures)/2.0))
		buy_upgrades(target_level,policy)
		if complete(): break
		b.stage_number = stage_number_to_play
		b.active_stage = b.campaign.find_stage(stage_number_to_play)
		b.waves = b.active_stage.waves.duplicate()
		b.start_wave = 1
		b._restart(false)
		var starting_gold: int = b.progress.gold
		var before_wait: float = b.simulated_wait_seconds
		var turns := 0
		var steps := 0
		while not b.ended and turns<150:
			var move: Dictionary = choose_move()
			if move.id>=0:
				b._begin(b.units[b._by_id(move.id)].p)
				for cell in move.path:
					if b._try_drag_step(cell): steps += 1
				b.last_mover_id = move.id
				b.dragging = false
				b.selected = -1
			await b._resolve_turn()
			turns += 1
			await process_frame
		var won: bool = b.is_victory()
		var row := {"battle":battle_index+1,"stage":stage_number_to_play,"clear":won,"turns":turns,"drag_steps":steps,"gold_earned":b.progress.gold-starting_gold,"wait_seconds_1x":b.simulated_wait_seconds-before_wait,"cleared_count":b.progress.cleared.size(),"fragments":fragment_count(),"levels":levels()}
		attempts.append(row)
		print(JSON.stringify(row))
		if not won:
			failures += 1
			farm_next = next_stage>1 and stage_number_to_play==next_stage
		elif stage_number_to_play==next_stage: failures = 0
		buy_upgrades(target_level,policy)
		var file := FileAccess.open(output_path,FileAccess.WRITE)
		file.store_string(JSON.stringify({"seed":seed_base,"policy":policy,"complete":complete(),"attempts":attempts,"purchases":purchases,"final_save":CampaignEconomy.read(),"final_levels":levels(),"limitations":"Greedy legal moves; no healing optimization; tutorial/story/loading/cut-ins excluded; wait seconds are configured production waits at 1x, animations bypassed."},"\t"))
		file.close()
		if complete(): break
		# Balance comparisons only need the first all-stage clear.
		if stop_at_clear and b.progress.cleared.size()==b.campaign.stages.size(): break
	b.queue_free()
	await process_frame
	quit()

func levels() -> Array:
	var data := CampaignEconomy.read()
	return b.unit_catalog.slice(0,6).map(func(u): return CampaignEconomy.unit_level(data,u))

func fragment_count() -> int:
	var data := CampaignEconomy.read()
	var count := 0
	for u in b.unit_catalog.slice(0,6):
		for slot in [1,2]:
			if u.skills[slot].effect!=SkillDefinition.Effect.NONE: count += CampaignEconomy.fragments(data,u,slot)
	return count

func complete() -> bool:
	var required := 0
	for u in b.unit_catalog.slice(0,6):
		for slot in [1,2]:
			if u.skills[slot].effect!=SkillDefinition.Effect.NONE: required += CampaignEconomy.RULES.fragments_required
	return b.progress.cleared.size()==b.campaign.stages.size() and fragment_count()==required

func buy_upgrades(target_level: int, policy: String):
	for purchase_index in range(200):
		var data := CampaignEconomy.read()
		var party: Array = b.unit_catalog.slice(0,6).duplicate()
		party.sort_custom(func(a,c): return CampaignEconomy.unit_level(data,a)<CampaignEconomy.unit_level(data,c))
		var selected = null
		var selected_slot := -1
		if policy=="balanced" and b.progress.cleared.size()<b.campaign.stages.size():
			for u in party:
				if CampaignEconomy.unit_level(data,u)<target_level:
					selected = u
					break
		if selected==null:
			for slot in [1,2]:
				for u in party:
					if u.skills[slot].effect!=SkillDefinition.Effect.NONE and not CampaignEconomy.unlocked(data,u,slot):
						selected = u
						selected_slot = slot
						break
				if selected!=null: break
		if selected==null and b.progress.cleared.size()<b.campaign.stages.size():
			selected = party[0]
		if selected==null: break
		var cost: int = CampaignEconomy.training_cost(data,selected) if selected_slot<0 else CampaignEconomy.fragment_cost(data,selected,selected_slot)
		if not CampaignEconomy.purchase(selected,selected_slot,cost): break
		purchases.append({"unit":str(selected.unit_key),"slot":selected_slot,"cost":cost})
	var saved := CampaignEconomy.read()
	b.progress.unit_xp = saved.unit_xp.duplicate(true)
	b.progress.gold = int(saved.gold)
