class_name FormationSystem
extends RefCounted

const State := preload("res://scripts/core/world_state.gd")
const Nav := preload("res://scripts/navigation/navigation_service.gd")
const Movement := preload("res://scripts/navigation/movement_system.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Definition := preload("res://scripts/content/formation_def.gd")
const SPECIAL := {
	&"shield_wall": preload("res://resources/formations/shield_wall.tres"),
	&"brace": preload("res://resources/formations/brace.tres"),
}
const SPACING := 1.0

class Layout:
	var front_count := 0
	var required_tag: StringName
	var missing := 0
	var fallback: StringName
	var facing: Vector2
	var slots := PackedVector2Array()
	var blocked := PackedInt32Array()

var _world: State
var _nav: Nav
var _inventory: Inventory


func _init(world: State, navigation: Nav, inventory: Inventory = null) -> void:
	_world = world
	_nav = navigation
	_inventory = inventory if inventory != null else Inventory.new(world)
	_inventory.equipment_changed.connect(_equipment_changed)


func _equipment_changed(id: int) -> void:
	var group := _world.squad(_world.character(id).squad_id)
	if group != null and group.front_ids.has(id):
		var definition: Definition = SPECIAL.get(group.formation_id)
		if definition != null and not _inventory.has_equipped_tag(id, definition.required_tag):
			group.stationary_ticks = 0


func preview(squad_id: int, kind: StringName, anchor: Vector2, front: Vector2) -> Layout:
	var group := _world.squad(squad_id)
	var definition: Definition = SPECIAL.get(kind)
	if group == null or not anchor.is_finite():
		return null
	if definition == null and kind not in [&"line", &"column"]:
		return null
	if definition != null and (not definition.is_valid() or definition.id != kind):
		return null
	if not front.is_finite() or front.is_zero_approx() or not is_finite(front.length()):
		return null
	var layout := Layout.new()
	layout.facing = front.normalized()
	var right := Vector2(-layout.facing.y, layout.facing.x)
	var count := group.member_ids.size()
	var width := ceili(sqrt(count * 2.0))
	if kind == &"column":
		width = 2
	elif kind == &"shield_wall":
		width = ceili(count * 0.5)
	layout.front_count = mini(count, width)
	var spacing := SPACING
	if definition != null:
		spacing = definition.spacing
		layout.required_tag = definition.required_tag
		var eligible := 0
		for id in group.member_ids:
			if _world.character(id).alive and _inventory.has_equipped_tag(id, definition.required_tag):
				eligible += 1
		layout.missing = maxi(0, layout.front_count - eligible)
		if layout.missing > 0:
			layout.fallback = &"line"
	var row := 0
	while layout.slots.size() < count:
		var columns := mini(width, count - layout.slots.size())
		for col in columns:
			var offset := right * (col - (columns - 1) * 0.5) - layout.facing * row
			var point := anchor + offset * spacing
			if not _nav.is_walkable(point, Movement.RADIUS):
				layout.blocked.append(layout.slots.size())
			layout.slots.append(point)
		row += 1
	return layout


# Commit only on formation changes. Cursor previews never run the quadratic assignment.
func assign_slots(owner_id: int, squad_id: int, kind: StringName, anchor: Vector2,
		front: Vector2) -> StringName:
	var group := _world.squad(squad_id)
	if group == null or group.owner_id != owner_id:
		return &"invalid_squad"
	var layout := preview(squad_id, kind, anchor, front)
	if layout == null:
		return &"invalid_formation"
	if layout.missing > 0:
		return &"missing_equipment"
	if not layout.blocked.is_empty():
		return &"blocked"
	var ids := group.member_ids.duplicate()
	ids.sort()
	var assigned: Dictionary[int, Vector2] = {}
	var free := layout.slots
	var front_ids := PackedInt64Array()
	var definition: Definition = SPECIAL.get(kind)
	if definition != null:
		# Reserve the first row before filling the rest. Sorted IDs break ties.
		for i in layout.front_count:
			var slot := free[0]
			var chosen := 0
			var nearest := INF
			for candidate in ids:
				var member := _world.character(candidate)
				if not member.alive or member.owner_id != owner_id:
					return &"invalid_member"
				if not _inventory.has_equipped_tag(candidate, definition.required_tag):
					continue
				var cost := member.position_xz.distance_squared_to(slot)
				if cost < nearest:
					nearest = cost
					chosen = candidate
			if chosen == 0:
				return &"missing_equipment"
			front_ids.append(chosen)
			assigned[chosen] = slot
			ids.remove_at(ids.find(chosen))
			free.remove_at(0)
	for id in ids:
		var unit := _world.character(id)
		if unit == null or not unit.alive or unit.owner_id != owner_id:
			return &"invalid_member"
		var best := 0
		var distance := INF
		for i in free.size():
			var candidate := unit.position_xz.distance_squared_to(free[i])
			if candidate < distance:
				best = i
				distance = candidate
		assigned[id] = free[best]
		free.remove_at(best)
	# During a change of layout, avoid crossing routes left by greedy assignment.
	if group.formation_id != &"":
		_uncross(ids, assigned)
		_uncross(front_ids, assigned)
	group.formation_id = kind
	group.front_ids = front_ids
	group.stationary_ticks = 0
	group.speed_factor = definition.speed_factor if definition != null else 1.0
	group.anchor_xz = anchor
	group.facing = layout.facing
	group.slot_assignments = assigned
	group.formation_state = &"forming"
	group.formed = false
	group.cohesion = 0.0
	group.march_sequence = 0
	# Only roster changes invalidate later commands queued for the same members.
	return &"accepted"


func _uncross(ids: PackedInt64Array, assigned: Dictionary[int, Vector2]) -> void:
	for i in ids.size():
		var a := ids[i]
		var start := _world.character(a).position_xz
		for j in range(i + 1, ids.size()):
			var b := ids[j]
			var other := _world.character(b).position_xz
			var cost := start.distance_to(assigned[a]) + other.distance_to(assigned[b])
			var swapped := start.distance_to(assigned[b]) + other.distance_to(assigned[a])
			if swapped < cost - 0.001:
				var slot := assigned[a]
				assigned[a] = assigned[b]
				assigned[b] = slot


func validate_goal(group: State.SquadState, goal: Vector2) -> StringName:
	if not goal.is_finite():
		return &"invalid_target"
	if group.slot_assignments.size() != group.member_ids.size():
		return &"regroup_required"
	for point in group.slot_assignments.values():
		if not _nav.is_walkable(goal + (point - group.anchor_xz), Movement.RADIUS):
			return &"blocked"
	return &"accepted"


func step() -> void:
	for id in _world.squad_ids():
		var group := _world.squad(id)
		if group.formation_id == &"":
			continue
		_track_march(group)
		_measure(group)
		var definition: Definition = SPECIAL.get(group.formation_id)
		if definition != null:
			if _stationary(group, definition):
				group.stationary_ticks = mini(definition.ready_ticks, group.stationary_ticks + 1)
			else:
				group.stationary_ticks = 0


func _stationary(group: State.SquadState, definition: Definition) -> bool:
	if group.formation_state != &"formed" or not group.formed or group.front_ids.is_empty():
		return false
	for id in group.member_ids:
		var unit := _world.character(id)
		if not unit.order_queue.is_empty() or unit.position_xz != unit.previous_xz:
			return false
	for id in group.front_ids:
		var unit := _world.character(id)
		if not unit.alive or unit.owner_id != group.owner_id or not _inventory.has_equipped_tag(id, definition.required_tag):
			return false
		if not _aligned(unit, group):
			return false
	return true


# Direction is from the member toward the simulated target in XZ.
func active_stance(member_id: int, direction: Vector2, approaching: bool = false) -> StringName:
	var unit := _world.character(member_id)
	if unit == null or not direction.is_finite() or direction.is_zero_approx():
		return &""
	var group := _world.squad(unit.squad_id)
	if group == null or not group.front_ids.has(member_id):
		return &""
	var definition: Definition = SPECIAL.get(group.formation_id)
	if definition == null or group.stationary_ticks < definition.ready_ticks:
		return &""
	if group.formation_id == &"brace" and not approaching:
		return &""
	if direction.normalized().dot(group.facing) < cos(deg_to_rad(definition.front_arc_degrees * 0.5)):
		return &""
	return group.formation_id if _stationary(group, definition) else &""


func _aligned(unit: State.CharacterState, group: State.SquadState) -> bool:
	return unit.position_xz.distance_to(group.slot_assignments[unit.id]) <= 0.4 \
		and unit.facing.dot(group.facing) >= cos(PI / 6)


func _measure(group: State.SquadState) -> void:
	var living := 0
	var aligned := 0
	for id in group.member_ids:
		var unit := _world.character(id)
		if not unit.alive:
			continue
		living += 1
		if not group.slot_assignments.has(id):
			continue
		if _aligned(unit, group):
			aligned += 1
	group.cohesion = float(aligned) / living if living else 0.0
	if group.cohesion > 0.8:
		group.formed = true
	elif group.cohesion < 0.6:
		group.formed = false
	if group.march_sequence == 0:
		group.formation_state = &"formed" if group.formed else &"forming"


func _track_march(group: State.SquadState) -> void:
	# Follow the earliest active leg, including orders appended during pause.
	var sequence := 0
	var goal := Vector2.ZERO
	var arrived := 0
	var interrupted := false
	for id in group.member_ids:
		var unit := _world.character(id)
		if unit.order_queue.is_empty():
			if unit.movement_status == &"arrived":
				arrived += 1
			else:
				interrupted = true
			continue
		var order := unit.order_queue[0]
		if order.squad_id != group.id or order.squad_revision != group.revision or not order.formation_anchor.is_finite():
			interrupted = true
			continue
		if sequence == 0 or order.sequence < sequence:
			sequence = order.sequence
			goal = order.formation_anchor
	if sequence == 0:
		if group.march_sequence != 0 and arrived == group.member_ids.size() and validate_goal(group, group.march_goal) == &"accepted":
			_translate(group, group.march_goal)
		group.march_sequence = 0
		return
	if group.march_sequence != sequence:
		group.march_sequence = sequence
		group.march_goal = goal
		group.formation_state = &"moving"
	if interrupted:
		group.formation_state = &"loose"
		return
	if group.formation_state == &"loose":
		if _world.tick % 5 == 0 and _can_regroup(group, goal):
			_translate(group, goal)
			group.formation_state = &"regrouping"
		return
	if group.formation_state == &"regrouping":
		return
	# On open ground the anchor advances only as far as the slowest member.
	var direction := group.anchor_xz.direction_to(goal)
	var advance := group.anchor_xz.distance_to(goal)
	for id in group.member_ids:
		var delta := _world.character(id).position_xz - group.slot_assignments[id]
		advance = minf(advance, delta.dot(direction))
		if delta.length() > 0.4:
			group.formation_state = &"loose"
			return
	var shift := direction * maxf(advance, 0.0)
	if not _nav.segment_clear(group.anchor_xz, group.anchor_xz + shift, Movement.RADIUS):
		group.formation_state = &"loose"
		return
	for point in group.slot_assignments.values():
		if not _nav.segment_clear(point, point + shift, Movement.RADIUS):
			group.formation_state = &"loose"
			return
	_translate(group, group.anchor_xz + shift)


func _can_regroup(group: State.SquadState, goal: Vector2) -> bool:
	for id in group.member_ids:
		var target := goal + (group.slot_assignments[id] - group.anchor_xz)
		if not _nav.segment_clear(_world.character(id).position_xz, target, Movement.RADIUS):
			return false
	return true


func _translate(group: State.SquadState, anchor: Vector2) -> void:
	for id in group.slot_assignments:
		group.slot_assignments[id] = anchor + (group.slot_assignments[id] - group.anchor_xz)
	group.anchor_xz = anchor


func create_squad(owner_id: int, ids: PackedInt64Array) -> int:
	if _validate_members(owner_id, ids) != &"accepted":
		return 0
	var group := _world._register_squad(owner_id)
	if group == null:
		return 0
	group.leader_id = ids[0]
	_attach(group, ids)
	return group.id


func add_members(owner_id: int, squad_id: int, ids: PackedInt64Array) -> StringName:
	var group := _world.squad(squad_id)
	if group == null or group.owner_id != owner_id:
		return &"invalid_squad"
	var result := _validate_members(owner_id, ids)
	if result == &"accepted":
		_attach(group, ids)
	return result


func remove_member(owner_id: int, squad_id: int, id: int) -> StringName:
	var group := _world.squad(squad_id)
	if group == null or group.owner_id != owner_id:
		return &"invalid_squad"
	if not group.member_ids.has(id):
		return &"not_member"
	_world._detach_member(id)
	return &"accepted"


func disband(owner_id: int, squad_id: int) -> StringName:
	var group := _world.squad(squad_id)
	if group == null or group.owner_id != owner_id:
		return &"invalid_squad"
	for id in group.member_ids.duplicate():
		_world._detach_member(id)
	return &"accepted"


func _validate_members(owner_id: int, ids: PackedInt64Array) -> StringName:
	if ids.is_empty():
		return &"invalid_entity"
	var seen: Dictionary[int, bool] = {}
	for id in ids:
		var unit := _world.character(id)
		if unit == null or seen.has(id):
			return &"invalid_entity"
		if unit.owner_id != owner_id:
			return &"not_owned"
		if not unit.alive:
			return &"not_alive"
		if unit.squad_id != 0:
			return &"already_assigned"
		seen[id] = true
	return &"accepted"


func _attach(group: State.SquadState, ids: PackedInt64Array) -> void:
	group.member_ids.append_array(ids)
	group.front_ids.clear()
	group.stationary_ticks = 0
	for id in ids:
		_world.character(id).squad_id = group.id
	group.revision += 1
	group.march_sequence = 0
