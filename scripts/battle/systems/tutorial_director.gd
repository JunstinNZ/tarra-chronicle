extends Node

@onready var battle = get_parent().get_parent()
var checkpoint: Array = []
var complete: bool = false
var initialized: bool = false
const STARTS = [Vector2i(1,5),Vector2i(4,6),Vector2i(0,7),Vector2i(5,7),Vector2i(1,7),Vector2i(3,7)]
func _ready():
	battle.get_node("TutorialOverlay/Panel/Body/Buttons/Retry").pressed.connect(retry)
	battle.get_node("TutorialOverlay/Panel/Body/Buttons/Next").pressed.connect(advance)
	LanguageSettings.language_changed.connect(refresh)
func active() -> bool:
	return battle.active_stage!=null and battle.active_stage.is_tutorial
func can_select(id: int) -> bool:
	return not complete and id==battle.waves[battle.wave-1].tutorial_unit_id
func on_wave_spawned():
	if not active():
		battle.get_node("TutorialOverlay").hide()
		return
	initialized = true
	complete = false
	battle.move_time = 20.0
	checkpoint = battle.units.duplicate(true)
	battle.get_node("TutorialOverlay").show()
	refresh()
	battle.get_node("BattleLayout").apply_layout.call_deferred()
func refresh():
	if not active() or not initialized: return
	var data: WaveDefinition = battle.waves[battle.wave-1]
	var body = battle.get_node("TutorialOverlay/Panel/Body")
	body.get_node("Title").text = "%d / 3 · %s" % [battle.wave,tr(data.tutorial_title)]
	body.get_node("Instructions").text = tr("Well done! Continue when you are ready.") if complete else tr(data.tutorial_text)
	body.get_node("Buttons/Next").disabled = not complete
	body.get_node("Buttons/Next").text = tr("Next Lesson") if battle.wave<3 else (tr("Return to Title") if battle.tutorial_practice else tr("Begin Adventure"))
	battle.get_node("BattleLayout").apply_layout.call_deferred()
	battle.get_node("Battlefield/TutorialMarkers").queue_redraw()
func retry():
	if battle.busy or battle.dragging: return
	battle.units = checkpoint.duplicate(true)
	battle.ended = false
	battle.snapshot.clear()
	battle.effects_layer.clear()
	battle.combat_log.clear()
	complete = false
	battle._sync_views()
	refresh()
func resolve_turn():
	battle.busy = true
	battle.combat_log.clear()
	var data: WaveDefinition = battle.waves[battle.wave-1]
	var index: int = battle._by_id(data.tutorial_unit_id)
	var success: bool = index>=0 and battle.units[index].p==data.tutorial_goal
	if success and battle.wave>1:
		var groups: Array = PincerRules.build(battle.units,false,battle.board.columns,battle.board.rows,battle.board.blocked_cells,battle.last_mover_id)
		success = not groups.is_empty()
		for group in groups:
			await battle._perform_pincer(group,battle._chain_context(group.leaders,false))
		if battle.wave==3:
			success = battle.combat_log.any(func(e): return e.get("kind")=="skill" and e.get("caster")==5)
	battle._clean()
	battle.busy = false
	complete = success
	if not success: retry()
	battle._sync_views()
	refresh()
func advance():
	if not complete or battle.busy: return
	if battle.wave==3:
		GameSession.finish_tutorial(battle)
		return
	battle.wave+=1
	battle._spawn_wave()
	battle._sync_views()

func prepare_wave():
	if not active(): return
	if not initialized or battle.wave==1:
		for model in battle.units:
			if not model.enemy:
				model.p=STARTS[model.id]
				if battle.wave>=2 and model.id==0: model.p=Vector2i(2,5)
				if battle.wave>=3 and model.id==1: model.p=Vector2i(4,5)
				model.visual=Vector2(model.p)
