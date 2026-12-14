extends "res://scripts/battle/battle_controller.gd"

# Test-only adapter: all targeting, damage, AI, statuses, XP rules stay in production.
var simulated_wait_seconds := 0.0

func wait_for_battle(_seconds: float):
	simulated_wait_seconds += maxf(0.0,_seconds)
	return
