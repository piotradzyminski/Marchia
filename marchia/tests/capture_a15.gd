extends SceneTree

const Reference := preload("res://scenes/debug/art_reference.gd")
var sample: Reference


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1920, 1080)
	if change_scene_to_file("res://scenes/debug/art_reference.tscn") != OK:
		quit(1)
		return
	await scene_changed
	sample = current_scene
	if sample.people.size() != 6 or sample.steps.size() != 2:
		push_error("Incomplete reference scene")
		quit(1)
		return
	sample.set_process(false)
	sample._process(2.5)
	await _save("zoom_near_1080p", 20)
	await _save("zoom_mid_1080p", 40)
	await _save("zoom_far_1080p", 60)
	sample.set_variant(1)
	await _save("full", 40)
	sample.set_variant(2)
	await _save("mip", 40)
	sample.set_variant(0)
	sample.set_evening(true)
	await _save("local_light", 20)
	sample.set_evening(false)
	for i in 5:
		sample._process(0.1)
		sample.get_node("CameraRig").pan(Vector2.RIGHT, 0.02)
		await _save("motion%d" % i, 20, "res://.godot/")
	sample.get_node("CameraRig").position = Vector3.ZERO
	root.size = Vector2i(1280, 720)
	await _save("zoom_mid_720p", 40)
	quit(0)


func _save(file: String, zoom: int, folder := "res://docs/art/a15/") -> void:
	root.get_camera_3d().size = zoom
	for frame in 4:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	print(file, " ", image.get_size(), " draw calls ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	if image.get_size() != root.size or image.save_png(folder + file + ".png") != OK:
		push_error(file)
		quit(1)
