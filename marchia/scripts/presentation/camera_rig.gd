extends Node3D

const PAN_SPEED := 10.0
const TERRAIN_MASK := 1

@export var ground: MeshInstance3D
@export var coordinates: Label
@onready var camera: Camera3D = $Camera3D
var _rays: Array[PhysicsRayQueryParameters3D] = []


func _ready() -> void:
	coordinates.text = tr("X  —     Z  —")


func _process(delta: float) -> void:
	if get_viewport().gui_get_focus_owner() == null:
		pan(Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down"), delta)


func pan(direction: Vector2, delta: float) -> void:
	var right := global_basis.x
	var forward := Vector3.UP.cross(right)
	var target := global_position + (right * direction.x - forward * direction.y) * PAN_SPEED * delta
	center_on(target)


func center_on(target: Vector3) -> void:
	# The prototype can fit entirely in view, so constrain the focus, not the viewport.
	var bounds := ground.global_transform * ground.get_aabb()
	global_position = Vector3(
		clampf(target.x, bounds.position.x, bounds.end.x),
		global_position.y,
		clampf(target.z, bounds.position.z, bounds.end.z)
	)


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or not event.pressed:
		return
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			var step := -2.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 2.0
			camera.size = clampf(camera.size + step, 20.0, 60.0)
		MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
			pick_ground(event.position)
		_:
			return
	get_viewport().set_input_as_handled()


func pick_ground(point: Vector2) -> void:
	_rays.append(ground_ray(point))


func ground_ray(point: Vector2) -> PhysicsRayQueryParameters3D:
	var origin := camera.project_ray_origin(point)
	var end := origin + camera.project_ray_normal(point) * camera.far
	return PhysicsRayQueryParameters3D.create(origin, end, TERRAIN_MASK)


func resolve_ground(ray: PhysicsRayQueryParameters3D) -> Vector2:
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		coordinates.text = tr("X  —     Z  —")
		return Vector2.INF
	var point: Vector3 = hit.position
	coordinates.text = tr("X  %.1f     Z  %.1f") % [point.x, point.z]
	return Vector2(point.x, point.z)


func _physics_process(_delta: float) -> void:
	for ray in _rays:
		resolve_ground(ray)
	_rays.clear()
