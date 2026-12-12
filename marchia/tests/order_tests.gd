extends RefCounted

const Gestures := preload("res://tests/selection_tests.gd")
const Selection := preload("res://scripts/presentation/selection.gd")
const Order := preload("res://scripts/core/command.gd")


static func right(view: Viewport, point: Vector2, shift := false) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.position = point
	event.pressed = true
	event.shift_pressed = shift
	view.push_input(event, true)
	event.pressed = false
	view.push_input(event, true)


static func target(ui: Selection, point: Vector2, shift := false) -> void:
	right(ui.get_viewport(), ui.rig.camera.unproject_position(Vector3(point.x, 0, point.y)), shift)


static func march(scene: Node) -> String:
	var ui: Selection = scene.get_node("HUD/Selection")
	var view := scene.get_viewport()
	var session := ui.session
	session.set_physics_process(false)
	await scene.get_tree().physics_frame
	Gestures._gesture(view, Gestures._feet(ui, 1) - Vector2.ONE * 5, Gestures._feet(ui, 3) + Vector2.ONE * 5)
	var first := Vector2(6.5, 6.5)
	var last := Vector2(6.5, -5.5)
	target(ui, first)
	target(ui, last, true)
	await scene.get_tree().physics_frame
	session.runner.step()
	for id in session.world.character_ids():
		var queue := session.world.character(id).order_queue
		if queue.size() != 2 or queue[0].sequence != 1 or queue[1].sequence != 2:
			return "Missing group queue."
		if queue[0].target_position.distance_to(first) > 1.01 or queue[1].target_position.distance_to(last) > 1.01:
			return "Wrong group targets."
	var visited: Dictionary[int, bool] = {}
	for i in 550:
		session.runner.step()
		for id in session.world.character_ids():
			if session.world.character(id).position_xz.distance_to(first) < 1.01:
				visited[id] = true
	for id in session.world.character_ids():
		var unit := session.world.character(id)
		if not visited.has(id) or unit.position_xz.distance_to(last) > 1.01 or unit.movement_status != &"arrived":
			return "March failed for %d at %s (%s)" % [id, unit.position_xz, unit.movement_status]
	return ""


static func controls(scene: Node) -> String:
	var ui: Selection = scene.get_node("HUD/Selection")
	var view := scene.get_viewport()
	var session := ui.session
	session.set_physics_process(false)
	await scene.get_tree().physics_frame
	var unit := session.world.character(1)
	var foot := Gestures._feet(ui, 1)
	Gestures._gesture(view, foot, foot)
	target(ui, Vector2(6, 6))
	target(ui, Vector2(6, 7), true)
	target(ui, Vector2(-6, 6))
	await scene.get_tree().physics_frame
	for i in 12:
		session.runner.step()
	if unit.order_queue.size() != 1 or unit.order_queue[0].sequence != 3 or unit.position_xz.x >= 0:
		return "Replacement did not redirect march."
	var before := unit.position_xz
	target(ui, Vector2(-6, 5), true)
	Gestures._key(view, KEY_X)
	await scene.get_tree().physics_frame
	session.runner.step()
	if unit.movement_status != &"idle" or unit.position_xz != before or not unit.order_queue.is_empty() or session.runner.path_for(1) != null:
		return "Stop did not cancel movement and queue."
	session.runner.set_speed(0)
	target(ui, Vector2(4, 7))
	Gestures._key(view, KEY_H)
	await scene.get_tree().physics_frame
	session.runner.step()
	if session.world.pending_commands.size() != 2 or unit.movement_status != &"idle":
		return "Pause lost pending controls."
	session.runner.set_speed(1)
	session.runner.step()
	if unit.movement_status != &"holding" or unit.position_xz != before or not unit.order_queue.is_empty():
		return "Hold did not cancel the previous order."
	target(ui, Vector2(-4, 6))
	await scene.get_tree().physics_frame
	session.runner.step()
	session.runner.step()
	if unit.movement_status != &"moving" or unit.position_xz == before:
		return "Move did not release hold."
	return ""


static func input_guards(scene: Node) -> String:
	var ui: Selection = scene.get_node("HUD/Selection")
	var view := scene.get_viewport()
	var session := ui.session
	session.set_physics_process(false)
	await scene.get_tree().physics_frame
	target(ui, Vector2.ZERO)
	var a := Gestures._feet(ui, 1)
	var b := Gestures._feet(ui, 2)
	Gestures._gesture(view, a, a)
	var panel: Control = scene.get_node("HUD/Panel")
	panel.global_position = Vector2(300, 180)
	right(view, panel.get_global_rect().get_center())
	right(view, Vector2.ONE)
	target(ui, Vector2(5, 5))
	Gestures._gesture(view, b, b)
	await scene.get_tree().physics_frame
	var pending := session.world.pending_commands
	if pending.size() != 1 or pending[0].entity_ids != PackedInt64Array([1]):
		return "HUD leak, miss or selection changed before ray resolution."
	if session.runner.submit(Order.new(1, &"hold", [1], Vector2.ZERO, &"append")) != &"invalid_queue_mode":
		return "Hold must replace orders."
	target(ui, Vector2(6, 6))
	session.new_game()
	await scene.get_tree().physics_frame
	if not session.world.pending_commands.is_empty():
		return "Stale click crossed reset."
	return ""
