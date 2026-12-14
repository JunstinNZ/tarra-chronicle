@tool
class_name StageDefinition
extends Resource

## Permanent content key, independent of its display title or file path.
@export var stage_key: StringName = &"stage_001"
@export_range(0, 999) var stage_number: int = 1
@export var display_name: String = "Ashen Ruins"
@export var waves: Array[WaveDefinition] = []
@export var background: Texture2D
@export_range(1, 30) var recommended_level: int = 1
@export var victory_title: String = "VICTORY 쨌 Dawn of the Ruins"
@export_multiline var victory_message: String = "You defeated Argon, the Ember Dragon!"

@export_group("Terrain Preview")
@export var terrain: Array[TerrainPlacement] = []

@export_group("Random Rocks")
@export_range(0, 12) var random_rock_count: int = 0
@export var random_rock_template: TerrainPlacement
## Zero creates a new layout on restart; positive values reproduce a test layout.
@export_range(0, 999999) var terrain_seed: int = 0

@export_group("Campaign Flow")
@export var is_tutorial: bool = false
@export var scale_to_party: bool = true
@export_multiline var story_pages: PackedStringArray = []
