extends RefCounted

const State := preload("res://scripts/core/world_state.gd")
const Runner := preload("res://scripts/core/simulation_runner.gd")
const Order := preload("res://scripts/core/command.gd")
const Session := preload("res://scripts/core/game_session.gd")


static func clock_rates(_scene: Node) -> String:
	for rate in [30, 60, 144]:
		for speed: int in [1, 2, 4]:
			var world := State.new()
			var runner := Runner.new(world)
			if not runner.set_speed(speed):
				return "Supported speed rejected."
			for i in rate:
				runner.advance(1.0 / rate)
			if world.tick != 30 * speed or runner.slowdown_count != 0:
				return "Tick count depends on callback frequency."
			runner.step()
			if world.tick != 30 * speed + 1:
				return "Explicit step must advance one tick."
	return ""


static func overload(_scene: Node) -> String:
	var world := State.new()
	var runner := Runner.new(world)
	if runner.set_speed(3) or runner.set_speed(-1):
		return "Unsupported speed accepted."
	for delta in [-1.0, NAN, INF, 0.0]:
		if runner.advance(delta) != 0:
			return "Invalid delta changed time."
	if runner.advance(2.0) != 4 or world.tick != 4 or runner.slowdown_count != 1:
		return "Overload skipped ticks or exceeded the callback budget."
	if runner.advance(1.0 / 30) != 1 or world.tick != 5:
		return "Unbounded catch-up after overload."
	return ""


static func paused_fifo(_scene: Node) -> String:
	var world := State.new()
	var runner := Runner.new(world)
	var id := world.create_character(Vector2.ZERO)
	runner.advance(1.0 / 60)
	runner.set_speed(0)
	var first := Order.new(1, &"move", [id], Vector2.RIGHT)
	if runner.submit(first) != &"accepted":
		return "Paused submission rejected."
	first.entity_ids[0] = 0
	first.target_position = Vector2.ZERO
	runner.submit(Order.new(1, &"move", [id], Vector2.UP, &"append"))
	runner.advance(100.0)
	runner.step()
	var unit := world.character(id)
	if world.tick != 0 or world.pending_commands.size() != 2 or not unit.order_queue.is_empty():
		return "Pause advanced time or consumed queued commands."
	runner.set_speed(1)
	runner.advance(1.0 / 60)
	if world.tick != 1 or unit.order_queue.size() != 2 or not world.pending_commands.is_empty():
		return "Resume lost fractional time or did not drain FIFO."
	var orders := unit.order_queue
	if orders[0].sequence != 1 or orders[1].sequence != 2 or orders[0].target_position != Vector2.RIGHT:
		return "Queue order or submitted snapshot changed."
	runner.submit(Order.new(1, &"move", [id], Vector2.DOWN))
	runner.step()
	if orders.size() != 1 or orders[0].sequence != 3 or unit.position_xz != Vector2.ZERO:
		return "Replacement changed position or retained stale orders."
	return ""


static func rejections(_scene: Node) -> String:
	var world := State.new()
	var runner := Runner.new(world)
	var own := world.create_character(Vector2.ZERO)
	var other := world.create_character(Vector2.ONE, 2)
	var cases := [
		[null, &"unsupported_command"],
		[Order.new(1, &"unknown", [own], Vector2.ZERO), &"unsupported_command"],
		[Order.new(0, &"move", [own], Vector2.ZERO), &"invalid_issuer"],
		[Order.new(1, &"move", [], Vector2.ZERO), &"invalid_entity"],
		[Order.new(1, &"move", [own, 0], Vector2.ZERO), &"invalid_entity"],
		[Order.new(1, &"move", [own, own], Vector2.ZERO), &"invalid_entity"],
		[Order.new(1, &"move", [own, other], Vector2.ZERO), &"not_owned"],
		[Order.new(1, &"move", [own], Vector2.INF), &"invalid_target"],
		[Order.new(1, &"move", [own], Vector2.ZERO, &"bad"), &"invalid_queue_mode"]
	]
	for pair: Array in cases:
		if runner.submit(pair[0]) != pair[1]:
			return "Expected rejection: " + str(pair[1])
	if not world.pending_commands.is_empty() or world.next_sequence != 1:
		return "Rejected commands changed the queue."
	return ""


static func revalidation(_scene: Node) -> String:
	var world := State.new()
	var runner := Runner.new(world)
	var a := world.create_character(Vector2.ZERO)
	var b := world.create_character(Vector2.ONE)
	var c := world.create_character(Vector2.RIGHT)
	var d := world.create_character(Vector2.UP)
	var results: Array[StringName] = []
	runner.command_processed.connect(func(_seq: int, code: StringName): results.append(code))
	for id in [b, c, d]:
		runner.submit(Order.new(1, &"move", [a, id], Vector2.ONE))
	runner.submit(Order.new(1, &"move", [a], Vector2.ZERO, &"append"))
	world.remove_character(b)
	world.character(c).owner_id = 2
	world.character(d).alive = false
	runner.step()
	if results != [&"invalid_entity", &"not_owned", &"not_alive", &"accepted"]:
		return "Tick did not revalidate commands in order."
	if world.character(a).order_queue.size() != 1:
		return "Rejected group command was applied partially."
	return ""


static func session_reset(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	session.new_game()
	session._physics_process(1.0 / 30)
	if session.world.tick != 1:
		return "Physics callback not connected."
	session.runner.set_speed(0)
	var id := session.create_character(Vector2.ZERO)
	session.runner.submit(Order.new(1, &"move", [id], Vector2.ONE))
	session.new_game()
	if session.world.tick != 0 or not session.world.pending_commands.is_empty():
		return "New session inherited time or commands."
	if session.runner.advance(1.0 / 30) != 1 or session.world.tick != 1:
		return "New runner retained pause or old world."
	return ""
