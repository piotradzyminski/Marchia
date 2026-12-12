extends RefCounted

const Nav := preload("res://scripts/navigation/navigation_service.gd")
const Session := preload("res://scripts/core/game_session.gd")
const Order := preload("res://scripts/core/command.gd")


static func coordinates(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(-3, -3, 6, 6))
	if nav.world_to_cell(Vector2(-0.1, -2.01)) != Vector2i(2, 0):
		return "Negative coordinates must round down."
	if nav.cell_to_world(Vector2i(2, 0)) != Vector2(-0.5, -2.5):
		return "Expected cell center."
	if nav.is_walkable(Vector2(3, 0)) or nav.is_walkable(Vector2.INF):
		return "Invalid point entered the map."
	nav.set_footprint(1, [Vector2i(3, 3)])
	if nav.is_walkable(Vector2(-0.1, 0.5), 0.3) or not nav.is_walkable(Vector2(-0.5, 0.5), 0.3):
		return "Clearance around obstacle incorrect."
	return ""


static func detour(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(0, 0, 7, 5))
	var wall: Array[Vector2i] = []
	for y in 4:
		wall.append(Vector2i(3, y))
	nav.set_footprint(1, wall)
	var path := nav.request_path(1, Vector2(0.5, 1.5), Vector2(6.5, 1.5))
	nav.process_tick()
	if path.status != &"ok" or not path.waypoints.has(Vector2(3.5, 4.5)):
		return "Missing detour through one-cell gap."
	for point in path.waypoints:
		if not nav.is_walkable(point, 0.3):
			return "Path crosses a wall."
	nav.set_footprint(2, [Vector2i(3, 4)])
	if nav.path_valid(path):
		return "Closing the gap should invalidate this path."
	var blocked := nav.request_path(1, path.start, path.goal)
	nav.process_tick()
	if blocked.status != &"no_path" or not blocked.waypoints.is_empty():
		return "Partial path through closed wall."
	return ""


static func corners(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(0, 0, 3, 3))
	var direct := nav.request_path(1, Vector2.ZERO, Vector2.ONE)
	nav.process_tick()
	nav.set_footprint(1, [Vector2i(2, 2)])
	if not nav.path_valid(direct):
		return "Unrelated block discarded valid route."
	nav.set_footprint(2, [Vector2i.RIGHT])
	if nav.path_valid(direct):
		return "Diagonal lost clearance."
	var around := nav.request_path(1, Vector2.ZERO, Vector2.ONE)
	nav.process_tick()
	if around.waypoints.size() != 3:
		return "Cut a corner."
	nav.set_footprint(3, [Vector2i.DOWN])
	var trapped := nav.request_path(1, Vector2.ZERO, Vector2.ONE)
	nav.process_tick()
	if trapped.status != &"no_path":
		return "Escaped a closed corner."
	return ""


static func footprints(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(0, 0, 5, 5))
	nav.set_footprint(1, [Vector2i.ONE, Vector2i.ONE, Vector2i.RIGHT])
	nav.set_footprint(2, [Vector2i.ONE])
	var revision := nav.nav_revision
	if nav.set_footprint(1, [Vector2i.ZERO, Vector2i.LEFT]) or revision != nav.nav_revision:
		return "Invalid update should be atomic."
	nav.set_footprint(1, [Vector2i.DOWN])
	if nav.is_walkable(Vector2.ONE) or not nav.is_walkable(Vector2.RIGHT):
		return "Overlap or moved footprint incorrect."
	nav.set_footprint(2, [], false)
	if not nav.is_walkable(Vector2.ONE) or nav.is_walkable(Vector2.DOWN):
		return "Incorrect cells released."
	return ""


static func scheduler(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(0, 0, 5, 5))
	if nav.request_path(1, Vector2.ZERO, Vector2.INF).status != &"invalid_request":
		return "Non-finite destination accepted."
	var first := nav.request_path(1, Vector2.ZERO, Vector2.ONE)
	var cancelled := nav.request_path(2, Vector2.ZERO, Vector2.ONE)
	nav.cancel_request(cancelled.id)
	if cancelled.status != &"cancelled":
		return "Failed to cancel request."
	var urgent := nav.request_path(3, Vector2.ZERO, Vector2.ONE, 1)
	for i in Nav.MAX_PENDING - 2:
		nav.request_path(i + 4, Vector2.ZERO, Vector2.ONE, 1)
	if nav.request_path(999, Vector2.ZERO, Vector2.ONE).status != &"queue_full":
		return "Queue exceeded limit."
	nav.process_tick()
	if urgent.status != &"ok" or first.status != &"pending" or nav.pending_count() < Nav.MAX_PENDING - 4:
		return "Priority or per-tick limit failed."
	for i in Nav.MAX_PENDING:
		nav.process_tick()
	if first.status != &"ok" or nav.pending_count() != 0:
		return "Queue did not drain."
	var waiting := nav.request_path(1, Vector2.ZERO, Vector2.ONE)
	# Allow a single completion per tick even on slower builds.
	for tick in Nav.AGE_TICKS * Nav.PATHS_PER_TICK + 1:
		if waiting.status != &"pending":
			break
		for i in Nav.PATHS_PER_TICK:
			nav.request_path(2 + i, Vector2.ZERO, Vector2.ONE, 1)
		nav.process_tick()
	if waiting.status != &"ok":
		return "Continuous urgent requests starved older request."
	return ""


static func integration(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var runner := session.runner
	var nav := session.navigation
	var goal := Vector2(3, -2)
	if nav.is_walkable(goal) or nav.is_walkable(Vector2(-3, -1)) or nav.is_walkable(Vector2(-2, 0.8)):
		return "Missing static rock footprint."
	var start := session.world.character(1).position_xz
	runner.submit(Order.new(1, &"move", [1], goal))
	runner.step()
	if runner.path_for(1) == null or runner.path_for(1).status != &"no_path":
		return "Blocked target not reported."
	runner.submit(Order.new(1, &"move", [1], Vector2(6, 6)))
	runner.submit(Order.new(1, &"move", [1], Vector2(5, 4)))
	runner.step()
	var route := runner.path_for(1)
	if route == null or route.status != &"ok" or route.goal != Vector2(5, 4) or nav.pending_count() != 0:
		return "Replacement did not supersede previous request."
	nav.set_footprint(42, [nav.world_to_cell(route.goal)])
	if runner.path_for(1).status != &"invalidated" or session.world.character(1).position_xz != start:
		return "Stale route or unrequested movement."
	var paused := nav.request_path(2, start, Vector2(4, 3))
	runner.set_speed(0)
	runner.step()
	if paused.status != &"pending":
		return "Pause consumed path budget."
	runner.set_speed(1)
	runner.step()
	if paused.status != &"ok":
		return "Idle tick failed to resume scheduling."
	return ""
