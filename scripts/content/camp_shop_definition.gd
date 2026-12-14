class_name CampShopDefinition
extends Resource

@export_group("Training")
@export_range(1,9999) var training_cost: int = 100
@export_range(0,9999) var training_cost_per_level: int = 25
@export_range(1,9999) var training_xp: int = 100
@export_group("Link Skills")
@export_range(1,20) var fragments_required: int = 3
@export_range(1,9999) var link_2_fragment_cost: int = 120
@export_range(1,9999) var link_3_fragment_cost: int = 180
@export_range(0.0,3.0,0.05) var fragment_cost_per_level: float = 0.10
@export_range(0.0,3.0,0.05) var fragment_cost_per_owned: float = 0.50
@export_group("Kill Rewards")
@export_range(0,9999) var ordinary_gold: int = 6
@export_range(0,999) var ordinary_per_stage: int = 2
@export_range(0,9999) var boss_gold: int = 40
@export_range(0,999) var boss_per_stage: int = 20
@export_group("Completion Rewards")
@export_range(0,9999) var wave_gold: int = 20
@export_range(0,999) var wave_per_stage: int = 10
@export_range(0,9999) var clear_gold: int = 100
@export_range(0,999) var clear_per_stage: int = 40
@export_range(0,9999) var first_clear_gold: int = 100
@export_range(0,999) var first_clear_per_stage: int = 20
