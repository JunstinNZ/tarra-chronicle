extends SceneTree

class ReloadingBoard:
	extends Node2D
	var blocked_cells = null
	var danger_cells = null
	var cell_size = null
	var danger_color = null
	var elapsed = null

func _initialize():
	call_deferred("run")

func run():
	var board = ReloadingBoard.new()
	var telegraph = Node2D.new()
	telegraph.set_script(load("res://scripts/board/telegraph.gd"))
	board.add_child(telegraph)
	assert(telegraph._render_state().is_empty(), "Parent outside tree must not render")
	root.add_child(board)
	assert(telegraph._render_state().is_empty(), "Null reload properties must not render")
	for i in range(8):
		telegraph.queue_redraw()
		await process_frame
	board.blocked_cells = [Vector2i(0, 0)]
	board.danger_cells = [Vector2i(2, 3)]
	board.cell_size = 82.0
	board.danger_color = Color("e97353")
	board.elapsed = 0.0
	assert(not telegraph._render_state().is_empty(), "Initialized properties must render again")
	telegraph.queue_redraw()
	await process_frame
	board.danger_cells = null
	assert(telegraph._render_state().is_empty(), "Partial reload must not iterate null danger cells")
	board.queue_free()
	var real_board = load("res://scenes/board/board.tscn").instantiate()
	root.add_child(real_board)
	assert(not real_board.get_node("Telegraph")._render_state().is_empty(), "Real board must still render")
	real_board.queue_free()
	print("PASS: Telegraph handles initialization, null reloads, recovery, and the real board.")
	quit()
