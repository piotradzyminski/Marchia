extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")


static func geometry(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var system := session.formations
	var widths := {1: 1, 2: 2, 7: 4, 8: 4, 24: 7}
	for count: int in widths:
		var ids := PackedInt64Array()
		for i in count:
			ids.append(session.world.create_character(Vector2(i, 0)))
		var squad := system.create_squad(1, ids)
		for kind: StringName in [&"line", &"column"]:
			var width: int = widths[count] if kind == &"line" else mini(count, 2)
			var origin := Vector2(6, -6)
			var line := system.preview(squad, kind, origin, Vector2.UP * 3)
			var turned := system.preview(squad, kind, origin, Vector2.RIGHT)
			if line.slots.size() != count or turned.slots.size() != count:
				return "Wrong number of slots."
			for i in count:
				var start := i - i % width
				var size := mini(width, count - start)
				var offset := Vector2(i - start - (size - 1) * 0.5, floorf(float(i) / width))
				if line.slots[i] != origin + offset or line.slots.find(line.slots[i]) != i:
					return "Bad centering or duplicate slot for %s %d." % [kind, count]
				if not turned.slots[i].is_equal_approx(origin + offset.rotated(PI / 2)):
					return "Invalid rotation."
			if system.assign_slots(1, squad, kind, origin, Vector2.UP) != &"accepted":
				return "Clear layout rejected."
			var targets := session.world.squad(squad).slot_assignments
			if targets.size() != count:
				return "Missing assignment."
			for point in line.slots:
				if not targets.values().has(point):
					return "Assignment missed a slot."
	return ""


static func assignment(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var system := session.formations
	var world := session.world
	var id := system.create_squad(1, [3, 2, 1])
	var group := world.squad(id)
	var anchor := Vector2(1, 4)
	var before := world.character(1).position_xz
	system.preview(id, &"line", anchor, Vector2.UP)
	if not group.slot_assignments.is_empty():
		return "Preview changed assignments."
	if system.assign_slots(1, id, &"line", anchor, Vector2.UP) != &"accepted":
		return "Assignment failed."
	var old := group.slot_assignments.duplicate()
	if old[1] != Vector2(0, 4) or old[2] != Vector2(2, 4) or old[3] != anchor:
		return "Expected nearest free slot in ID order."
	for point: Vector2 in [Vector2(-3, -1), Vector2(11.9, 0)]:
		if system.preview(id, &"column", point, Vector2.RIGHT).blocked.is_empty():
			return "Preview missed a collision."
		if system.assign_slots(1, id, &"column", point, Vector2.RIGHT) != &"blocked":
			return "Blocked assignment accepted."
	if system.preview(id, &"line", anchor, Vector2.ZERO) != null or system.preview(
			id, &"line", Vector2.INF, Vector2.UP) != null:
		return "Invalid geometry accepted."
	if system.assign_slots(2, id, &"line", anchor, Vector2.UP) != &"invalid_squad":
		return "Foreign assignment accepted."
	if group.slot_assignments != old or group.anchor_xz != anchor or world.character(1).position_xz != before:
		return "Failed request changed state or unit teleported."
	system.remove_member(1, id, 2)
	old.erase(2)
	if group.slot_assignments != old:
		return "Unexpected regroup on departure."
	return ""


static func cohesion(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var world := session.world
	var ids := PackedInt64Array()
	for i in 5:
		ids.append(world.create_character(Vector2(4 + i % 4, 5)))
	var id := session.formations.create_squad(1, ids)
	var group := world.squad(id)
	session.formations.assign_slots(1, id, &"line", Vector2(6, 6), Vector2.UP)
	for member in ids:
		var unit := world.character(member)
		unit.position_xz = group.slot_assignments[member]
		unit.facing = Vector2.UP
	world.character(ids[0]).facing = Vector2.RIGHT
	session.runner.step()
	if group.formed or group.cohesion != 0.8:
		return "Entered at 80%."
	world.character(ids[0]).facing = Vector2.UP
	session.runner.step()
	if not group.formed:
		return "Not formed at 100%."
	for i in 2:
		world.character(ids[i]).position_xz += Vector2.RIGHT * 0.41
	session.runner.step()
	if not group.formed or group.cohesion != 0.6:
		return "Exited at 60%."
	world.character(ids[2]).facing = Vector2.DOWN
	session.runner.step()
	if group.formed or group.cohesion != 0.4:
		return "Still formed below 60%."
	return ""


static func squad_passage(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	session.map_bounds = Rect2i(0, 0, 22, 11)
	session.obstacles.clear()
	session.initial_positions.clear()
	session.new_game()
	var world := session.world
	var runner := session.runner
	var wall: Array[Vector2i] = []
	for x in range(8, 12):
		for y in 11:
			if y != 5:
				wall.append(Vector2i(x, y))
	session.navigation.set_footprint(1, wall)
	for i in 8:
		var member := world.create_character(Vector2(3.5 - floorf(i / 4.0), 4 + i % 4))
		world.character(member).facing = Vector2.RIGHT
	var id := session.formations.create_squad(1, PackedInt64Array(world.character_ids()))
	var group := world.squad(id)
	session.formations.assign_slots(1, id, &"line", Vector2(3.5, 5.5), Vector2.RIGHT)
	if runner.submit_squad(1, id, &"move", Vector2(19, 1)) != &"blocked":
		return "Accepted out-of-bounds slots."
	var goal := Vector2(18.5, 5.5)
	runner.submit_squad(1, id, &"move", goal)
	var states := {}
	for tick in 1000:
		runner.step()
		states[group.formation_state] = true
		var error := preload("res://tests/movement_tests.gd")._check(world, session.navigation)
		if error != "":
			return error
		if group.formation_state == &"formed" and group.anchor_xz.is_equal_approx(goal) and group.cohesion == 1.0:
			break
	for member in group.member_ids:
		var unit := world.character(member)
		if unit.movement_status != &"arrived" or unit.position_xz.distance_to(group.slot_assignments[member]) > 0.001:
			return "Member %d at %s %s, states %s" % [member, unit.position_xz, unit.movement_status, states]
	if not states.has_all([&"moving", &"loose", &"regrouping", &"formed"]) or group.cohesion != 1.0:
		return "Incomplete march %s %s" % [states, group.cohesion]
	if not group.anchor_xz.is_equal_approx(goal):
		return "Wrong final anchor."
	var seal: Array[Vector2i] = [Vector2i(9, 5)]
	session.navigation.set_footprint(2, seal)
	runner.submit_squad(1, id, &"move", Vector2(3.5, 5.5))
	for tick in 30:
		runner.step()
	for member in group.member_ids:
		if world.character(member).movement_status != &"no_path":
			return "Sealed passage did not report no_path."
	if group.march_sequence or not group.anchor_xz.is_equal_approx(goal):
		return "Failed march moved anchor."
	return ""


static func open_march(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var runner := session.runner
	var world := session.world
	var ids := PackedInt64Array()
	for i in 8:
		var member := world.create_character(Vector2(-6.5 - floorf(i / 4.0), 4 + i % 4))
		world.character(member).facing = Vector2.RIGHT
		ids.append(member)
	var id := session.formations.create_squad(1, ids)
	var group := world.squad(id)
	var start := Vector2(-6.5, 5.5)
	session.formations.assign_slots(1, id, &"line", start, Vector2.RIGHT)
	runner.set_speed(0)
	runner.submit_squad(1, id, &"move", Vector2(1.5, 5.5))
	runner.submit_squad(1, id, &"move", Vector2(7.5, 5.5), &"append")
	runner.step()
	if group.anchor_xz != start or world.pending_commands.size() != 2:
		return "Paused march advanced."
	runner.set_speed(1)
	for tick in 240:
		runner.step()
		if not group.formed or group.formation_state == &"loose":
			return "Lost formation on clear ground at tick %d." % tick
		for member in ids:
			if world.character(member).position_xz.distance_to(group.slot_assignments[member]) > 0.081:
				return "Outran anchor at tick %d." % tick
	if not group.anchor_xz.is_equal_approx(Vector2(7.5, 5.5)) or group.formation_state != &"formed":
		return "Queued march did not finish."
	runner.submit_squad(1, id, &"move", start)
	for tick in 20:
		runner.step()
	runner.submit_squad(1, id, &"hold")
	var stopped := world.character(ids[0]).position_xz
	for tick in 20:
		runner.step()
	if group.march_sequence or world.character(ids[0]).position_xz != stopped:
		return "Hold did not interrupt march."
	return ""
