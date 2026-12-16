class_name Command
extends RefCounted

var sequence: int = 0
var squad_id := 0
var squad_revision := 0
var formation_anchor := Vector2.INF
var formation_id: StringName
var building_def_id: StringName
var selected_recipe_id: StringName
var policy_item_id: StringName
var policy_mode: StringName
var policy_target := 0
var profession_id: StringName
var assignment := 0
var production_paused := false
var site_priority := 0
var stock_target := 0
var request_check := false
var job_id := 0
var cell: Vector2i
var turns := 0
var front := Vector2.ZERO
var issuer_id: int
var type: StringName
var entity_ids: PackedInt64Array
var target_position: Vector2
var queue_mode: StringName


func _init(issuer: int, kind: StringName, ids: PackedInt64Array, target: Vector2,
		mode: StringName = &"replace") -> void:
	issuer_id = issuer
	type = kind
	entity_ids = ids.duplicate()
	target_position = target
	queue_mode = mode
