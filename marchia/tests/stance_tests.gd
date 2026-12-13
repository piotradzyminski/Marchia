extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const State := preload("res://scripts/core/world_state.gd")
const ANCHOR := Vector2(6, 6)


static func _squad(session: Session, item: StringName, slot: StringName) -> int:
	var ids := PackedInt64Array()
	for i in 8:
		var id := session.world.create_character(Vector2(5 + i % 4, 4 + floorf(i / 4.0)))
		ids.append(id)
		if i >= 4:
			var stock: Dictionary[StringName, int] = {}
			stock[item] = 1
			if session.inventory.initialize_backpack(id, 6, stock) != &"accepted":
				return 0
			if session.inventory.equip(id, session.world.character(id).inventory_id, item, slot) != &"accepted":
				return 0
	return session.formations.create_squad(1, ids)


static func _place_fixture(world: State, group: State.SquadState) -> void:
	for id in group.member_ids:
		var unit := world.character(id)
		unit.position_xz = group.slot_assignments[id]
		unit.facing = group.facing


static func missing_equipment(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var system := session.formations
	var id := _squad(session, &"spear", &"main_hand")
	if not id or system.assign_slots(1, id, &"line", ANCHOR, Vector2.UP) != &"accepted":
		return "Invalid fixture."
	var group := session.world.squad(id)
	var old := group.slot_assignments.duplicate()
	for kind: StringName in [&"shield_wall", &"brace"]:
		var layout := system.preview(id, kind, ANCHOR, Vector2.UP)
		if layout.missing != 4 or layout.fallback != &"line":
			return "Wrong missing count or fallback."
		if system.assign_slots(1, id, kind, ANCHOR, Vector2.UP) != &"missing_equipment":
			return "Wrong equipment accepted."
		if group.slot_assignments != old or group.formation_id != &"line":
			return "Failed request changed existing line."
	return ""


static func shield_wall(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var system := session.formations
	var id := _squad(session, &"shield", &"off_hand")
	if not id or system.assign_slots(1, id, &"shield_wall", ANCHOR, Vector2.RIGHT) != &"accepted":
		return "Wall rejected."
	var group := session.world.squad(id)
	if group.front_ids.size() != 4:
		return "Wrong wall width."
	_place_fixture(session.world, group)
	session.runner.step()
	for member in group.front_ids:
		if not is_equal_approx(group.slot_assignments[member].x, ANCHOR.x):
			return "Front member assigned to back."
		if system.active_stance(member, Vector2.RIGHT) != &"shield_wall":
			return "Incomplete equipped front."
	var front := group.front_ids[0]
	if system.active_stance(front, Vector2.UP) != &"" or system.active_stance(front, Vector2.LEFT) != &"":
		return "Side or rear counted as front."
	if system.active_stance(group.member_ids[0], Vector2.RIGHT) != &"":
		return "Rear row gained effect."
	var other := group.front_ids[1]
	session.inventory.unequip(other, &"off_hand")
	if system.active_stance(front, Vector2.RIGHT) != &"":
		return "Effect persisted across equipment loss."
	if system.preview(id, &"shield_wall", ANCHOR, Vector2.RIGHT).missing != 1:
		return "Backpack counted as equipped."
	session.inventory.equip(other, session.world.character(other).inventory_id, &"shield", &"off_hand")
	session.runner.step()
	if system.active_stance(front, Vector2.RIGHT) == &"":
		return "Wall not restored."
	session.runner.submit_squad(1, id, &"move", ANCHOR + Vector2.RIGHT * 2)
	var initial := session.world.character(front).position_xz
	for tick in 10:
		session.runner.step()
		if system.active_stance(front, Vector2.RIGHT) != &"":
			return "Moving wall retained effect."
	var distance := initial.distance_to(session.world.character(front).position_xz)
	if distance <= 0.0 or distance > 0.601:
		return "Wrong wall speed."
	return ""


static func brace(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var system := session.formations
	var id := _squad(session, &"long_spear", &"main_hand")
	if not id or system.assign_slots(1, id, &"brace", ANCHOR, Vector2.UP) != &"accepted":
		return "Brace rejected."
	var group := session.world.squad(id)
	_place_fixture(session.world, group)
	var front := group.front_ids[0]
	for tick in 14:
		session.runner.step()
	if system.active_stance(front, Vector2.UP, true) != &"":
		return "Ready too soon."
	session.runner.set_speed(0)
	session.runner.step()
	if group.stationary_ticks != 14:
		return "Pause advanced readiness."
	session.runner.set_speed(1)
	session.runner.step()
	if system.active_stance(front, Vector2.UP, true) != &"brace":
		return "Missing effect for approaching synthetic target."
	if system.active_stance(front, Vector2.UP, false) != &"" or system.active_stance(front, Vector2.RIGHT, true) != &"":
		return "Wrong target accepted."
	session.inventory.unequip(front, &"main_hand")
	session.inventory.equip(front, session.world.character(front).inventory_id, &"long_spear", &"main_hand")
	if system.active_stance(front, Vector2.UP, true) != &"":
		return "Readiness survived equipment swap."
	for tick in 15:
		session.runner.step()
	if system.active_stance(front, Vector2.UP, true) == &"":
		return "Readiness did not recover."
	if session.runner.submit_squad(1, id, &"move", ANCHOR + Vector2.UP * 2) != &"accepted":
		return "Cannot move squad."
	session.runner.step()
	if group.stationary_ticks != 0 or system.active_stance(front, Vector2.UP, true) != &"":
		return "Brace persisted after move command."
	for tick in 75:
		session.runner.step()
	if group.anchor_xz.distance_to(ANCHOR + Vector2.UP * 2) > 0.001 or system.active_stance(front, Vector2.UP, true) != &"brace":
		return "Brace failed to recover after physical regroup."
	for i in 4:
		session.world.character(group.member_ids[i]).facing = Vector2.DOWN
	session.runner.step()
	if group.formed or group.stationary_ticks != 0 or system.active_stance(front, Vector2.UP, true) != &"":
		return "Readiness survived loss of cohesion."
	return ""
