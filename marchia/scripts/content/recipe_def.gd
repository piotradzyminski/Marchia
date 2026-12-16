class_name RecipeDef
extends Resource

@export var id: StringName
@export var building_tags: Array[StringName] = []
@export var required_job: StringName
@export var alternate_jobs: Array[StringName] = []
@export var duration_world_minutes: int
@export var inputs: Dictionary[StringName, int] = {}
@export var outputs: Dictionary[StringName, int] = {}
@export var required_skill: StringName
@export_range(0, 100) var minimum_skill_level := 0
@export var source_kind: StringName
@export var renewable := false


func accepts(profession: StringName) -> bool:
	return profession == required_job or alternate_jobs.has(profession)


func is_valid() -> bool:
	if id.is_empty() or required_job.is_empty() or building_tags.is_empty() or building_tags.has(&""):
		return false
	if minimum_skill_level < 0 or minimum_skill_level > 100 or (minimum_skill_level > 0 and required_skill == &""):
		return false
	if duration_world_minutes <= 0 or outputs.is_empty() or renewable != (inputs.is_empty() and source_kind.is_empty()):
		return false
	for amounts: Dictionary in [inputs, outputs]:
		for item: StringName in amounts:
			if item.is_empty() or amounts[item] <= 0:
				return false
	return true
