@tool
class_name EncounterAction
extends Resource

enum Kind { FIREBURST, FIRE_LANES, SUMMON, HEAVY, FEAR, DOMINATE, SELF_HEAL, SHOVE, MAGIC_BOLT, ARROW_LANES, THORN_RING, TIDE_LANES, THUNDER_LANES, ECLIPSE }
## Lane-shaped kinds share lane targeting; values are permanent (append only).
const LANE_KINDS: Array[int] = [Kind.FIRE_LANES, Kind.ARROW_LANES, Kind.TIDE_LANES, Kind.THUNDER_LANES]
const MAGIC_KINDS: Array[int] = [Kind.FIREBURST, Kind.FIRE_LANES, Kind.MAGIC_BOLT, Kind.TIDE_LANES, Kind.THUNDER_LANES, Kind.ECLIPSE]
@export var action_key: StringName
@export var display_name: String = "Action"
@export var kind: Kind = Kind.HEAVY
## Enemy phases since spawn, independent of the global battle turn.
@export_range(1, 99) var first_phase: int = 1
@export_range(1, 99) var repeat_phases: int = 6
@export_range(0.1, 3.0, 0.05) var power: float = 1.0
@export_range(1, 12) var target_count: int = 1
## 0 vertical, 1 horizontal, 2 alternate on successive occurrences.
@export_enum("Vertical", "Horizontal", "Alternate") var lane_axis: int = 0
@export_range(0.0, 0.2, 0.01) var burn_ratio: float = 0.04
@export_range(0.01, 0.3, 0.01) var heal_ratio: float = 0.08
## Resource avoids self-typed definition cycles. Validator checks UnitDefinition.
@export var summon_definition: Resource
@export_range(1, 12) var summon_cap: int = 12
@export_range(0, 1) var reposition_steps: int = 0

func due(phase: int) -> bool:
	return phase>=first_phase and (phase-first_phase)%maxi(1,repeat_phases)==0

enum SpawnPattern { RANDOM, ROW, COLUMN, FLANKS }
@export var spawn_pattern: SpawnPattern = SpawnPattern.RANDOM

@export_group("On-hit Effects")
## Applied to every surviving ally hit by a damaging action (0 disables).
@export_range(0, 8) var poison_turns: int = 0
@export_range(0.0, 0.2, 0.01) var poison_ratio: float = 0.04
@export_range(0, 3) var stun_turns: int = 0
## Shove always pushes at least one cell; other kinds push only when this is above 0.
@export_range(0, 3) var push_cells: int = 0
## Thorn Ring radius around the caster's footprint (Chebyshev distance).
@export_range(1, 3) var area_radius: int = 1
