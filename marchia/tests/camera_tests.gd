extends RefCounted

const Rig = preload("res://scripts/presentation/camera_rig.gd")


static func movement(scene: Node) -> String:
	var keys := {"camera_up": KEY_W, "camera_left": KEY_A, "camera_down": KEY_S, "camera_right": KEY_D}
	for action: String in keys:
		var key := InputEventKey.new()
		key.physical_keycode = keys[action]
		if not InputMap.event_is_action(key, action):
			return "Missing key mapping for " + action
	var rig: Rig = scene.get_node("CameraRig")
	rig.pan(Vector2.UP, 0.1)
	if not rig.position.is_equal_approx(Vector3(-1, 0, -1).normalized()):
		return "W should move up the screen."
	rig.pan(Vector2.RIGHT, 100.0)
	if not rig.position.is_equal_approx(Vector3(12, 0, -12)):
		return "Camera focus escaped the map."
	return ""


static func _mouse(view: Viewport, point: Vector2, button: MouseButton) -> void:
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = button
	event.pressed = true
	view.push_input(event, true)
	event.pressed = false
	view.push_input(event, true)


static func zoom(scene: Node) -> String:
	var view := scene.get_viewport()
	var center := view.get_visible_rect().get_center()
	for i in 25:
		_mouse(view, center, MOUSE_BUTTON_WHEEL_DOWN)
	if view.get_camera_3d().size != 60.0:
		return "Zoom out limit failed."
	for i in 25:
		_mouse(view, center, MOUSE_BUTTON_WHEEL_UP)
	if view.get_camera_3d().size != 20.0:
		return "Zoom in limit failed."
	return ""


static func picking(scene: Node) -> String:
	var view := scene.get_viewport()
	var rig: Rig = scene.get_node("CameraRig")
	var panel: Control = scene.get_node("HUD/Panel")
	var empty := rig.coordinates.text
	await scene.get_tree().physics_frame
	_mouse(view, view.get_visible_rect().get_center(), MOUSE_BUTTON_LEFT)
	await scene.get_tree().physics_frame
	if rig.coordinates.text == empty:
		return "No terrain hit."
	var previous := rig.coordinates.text
	var ui := panel.get_global_rect().get_center()
	_mouse(view, ui, MOUSE_BUTTON_RIGHT)
	_mouse(view, ui, MOUSE_BUTTON_WHEEL_UP)
	await scene.get_tree().physics_frame
	if rig.coordinates.text != previous or rig.camera.size != 30.0:
		return "Input leaked through HUD."
	_mouse(view, Vector2(5, 5), MOUSE_BUTTON_RIGHT)
	await scene.get_tree().physics_frame
	if rig.coordinates.text != empty:
		return "Miss should clear the coordinates."
	return ""
