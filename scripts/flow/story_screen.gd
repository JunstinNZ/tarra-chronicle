extends Control
const SafeArea = preload("res://scripts/ui/safe_area.gd")
var page: int = 0
var stage: StageDefinition
func _ready():
	MusicDirector.play_track(preload("res://assets/audio/piano/forget_me_not.ogg"))
	stage = GameSession.story_stage
	if stage==null:
		GameSession.to_title()
		return
	$Background.texture = stage.background
	$Margin/Body/Next.pressed.connect(_next)
	get_viewport().size_changed.connect(func(): SafeArea.apply_to_margin($Margin))
	SafeArea.apply_to_margin($Margin)
	LanguageSettings.language_changed.connect(_refresh)
	_refresh()
func _refresh():
	$Margin/Body/Chapter.text = tr("Prologue") if stage.is_tutorial else tr("Chapter %d") % stage.stage_number
	$Margin/Body/Title.text = tr(stage.display_name)
	$Margin/Body/Text.text = tr(stage.story_pages[page]) if not stage.story_pages.is_empty() else tr(stage.victory_message)
	$Margin/Body/Page.text = "%d / %d" % [page+1,maxi(1,stage.story_pages.size())]
	$Margin/Body/Next.text = tr("Next") if page+1<stage.story_pages.size() else tr("Return to Camp")
func _next():
	if page+1<stage.story_pages.size():
		page+=1
		_refresh()
	else: GameSession.finish_story()
