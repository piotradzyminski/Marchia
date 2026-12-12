extends RefCounted

const Select := preload("res://tests/selection_tests.gd")
const Controls := preload("res://tests/order_tests.gd")
const Selection := preload("res://scripts/presentation/selection.gd")
const Motion := preload("res://tests/movement_tests.gd")
const State := preload("res://scripts/core/world_state.gd")
const Runner := preload("res://scripts/core/simulation_runner.gd")
const Nav := preload("res://scripts/navigation/navigation_service.gd")
const Order := preload("res://scripts/core/command.gd")


static func building(_scene: Node) -> String:
	var nav := Nav.new(Rect2i(0, 0, 16, 12))
	var world := State.new()
	var runner := Runner.new(world, nav)
	var house: Array[Vector2i] = []
	for x in range(5, 10):
		for y in range(4, 8):
			house.append(Vector2i(x, y))
	if not nav.set_footprint(1, house):
		return "House footprint rejected."
	var unit := world.character(world.create_character(Vector2(2.5, 6.5)))
	var goal := Vector2(13.5, 6.5)
	runner.submit(Order.new(1, &"move", [unit.id], goal))
	var detour := false
	for tick in 360:
		runner.step()
		var error := Motion._check(world, nav)
		if not error.is_empty():
			return error
		var p := unit.position_xz
		if p.x >= 5 and p.x <= 10:
			if p.y > 3.7 and p.y < 8.3:
				return "Insufficient clearance around house."
			detour = true
	if not detour or unit.movement_status != &"arrived" or unit.position_xz.distance_to(goal) > 0.001:
		return "Did not reach the other side of the house."
	runner.submit(Order.new(1, &"move", [unit.id], Vector2(7.5, 6.5)))
	for tick in 3:
		runner.step()
	if unit.movement_status != &"no_path" or unit.position_xz.distance_to(goal) > 0.001:
		return "Blocked target must fail without displacement."
	return ""


static func twenty(scene: Node) -> String:
	var tree := scene.get_tree()
	if tree.change_scene_to_file("res://scenes/debug/rts_twenty.tscn") != OK:
		return "Cannot load RTS scenario."
	await tree.scene_changed
	var ui: Selection = tree.current_scene.get_node("HUD/Selection")
	var session := ui.session
	var world := session.world
	var view := tree.root
	session.set_physics_process(false)
	await tree.physics_frame
	var bounds := Rect2(Select._feet(ui, 1), Vector2.ZERO)
	var ids := world.character_ids()
	if ids.size() != 20:
		return "Expected 20 residents."
	for id in ids:
		bounds = bounds.expand(Select._feet(ui, id))
	Select._gesture(view, bounds.position - Vector2.ONE * 8, bounds.end + Vector2.ONE * 8)
	if ui.selected_ids() != ids:
		return "Box did not select all 20 IDs."
	Select._key(view, KEY_1, true)
	Select._gesture(view, Vector2.ONE, Vector2.ONE)
	if not ui.selected_ids().is_empty():
		return "Failed to clear selection."
	Select._key(view, KEY_1)
	if ui.selected_ids() != ids:
		return "Group did not restore IDs."
	var panel: Control = tree.current_scene.get_node("HUD/Panel")
	Controls.right(view, panel.get_global_rect().get_center())
	Controls.target(ui, Vector2(5.5, 6.5))
	Controls.target(ui, Vector2(6.5, -6.5), true)
	await tree.physics_frame
	if world.pending_commands.size() != 2:
		return "Unexpected click under HUD or missing command."
	var first: Dictionary[int, Vector2] = {}
	var last: Dictionary[int, Vector2] = {}
	var visited: Dictionary[int, bool] = {}
	var started: Dictionary[int, int] = {}
	var peak := 0
	for tick in 900:
		session.runner.step()
		peak = maxi(peak, session.navigation.pending_count())
		var error := Motion._check(world, session.navigation)
		if not error.is_empty():
			return error
		for id in ids:
			var unit := world.character(id)
			if tick == 0:
				var queue := unit.order_queue
				if queue.size() != 2 or queue[0].sequence != 1 or queue[1].sequence != 2:
					return "Missing waypoints for %d" % id
				first[id] = queue[0].target_position
				last[id] = queue[1].target_position
			if unit.position_xz != unit.previous_xz and not started.has(id):
				started[id] = world.tick
			if unit.position_xz.distance_to(first[id]) < 0.001:
				visited[id] = true
		if visited.size() == 20 and session.navigation.pending_count() == 0:
			var finished := true
			for id in ids:
				var unit := world.character(id)
				if unit.movement_status != &"arrived" or unit.position_xz.distance_to(last[id]) > 0.001:
					finished = false
			if finished and started.size() == 20:
				print("RTS 20/20 both goals, tick=", world.tick, " last start=", started.values().max(), " peak queue=", peak)
				return ""
	for id in ids:
		var unit := world.character(id)
		if not visited.has(id) or unit.movement_status != &"arrived":
			print(id, " first=", visited.has(id), " ", unit.movement_status, " ", unit.position_xz, " goals=", first[id], last[id])
	return "Group failed to reach both destinations."
