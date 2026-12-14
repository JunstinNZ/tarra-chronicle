@tool
class_name CampaignDefinition
extends Resource

@export var campaign_key: StringName = &"main_campaign"
## Planned scope, not the number of completed or playable stages.
@export_range(1, 999) var target_stage_count: int = 30
@export var tutorial_stage: StageDefinition
@export var stages: Array[StageDefinition] = []

func find_stage(number: int) -> StageDefinition:
	if number==0: return tutorial_stage
	for stage in stages:
		if stage != null and stage.stage_number == number:
			return stage
	return null
