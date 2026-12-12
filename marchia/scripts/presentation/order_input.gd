extends Node2D

const Selection := preload("res://scripts/presentation/selection.gd")
const Order := preload("res://scripts/core/command.gd")
const State := preload("res://scripts/core/world_state.gd")
const ACTIVE := Color("ffed92")
const QUEUED := Color("acecff")
const OUTLINE := Color("30261c")

class Intent:
	var command: Order
	var ray: PhysicsRayQueryParameters3D


@onready var selection: Selection = get_parent()
var _inputs: Array[Intent] = []
var _visible_last_frame := false


func _ready() -> void:
	selection.session.world_reset.connect(_reset)


func _reset() -> void:
	_inputs.clear()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var kind: StringName
	var mode := &"replace"
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		kind = &"move"
		if event.shift_pressed:
			mode = &"append"
	elif event.is_action_pressed("unit_stop"):
		kind = &"stop"
	elif event.is_action_pressed("unit_hold"):
		kind = &"hold"
	else:
		return
	var ids := selection.selected_ids()
	if ids.is_empty():
		return
	# Capture both selection and projection now. Resolve all inputs in order before the tick.
	var intent := Intent.new()
	intent.command = Order.new(State.PLAYER_ID, kind, PackedInt64Array(ids), Vector2.ZERO, mode)
	if kind == &"move":
		intent.ray = selection.rig.ground_ray(event.position)
	_inputs.append(intent)
	get_viewport().set_input_as_handled()


func _physics_process(_delta: float) -> void:
	for intent in _inputs:
		if intent.ray != null:
			intent.command.target_position = selection.rig.resolve_ground(intent.ray)
			if not intent.command.target_position.is_finite():
				continue
		selection.session.runner.submit(intent.command)
	_inputs.clear()


func _process(_delta: float) -> void:
	var has_selection := not selection.selected_ids().is_empty()
	if has_selection or _visible_last_frame:
		queue_redraw()
	_visible_last_frame = has_selection


func _draw() -> void:
	var session := selection.session
	var camera := selection.rig.camera
	for id in selection.selected_ids():
		var unit := session.world.character(id)
		var feet := session.world_view.unit_view(id).global_position
		var point := camera.unproject_position(feet)
		var orders: Array[Order] = unit.order_queue.duplicate()
		var holding := unit.movement_status == &"holding"
		# Include accepted commands waiting for the first tick after pause.
		for pending in session.world.pending_commands:
			if not pending.entity_ids.has(id):
				continue
			if pending.queue_mode == &"replace":
				orders.clear()
			holding = pending.type == &"hold"
			if pending.type == &"move":
				orders.append(pending)
		if holding:
			draw_rect(Rect2(point - Vector2(6, 3), Vector2(12, 6)), OUTLINE)
			draw_rect(Rect2(point - Vector2(5, 2), Vector2(10, 4)), ACTIVE)
		for i in orders.size():
			var goal: Vector2 = orders[i].target_position
			var target := camera.unproject_position(Vector3(goal.x, 0, goal.y))
			var tint := ACTIVE if i == 0 else QUEUED
			if point.distance_to(target) > 1:
				draw_dashed_line(point, target, Color(tint, 0.8), 1.5, 6)
			draw_circle(target, 6, OUTLINE)
			draw_circle(target, 4, tint, i == 0, -1.0 if i == 0 else 1.5, true)
			point = target
