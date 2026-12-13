class_name ProfessionDef
extends Resource

@export var id: StringName
@export var job_tags: Array[StringName] = []


func is_valid() -> bool:
	return id != &"" and not job_tags.is_empty() and not job_tags.has(&"")
