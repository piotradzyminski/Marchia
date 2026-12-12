extends RefCounted

const State := preload("res://scripts/core/world_state.gd")
const Runner := preload("res://scripts/core/simulation_runner.gd")
const Nav := preload("res://scripts/navigation/navigation_service.gd")
const Order := preload("res://scripts/core/command.gd")
const Motion := preload("res://scripts/navigation/movement_system.gd")
const Session := preload("res://scripts/core/game_session.gd")


static func _check(world: State, nav: Nav) -> String:
	for id in world.character_ids():
		var unit := world.character(id)
		var point := unit.position_xz
		if point.distance_to(unit.previous_xz) > Motion.SPEED / Runner.TICKS_PER_SECOND + 0.00001:
			return "Speed limit exceeded."
		if not nav.segment_clear(unit.previous_xz, point, Motion.RADIUS):
			return "Crossed a solid cell."
		for other in world.character_ids():
			if other > id and point.distance_to(world.character(other).position_xz) < 0.59999:
				return "Agents overlapped."
	return ""


static func passage(_scene: Node) -> String:
	for trial in 3:
		var nav := Nav.new(Rect2i(0, 0, 12, 7))
		var world := State.new()
		var runner := Runner.new(world, nav)
		var wall: Array[Vector2i] = []
		for x in range(4, 8):
			for y in 7:
				if y != 3:
					wall.append(Vector2i(x, y))
		nav.set_footprint(1, wall)
		for y in [1.5, 3.5, 5.5]:
			var id := world.create_character(Vector2(1.5, y))
			runner.submit(Order.new(1, &"move", [id], Vector2(10.5, y)))
		for tick in 450:
			runner.step()
			var error := _check(world, nav)
			if not error.is_empty():
				return error
		for id in world.character_ids():
			var unit := world.character(id)
			if unit.movement_status != &"arrived" or unit.position_xz.distance_to(Vector2(10.5, id * 2 - 0.5)) > 0.001:
				return "Passage: %d %s %s" % [id, unit.movement_status, unit.position_xz]
	return ""


static func avoidance(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(-5, -5, 10, 10))
	var world := State.new()
	var runner := Runner.new(world, nav)
	world.create_character(Vector2(-3, 0))
	world.create_character(Vector2.ZERO)
	runner.submit(Order.new(1, &"move", [1], Vector2(3, 0)))
	for tick in 220:
		runner.step()
		var error := _check(world, nav)
		if not error.is_empty():
			return error
	if world.character(1).movement_status != &"arrived" or world.character(2).position_xz != Vector2.ZERO:
		return "Failed to pass a stationary unit."
	return ""


static func opposing(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(0, 0, 12, 5))
	var world := State.new()
	var runner := Runner.new(world, nav)
	var walls: Array[Vector2i] = []
	for x in range(4, 8):
		for y in [0, 1, 3, 4]:
			walls.append(Vector2i(x, y))
	nav.set_footprint(1, walls)
	var left := Vector2(1.5, 2.5)
	var right := Vector2(10.5, 2.5)
	world.create_character(left)
	world.create_character(right)
	runner.submit(Order.new(1, &"move", [1], right))
	runner.submit(Order.new(1, &"move", [2], left))
	for tick in 450:
		runner.step()
		var error := _check(world, nav)
		if not error.is_empty():
			return error
	if world.character(1).position_xz != right or world.character(2).position_xz != left:
		return "Opposing traffic jammed in narrow passage."
	return ""


static func failures(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(0, 0, 8, 1))
	var world := State.new()
	var runner := Runner.new(world, nav)
	var agent := world.character(world.create_character(Vector2(1.5, 0.5)))
	world.create_character(Vector2(4.5, 0.5))
	runner.submit(Order.new(1, &"move", [1], Vector2(9, 0)))
	runner.step()
	runner.step()
	if not agent.order_queue.is_empty() or agent.movement_status != &"no_path":
		return "Unreachable order did not finish."
	runner.submit(Order.new(1, &"move", [1], Vector2(6.5, 0.5)))
	for tick in 360:
		runner.step()
		var error := _check(world, nav)
		if not error.is_empty():
			return error
	if agent.movement_status != &"blocked" or not agent.order_queue.is_empty() or nav.pending_count() != 0:
		return "Permanent blocker did not release order."
	return ""


static func replanning(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(-6, -6, 12, 12))
	var world := State.new()
	var runner := Runner.new(world, nav)
	var agent := world.character(world.create_character(Vector2(-4.5, 0.5)))
	runner.submit(Order.new(1, &"move", [1], Vector2(4.5, 0.5)))
	for tick in 20:
		runner.step()
	var point := agent.position_xz
	if point.x <= -4.5:
		return "Never started moving."
	runner.set_speed(0)
	runner.advance(2.0)
	if agent.position_xz != point or agent.previous_xz != point:
		return "Paused snapshots diverged."
	nav.set_footprint(1, [Vector2i(6, 6)])
	runner.set_speed(1)
	for tick in 240:
		runner.step()
		var error := _check(world, nav)
		if not error.is_empty():
			return error
	if agent.movement_status != &"arrived" or agent.position_xz.distance_to(Vector2(4.5, 0.5)) > 0.001:
		return "Detour failed after map change."
	return ""


static func group(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	session.runner.submit(Order.new(1, &"move", [1, 2, 3], Vector2(6.5, 6.5)))
	for tick in 240:
		session._physics_process(1.0 / 30)
		var error := _check(session.world, session.navigation)
		if not error.is_empty():
			return error
	for id in session.world.character_ids():
		var unit := session.world.character(id)
		var point := unit.position_xz
		if unit.movement_status != &"arrived" or point.distance_to(Vector2(6.5, 6.5)) > 1.01:
			return "Group slot failed: %s %s" % [unit.movement_status, point]
		if not session.world_view.unit_view(id).position.is_equal_approx(Vector3(point.x, 0, point.y)):
			return "View diverged from state."
	return ""
