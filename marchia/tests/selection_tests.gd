extends RefCounted

const Selection := preload("res://scripts/presentation/selection.gd")


static func _button(view: Viewport, point: Vector2, down: bool, shift := false) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.pressed = down
	event.shift_pressed = shift
	view.push_input(event, true)


static func _gesture(view: Viewport, start: Vector2, end: Vector2, shift := false) -> void:
	_button(view, start, true, shift)
	var motion := InputEventMouseMotion.new()
	motion.position = end
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	view.push_input(motion, true)
	_button(view, end, false, shift)


static func _key(view: Viewport, code: Key, ctrl := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.ctrl_pressed = ctrl
	event.pressed = true
	view.push_input(event, true)
	event.pressed = false
	view.push_input(event, true)


static func _feet(ui: Selection, id: int) -> Vector2:
	return ui.rig.camera.unproject_position(ui.session.world_view.unit_view(id).global_position)


static func gestures(scene: Node) -> String:
	var ui: Selection = scene.get_node("HUD/Selection")
	var view := scene.get_viewport()
	var a := _feet(ui, 1)
	var b := _feet(ui, 2)
	var c := _feet(ui, 3)
	_gesture(view, a + Vector2.UP * 8, a + Vector2.UP * 4)
	if ui.selected_ids() != [1]:
		return "Short drag should select the sprite."
	_gesture(view, b, b, true)
	if ui.selected_ids() != [1, 2]:
		return "Shift did not extend selection."
	_gesture(view, a, a, true)
	if ui.selected_ids() != [2]:
		return "Shift did not toggle selection."
	_gesture(view, c + Vector2.ONE * 3, a - Vector2.ONE * 3)
	if ui.selected_ids() != [1, 2, 3]:
		return "Reverse box missed feet."
	_gesture(view, a - Vector2.ONE * 3, b + Vector2.ONE * 3, true)
	if ui.selected_ids() != [3]:
		return "Shift box did not toggle IDs."
	_gesture(view, Vector2.ONE, Vector2.ONE)
	if not ui.selected_ids().is_empty():
		return "Empty click did not clear selection."
	return ""


static func groups(scene: Node) -> String:
	var ui: Selection = scene.get_node("HUD/Selection")
	var view := scene.get_viewport()
	ui.session.runner.set_speed(0)
	_gesture(view, _feet(ui, 1) - Vector2.ONE * 3, _feet(ui, 2) + Vector2.ONE * 3)
	_key(view, KEY_1, true)
	_gesture(view, _feet(ui, 3), _feet(ui, 3))
	_key(view, KEY_9, true)
	ui.session.world_view.rebuild(ui.session.world)
	_key(view, KEY_1)
	if ui.selected_ids() != [1, 2] or ui.rig.position != Vector3.ZERO:
		return "First recall failed after view rebuild."
	_key(view, KEY_1)
	if not ui.rig.position.is_equal_approx(Vector3(1, 0, 2.5)):
		return "Second recall should center camera."
	_key(view, KEY_9)
	if ui.selected_ids() != [3]:
		return "Group 9 overwritten."
	ui.session.new_game()
	_key(view, KEY_9)
	if not ui.selected_ids().is_empty():
		return "Selection leaked across sessions."
	return ""


static func restrictions(scene: Node) -> String:
	var ui: Selection = scene.get_node("HUD/Selection")
	var view := scene.get_viewport()
	var a := _feet(ui, 1)
	var c := _feet(ui, 3)
	var start := a - Vector2.ONE * 4
	var end := c + Vector2.ONE * 4
	_gesture(view, start, end)
	_key(view, KEY_1, true)
	ui.session.world.character(1).alive = false
	ui.session.world.character(2).owner_id = 2
	_key(view, KEY_1)
	if ui.selected_ids() != [3]:
		return "Group retained dead or foreign units."
	_gesture(view, start, end)
	if ui.selected_ids() != [3]:
		return "Box accepted dead or foreign units."
	_gesture(view, a, a)
	if not ui.selected_ids().is_empty():
		return "Click accepted dead unit."
	ui.session.remove_character(3)
	_key(view, KEY_1)
	if not ui.selected_ids().is_empty():
		return "Deleted unit reselected."
	return ""


static func panel(scene: Node) -> String:
	var ui: Selection = scene.get_node("HUD/Selection")
	var view := scene.get_viewport()
	var panel_node: Control = scene.get_node("HUD/Panel")
	var a := _feet(ui, 1)
	var b := _feet(ui, 2)
	_gesture(view, a, a)
	panel_node.global_position = b - Vector2(10, 10)
	_gesture(view, b, b)
	_gesture(view, b, Vector2.ONE)
	_gesture(view, Vector2.ONE, b)
	if ui.selected_ids() != [1] or ui._dragging:
		return "HUD leaked click or drag."
	return ""
