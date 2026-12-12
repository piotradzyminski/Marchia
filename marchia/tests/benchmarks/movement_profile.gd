extends SceneTree

const State := preload("res://scripts/core/world_state.gd")
const Nav := preload("res://scripts/navigation/navigation_service.gd")
const Order := preload("res://scripts/core/command.gd")

class ProfileRunner extends "res://scripts/core/simulation_runner.gd":
	var times := PackedInt64Array()
	var delays := PackedInt64Array()
	var queues := PackedInt32Array()
	var issued: Dictionary[int, int] = {}
	var failures := 0
	var arrivals := 0
	var stalled := 0
	var moved := 0
	var solved := 0
	var units: Array[State.CharacterState] = []

	func step() -> void:
		var before := _navigation.pending_count()
		var submitted := 0
		for unit in units:
			if unit.order_queue.is_empty():
				var p := unit.position_xz
				var goal := Vector2(26.5 if p.x < 14 else 2.5, p.y)
				submit(Order.new(1, &"move", [unit.id], goal))
				issued[unit.id] = _world.tick + 1
				submitted += 1
		var start := Time.get_ticks_usec()
		super.step()
		times.append(Time.get_ticks_usec() - start)
		queues.append(_navigation.pending_count())
		solved += before + submitted - _navigation.pending_count()
		for unit in units:
			if unit.position_xz != unit.previous_xz:
				moved += 1
				if issued.has(unit.id) and issued[unit.id] > 0:
					delays.append(_world.tick - issued[unit.id] + 1)
					issued.erase(unit.id)
			if unit.order_queue.is_empty():
				match unit.movement_status:
					&"arrived": arrivals += 1
					&"blocked": stalled += 1
					_: failures += 1

	func reset_metrics() -> void:
		times.clear()
		queues.clear()
		delays.clear()
		issued.clear()
		moved = 0
		failures = 0
		stalled = 0
		arrivals = 0
		solved = 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[0] not in ["50", "200"] or args[1] not in ["1", "4"]:
		quit(2)
		return
	var count := int(args[0])
	var speed := int(args[1])
	var world := State.new()
	var nav := Nav.new(Rect2i(0, 0, 30, 404))
	var runner := ProfileRunner.new(world, nav)
	runner.set_speed(speed)
	var obstacles: Array[Vector2i] = []
	for i in count:
		var row := 2 + i * 2
		var id := world.create_character(Vector2(2.5, row + 0.5))
		runner.units.append(world.character(id))
		if i % 5 == 0:
			obstacles.append(Vector2i(14, row))
	nav.set_footprint(-1, obstacles)
	for i in 30 * 60:
		runner.advance(1.0 / 60)
	runner.reset_metrics()
	for i in 120 * 60:
		runner.advance(1.0 / 60)
	runner.times.sort()
	runner.queues.sort()
	runner.delays.sort()
	var n := runner.times.size()
	if n != 3600 * speed or runner.delays.is_empty():
		quit(1)
		return
	print("units=%d speed=%d ticks=%d" % [count, speed, n])
	for q: float in [0.50, 0.95, 0.99, 1.0]:
		var index := ceili(q * n) - 1
		print("q=%.2f step_us=%d queue=%d delay_ticks=%d" % [q, runner.times[index],
			runner.queues[index], runner.delays[ceili(q * runner.delays.size()) - 1]])
	print("moving=%.2f%% solved=%d arrivals=%d failed=%d blocked=%d" % [
		100.0 * runner.moved / (n * count), runner.solved, runner.arrivals, runner.failures, runner.stalled])
	quit(0 if runner.failures + runner.stalled == 0 else 1)
