extends Node2D

const Session := preload("res://scripts/core/game_session.gd")
const Rig := preload("res://scripts/presentation/camera_rig.gd")
const DRAG_THRESHOLD := 5.0
const DOUBLE_PRESS_MS := 400
const GOLD := Color("ffeb83")

@export var session: Session
@export var rig: Rig

var building_id := 0
var active_id := 0
var _selected: Array[int] = []
var _groups: Dictionary[int, Array] = {}
# Player-curated navigation list, not a military squad or a service assignment.
var _party_ids: Array[int] = []
var _dragging := false
var _double_click := false
var _start: Vector2
var _end: Vector2
var _last_group := 0
var _last_time := 0


func _ready() -> void:
	session.world_reset.connect(_reset)
	get_window().focus_exited.connect(_cancel_drag)


func _reset() -> void:
	building_id = 0
	active_id = 0
	_selected.clear()
	_groups.clear()
	_party_ids.clear()
	_last_group = 0
	_cancel_drag()


func _cancel_drag() -> void:
	_dragging = false
	queue_redraw()


func on_panel_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_cancel_drag()


func _is_player_citizen(id: int) -> bool:
	var unit := session.world.character(id)
	return unit != null and unit.alive and unit.owner_id == Session.State.PLAYER_ID


func _eligible(id: int) -> bool:
	if not _is_player_citizen(id):
		return false
	var view := session.world_view.unit_view(id)
	return is_instance_valid(view) and view.is_visible_in_tree()


# Like control groups, party membership is presentation state. No job/role/order changes.
# Return a copy and filter by citizenship, not camera/view visibility.
func party_ids() -> Array[int]:
	return _party_ids.filter(_is_player_citizen)


func set_party_member(id: int, included: bool) -> bool:
	if included:
		if not _is_player_citizen(id) or _party_ids.has(id):
			return false
		_party_ids.append(id)
		return true
	if not _party_ids.has(id):
		return false
	_party_ids.erase(id)
	return true


func select_party() -> bool:
	var ids := party_ids().filter(_eligible)
	if ids.is_empty():
		return false
	_cancel_drag()
	_last_group = 0
	building_id = 0
	_selected.assign(ids)
	active_id = _selected[0]
	queue_redraw()
	return true


func planned_job(id: int) -> Dictionary:
	var unit := session.world.character(id)
	var result := {"role": unit.profession_id, "place": unit.assignment}
	for command in session.world.pending_commands:
		if command.type == &"assign_job" and command.entity_ids.has(id):
			result.role = command.profession_id
			result.place = command.assignment
	return result


func selected_ids() -> Array[int]:
	return _selected.filter(_eligible)


func selected_squad() -> Session.State.SquadState:
	var ids := selected_ids()
	if ids.is_empty():
		return null
	var group := session.world.squad(session.world.character(ids[0]).squad_id)
	if group == null or group.member_ids.size() != ids.size():
		return null
	for id in ids:
		if session.world.character(id).squad_id != group.id:
			return null
	return group


func inspect_worker(id: int) -> void:
	if _eligible(id):
		_cancel_drag()
		building_id = 0
		active_id = id
		_selected.assign([id])


# HUD navigation is not a simulation command. Keep camera zoom and current orders.
func focus_worker(id: int) -> bool:
	if not _eligible(id):
		return false
	inspect_worker(id)
	_last_group = 0
	var point: Vector2 = session.world.character(id).position_xz
	rig.center_on(Vector3(point.x, 0.0, point.y))
	return true


func focus_building(id: int) -> bool:
	if id <= 0:
		return false
	var point: Vector2 = Vector2.ZERO
	if id == session.world.warehouse_id:
		if session.world.inventory(id) == null:
			return false
		point = session.navigation.cell_to_world(session.world.warehouse_access)
	else:
		var site: Session.State.BuildingState = session.world.buildings.get(id)
		if site == null or site.owner_id != Session.State.PLAYER_ID or site.stage == &"cancelled" or site.cells.is_empty():
			return false
		for cell in site.cells:
			point += session.navigation.cell_to_world(cell)
		point /= float(site.cells.size())
	_cancel_drag()
	_last_group = 0
	_selected.clear()
	active_id = 0
	building_id = id
	rig.center_on(Vector3(point.x, 0.0, point.y))
	return true


func select_squad(id: int) -> void:
	var group := session.world.squad(id)
	if group != null and group.owner_id == Session.State.PLAYER_ID:
		_cancel_drag()
		building_id = 0
		_selected.assign(group.member_ids)


func _process(_delta: float) -> void:
	# Remove dead, deleted or no-longer-owned citizens even with the window closed.
	for i in range(_party_ids.size() - 1, -1, -1):
		if not _is_player_citizen(_party_ids[i]):
			_party_ids.remove_at(i)
	if building_id:
		if building_id != session.world.warehouse_id and not session.world.buildings.has(building_id):
			building_id = 0
		queue_redraw()
	if not _selected.is_empty():
		for i in range(_selected.size() - 1, -1, -1):
			if not _eligible(_selected[i]):
				_selected.remove_at(i)
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_cancel_drag()
		else:
			for number in range(1, 10):
				if event.is_action_pressed("control_group_%d" % number):
					_group(number, event.ctrl_pressed)
					get_viewport().set_input_as_handled()
					return
			return
	elif event is InputEventMouseMotion and _dragging:
		_end = event.position
		queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_double_click = event.double_click
			_dragging = true
			_start = event.position
			_end = _start
			_last_group = 0
		elif _dragging:
			_end = event.position
			_select(event.shift_pressed)
			_cancel_drag()
	else:
		return
	get_viewport().set_input_as_handled()


func _select(toggle: bool) -> void:
	var click := _start.distance_to(_end) < DRAG_THRESHOLD
	var box := Rect2(_start, _end - _start).abs()
	var hits: Array[int] = []
	var nearest := INF
	var camera := rig.camera
	for id in session.world.character_ids():
		if not _eligible(id):
			continue
		var feet := session.world_view.unit_view(id).global_position
		if not camera.is_position_in_frustum(feet):
			continue
		var point := camera.unproject_position(feet)
		if not click:
			if box.has_point(point):
				hits.append(id)
			continue
		# Current upright placeholder spans 1.8 m from the foot pivot.
		var top := camera.unproject_position(feet + Vector3.UP * 1.8)
		var center := (point + top) * 0.5
		var half := Vector2(maxf(6, point.distance_to(top) * 0.34), (point.y - top.y) * 0.5 + 2)
		var distance := center.distance_squared_to(_start)
		if Rect2(center - half, 2 * half).has_point(_start) and distance < nearest:
			nearest = distance
			hits.assign([id])
	if click and not toggle and building_id and not hits.is_empty():
		var manager := get_node_or_null("../WorkPanel")
		if manager != null and manager.try_hire(hits[0]):
			return
	building_id = 0
	if click and _double_click and not hits.is_empty():
		active_id = hits[0]
		var role: StringName = planned_job(active_id).role
		_selected.clear()
		for id in session.world.character_ids():
			if not _eligible(id):
				continue
			var feet := session.world_view.unit_view(id).global_position
			if session.world.character(id).is_female == session.world.character(active_id).is_female and camera.is_position_in_frustum(feet) and planned_job(id).role == role:
				_selected.append(id)
		return
	if click and not toggle:
		var panel := get_node_or_null("../WorkPanel")
		if panel != null:
			var target: int = panel.workplace_at(_start)
			if target and panel.try_workplace(target):
				return
			if target and hits.is_empty():
				building_id = target
				active_id = 0
				_selected.clear()
				return
	if click and hits.is_empty():
		rig.pick_ground(_start)
	if not toggle:
		_selected = hits
	else:
		for id in hits:
			if _selected.has(id):
				_selected.erase(id)
			else:
				_selected.append(id)


func _group(number: int, save: bool) -> void:
	if save:
		_groups[number] = selected_ids()
		_last_group = 0
		return
	if not _groups.has(number):
		_last_group = 0
		return
	building_id = 0
	_selected.assign(_groups[number].filter(_eligible))
	_groups[number] = _selected.duplicate()
	# UI gesture timing is independent of the simulation clock.
	var now := Time.get_ticks_msec()
	if number == _last_group and now - _last_time <= DOUBLE_PRESS_MS and not _selected.is_empty():
		var center := Vector3.ZERO
		for id in _selected:
			center += session.world_view.unit_view(id).global_position
		rig.center_on(center / _selected.size())
		_last_group = 0
	else:
		_last_group = number
	_last_time = now
	queue_redraw()


func _draw() -> void:
	var camera := rig.camera
	if building_id:
		var site: Session.State.BuildingState = session.world.buildings.get(building_id)
		var cells: Array[Vector2i] = []
		if site != null:
			cells = site.cells
		elif building_id == session.world.warehouse_id:
			cells.append(session.world.warehouse_access)
		for cell in cells:
			var center := session.navigation.cell_to_world(cell)
			var outline := PackedVector2Array()
			for offset: Vector2 in [Vector2(-1,-1), Vector2(1,-1), Vector2(1,1), Vector2(-1,1), Vector2(-1,-1)]:
				var p := center + offset * 0.5
				outline.append(camera.unproject_position(Vector3(p.x, 0.06, p.y)))
			draw_polyline(outline, GOLD, 2, true)
	for id in selected_ids():
		var feet := session.world_view.unit_view(id).global_position
		if not camera.is_position_in_frustum(feet):
			continue
		var point := camera.unproject_position(feet)
		var radius := maxf(8, point.distance_to(camera.unproject_position(feet + camera.global_basis.x * 0.77)))
		draw_set_transform(point, 0, Vector2(1, 0.7))
		# Leave the rear arc open where it would cover the sprite.
		draw_arc(Vector2.ZERO, radius, -0.75, PI + 0.75, 40, Color("60451c"), 4, true)
		draw_arc(Vector2.ZERO, radius, -0.75, PI + 0.75, 40, GOLD if active_id == id else Color("94e6e1"), 2, true)
	draw_set_transform(Vector2.ZERO)
	if _dragging and _start.distance_to(_end) >= DRAG_THRESHOLD:
		var box := Rect2(_start, _end - _start).abs()
		draw_rect(box, Color(GOLD, 0.13))
		draw_rect(box, GOLD, false, 1.5)
