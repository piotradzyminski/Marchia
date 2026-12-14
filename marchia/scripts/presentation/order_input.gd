extends Node2D

signal feedback(result: StringName)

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
var placing: StringName
var front := Vector2.UP
var _placing_id := 0
var _sent: Dictionary[int, bool] = {}


func _ready() -> void:
	selection.session.world_reset.connect(_reset)
	_reset()


func _reset() -> void:
	_inputs.clear()
	_sent.clear()
	placing = &""
	selection.session.runner.command_processed.connect(_processed)
	queue_redraw()


func _processed(sequence: int, result: StringName) -> void:
	if _sent.erase(sequence) and result != &"accepted":
		feedback.emit(result)


func submit(command: Order) -> void:
	var session := selection.session
	var sequence := session.world.next_sequence
	var result := session.runner.submit(command)
	if result == &"accepted":
		_sent[sequence] = true
	feedback.emit(result)


func place(kind: StringName) -> void:
	var group := selection.selected_squad()
	if group == null:
		return
	placing = kind
	_placing_id = group.id
	front = group.facing if group.facing != Vector2.ZERO else Vector2.UP
	feedback.emit(&"")


func _bind_squad(command: Order, group: State.SquadState) -> void:
	command.squad_id = group.id
	command.squad_revision = group.revision
	command.entity_ids = group.member_ids.duplicate()


func regroup() -> void:
	var group := selection.selected_squad()
	if group == null or group.formation_id == &"":
		return
	placing = &""
	var command := Order.new(State.PLAYER_ID, &"form", group.member_ids, group.anchor_xz)
	command.formation_id = group.formation_id
	command.front = group.facing
	_bind_squad(command, group)
	submit(command)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventMouseButton):
		return
	var group := selection.selected_squad()
	if group == null or group.id != _placing_id:
		placing = &""
	if placing != &"" and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			placing = &""
			feedback.emit(&"")
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_R:
			front = front.rotated(PI / 4.0).normalized()
			get_viewport().set_input_as_handled()
			return
	var kind: StringName
	var mode := &"replace"
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		var panel := get_node_or_null("../../WorkPanel")
		if panel != null and panel.assign_by_right_click(event.position):
			get_viewport().set_input_as_handled()
			return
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
	if group != null:
		_bind_squad(intent.command, group)
	if kind == &"move" and placing != &"":
		intent.command.type = &"form"
		intent.command.queue_mode = &"replace"
		intent.command.formation_id = placing
		intent.command.front = front
	placing = &""
	if kind == &"move":
		intent.ray = selection.rig.ground_ray(event.position)
	_inputs.append(intent)
	get_viewport().set_input_as_handled()


func _physics_process(_delta: float) -> void:
	for intent in _inputs:
		if intent.ray != null:
			intent.command.target_position = selection.rig.resolve_ground(intent.ray)
			if not intent.command.target_position.is_finite():
				feedback.emit(&"blocked")
				continue
		submit(intent.command)
	_inputs.clear()


func _process(_delta: float) -> void:
	if placing != &"":
		var group := selection.selected_squad()
		if group == null or group.id != _placing_id:
			placing = &""
	var has_selection := not selection.selected_ids().is_empty()
	if has_selection or _visible_last_frame:
		queue_redraw()
	_visible_last_frame = has_selection


func _draw() -> void:
	var session := selection.session
	var camera := selection.rig.camera
	var group := selection.selected_squad()
	if group != null:
		var preview := placing
		var direction := front
		var anchor := Vector2.INF
		if placing != &"" and group.id == _placing_id:
			var mouse := get_viewport().get_mouse_position()
			var hit: Variant = Plane(Vector3.UP).intersects_ray(camera.project_ray_origin(mouse), camera.project_ray_normal(mouse))
			if hit != null:
				anchor = Vector2(hit.x, hit.z)
		else:
			for command in session.world.pending_commands:
				if command.squad_id == group.id and command.type == &"form":
					preview = command.formation_id
					direction = command.front
					anchor = command.target_position
		if anchor.is_finite():
			var layout := session.formations.preview(group.id, preview, anchor, direction)
			if layout != null:
				preload("res://scripts/presentation/slot_preview.gd").paint(self, camera, layout, anchor)
		elif group.formation_id != &"":
			preload("res://scripts/presentation/slot_preview.gd").arrow(self, camera, group.anchor_xz, group.facing)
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
			if pending.type in [&"move", &"form"]:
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
