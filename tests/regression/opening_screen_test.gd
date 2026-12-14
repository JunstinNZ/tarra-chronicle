extends SceneTree
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	check(ProjectSettings.get_setting("application/run/main_scene")=="res://scenes/flow/opening_screen.tscn","Opening movie is the startup scene")
	var opening=load("res://scenes/flow/opening_screen.tscn").instantiate()
	var video: VideoStreamPlayer=opening.get_node("Frame/Video")
	check(video.stream is VideoStreamTheora,"Opening movie is an Ogg Theora stream")
	check(video.expand,"Opening movie scales to the screen")
	check(opening.TITLE_SCENE=="res://scenes/flow/title_screen.tscn","Opening hands off to the title screen")
	root.add_child(opening)
	for i in range(30): await process_frame
	await create_timer(.6).timeout
	check(current_scene!=null and current_scene.scene_file_path=="res://scenes/flow/title_screen.tscn","Headless run skips straight to the title screen")
	print("OPENING SCREEN: %d failures"%failures)
	quit(1 if failures else 0)
