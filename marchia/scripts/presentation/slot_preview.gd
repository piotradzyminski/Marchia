extends RefCounted

const Formations := preload("res://scripts/formations/formation_system.gd")


static func _screen(camera: Camera3D, point: Vector2) -> Vector2:
	return camera.unproject_position(Vector3(point.x, 0, point.y))


static func paint(canvas: Node2D, camera: Camera3D, layout: Formations.Layout, anchor: Vector2) -> void:
	for i in layout.slots.size():
		var center := _screen(camera, layout.slots[i])
		var blocked := layout.blocked.has(i)
		canvas.draw_circle(center, 8, Color("17242e"))
		canvas.draw_circle(center, 6, Color("ff745c") if blocked else (Color("ffb454") if layout.missing > 0 else Color("68efbc")))
		if blocked:
			canvas.draw_line(center - Vector2.ONE * 4, center + Vector2.ONE * 4, Color.BLACK, 2)
	arrow(canvas, camera, anchor, layout.facing)


static func arrow(canvas: Node2D, camera: Camera3D, anchor: Vector2, front: Vector2) -> void:
	var tip := _screen(camera, anchor + front * 1.5)
	var direction := (tip - _screen(camera, anchor)).normalized()
	canvas.draw_line(_screen(camera, anchor), tip, Color.GOLD, 3)
	for angle in [-0.55, 0.55]:
		canvas.draw_line(tip, tip - direction.rotated(angle) * 11, Color.GOLD, 3)
