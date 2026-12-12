class_name Command
extends RefCounted

var sequence: int = 0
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
