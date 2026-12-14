class_name WaveDefinition
extends Resource

@export_range(1, 30) var enemy_level: int = 1
@export_range(0, 9999) var reward_xp: int = 0

@export var wave_key: StringName

@export var title: String = "Ashen Ruins"
@export var enemies: Array[UnitDefinition] = []
@export var positions: Array[Vector2i] = []
## Zero preserves authored Positions. Enabled patterns are chosen with battle RNG.
@export_flags("Corners", "Left Flank", "Right Flank", "Top and Bottom", "Surround Allies") var random_spawn_patterns: int = 0
@export_range(0, 9999) var bonus_hp: int = 0
@export_range(0, 999) var bonus_attack: int = 0


## Optional per-spawn interval; zero uses the enemy definition.
@export var action_intervals: Array[int] = []

@export_range(0.3, 2.0, 0.05) var hp_multiplier: float = 1.0
## Scales both offensive channels after level growth; does not change definitions.
@export_range(0.5, 2.0, 0.05) var offense_multiplier: float = 1.0
@export var tutorial_title: String = ""
@export_multiline var tutorial_text: String = ""
@export var tutorial_unit_id: int = -1
@export var tutorial_goal: Vector2i = Vector2i(-1,-1)
