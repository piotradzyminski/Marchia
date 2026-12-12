extends Node

const Sample := preload("res://scenes/debug/sample_sprite.gd")
const WOOD := "61402d"
const LEAVES := ["395634", "597532", "77903c", "a1ac47"]
@onready var terrain: Node3D = $WorldView/Terrain
@onready var sun: DirectionalLight3D = $WorldView/DirectionalLight3D
var random := RandomNumberGenerator.new()
var people: Array[Sprite3D] = []
var steps: Array[Texture2D] = []
var lamp := OmniLight3D.new()
var elapsed := 0.0
var variant := 0


func _ready() -> void:
	random.seed = 1504
	for rock in [&"TallRock", &"LowRock", &"SmallRock"]:
		terrain.get_node(NodePath(rock)).hide()
	_meadow()
	_cottage()
	_orchard()
	_people()
	set_evening(false)
	$CameraRig/Camera3D.size = 20.0


func _box(pos: Vector3, dimensions: Vector3, tint: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = dimensions
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(tint)
	material.roughness = 1.0
	shape.material = material
	part.mesh = shape
	terrain.add_child(part)
	part.position = pos
	return part


func _meadow() -> void:
	var image := Image.create_empty(384, 384, false, Image.FORMAT_RGB8)
	var noise := FastNoiseLite.new()
	noise.frequency = 0.035
	for y in 384:
		var bend := 7.0 * sin(y * 0.03)
		for x in 384:
			var n := noise.get_noise_2d(x, y)
			var road := absf(x - 192 - bend) < 21 + n * 9 + random.randf_range(-2, 2)
			var base := Color("bd955e") if road else Color("829646")
			image.set_pixel(x, y, base * (1.0 + n * 0.29 + random.randf_range(-0.04, 0.04)))
	var grass := StandardMaterial3D.new()
	grass.albedo_texture = ImageTexture.create_from_image(image)
	grass.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	terrain.get_node("Ground").material_override = grass
	for i in 2:
		var size := Vector3(9 - i * 2, 0.8, 7 - i * 2)
		var hill := _box(Vector3(-7, 0.4 + i * 0.8, -8), size, "776049")
		var cap := _box(hill.position + Vector3.UP * 0.34, size + Vector3(0.06, -0.64, 0.06), "94a74f")
		hill.create_trimesh_collision()
		cap.create_trimesh_collision()
	for i in 100:
		var x := random.randf_range(-11, 11)
		if absf(x) > 2:
			var pos := Vector3(x, 0.07, random.randf_range(-11, 11))
			_box(pos, Vector3(0.15, 0.14, 0.14), "ffdc77" if i % 4 == 0 else "557335")


func _cottage() -> void:
	var origin := Vector3(-5, 0, 2)
	_box(origin + Vector3.UP * 1.4, Vector3(5, 2.8, 4), "d9bc86")
	_box(origin + Vector3.UP * 0.23, Vector3(5.2, 0.46, 4.2), "79736a")
	for x in [-2.5, 0, 2.5]:
		_box(origin + Vector3(x, 1.45, 2), Vector3(0.23, 2.9, 0.23), WOOD)
	for i in 8:
		_box(origin + Vector3(0, 2.9 + i * 0.2, 0), Vector3(5, 0.21, 4 - i * 0.5), WOOD)
	for side in [-1, 1]:
		for i in 10:
			var z: float = side * (0.13 + i * 0.26)
			var roof := _box(origin + Vector3(0, 4.65 - absf(z) * 0.8, z),
				Vector3(6, 0.32, 0.39), "b47c39" if i % 3 else "cd9748")
			roof.rotation.x = side * atan(0.8)
		for x in [-3, 3]:
			var edge := _box(origin + Vector3(x, 3.64, side * 1.29), Vector3(0.2, 0.34, 3.5), WOOD)
			edge.rotation.x = side * atan(0.8)
		_box(origin + Vector3(2.54, 1.42, side * 1.9), Vector3(0.22, 2.84, 0.22), WOOD)
		_box(origin + Vector3(side * 1.25, 1.57, 2.04), Vector3(1, 1, 0.14), WOOD)
		for pane in [-0.18, 0.18]:
			_box(origin + Vector3(side * 1.25 + pane, 1.57, 2.13), Vector3(0.29, 0.68, 0.05), "ffbb52")
	_box(origin + Vector3.UP * 4.75, Vector3(6.4, 0.28, 0.33), WOOD)
	_box(origin + Vector3(-1.6, 4, 0.95), Vector3(0.69, 2.6, 0.74), "807267")
	_box(origin + Vector3(2.61, 1.1, 0), Vector3(0.25, 2.2, 1.55), "392b26")
	_box(origin + Vector3(2.76, 1, 0), Vector3(0.08, 2, 1.14), "92603a")
	for y in [0.42, 1.62]:
		_box(origin + Vector3(2.82, y, 0), Vector3(0.09, 0.13, 1.14), WOOD)
	_box(origin + Vector3(3.13, 0.1, 0), Vector3(0.9, 0.2, 1.6), "93877a")
	_box(origin + Vector3(2.86, 1.85, 1.11), Vector3(0.27, 0.45, 0.27), "ffdf74")
	terrain.add_child(lamp)
	lamp.position = origin + Vector3(3.42, 1.85, 1.11)
	lamp.light_color = Color("ffac4a")
	lamp.omni_range = 5.0


func _orchard() -> void:
	var tree := Vector3(3.8, 0, -4.7)
	_box(tree + Vector3.UP * 2.4, Vector3(0.73, 4.8, 0.73), WOOD)
	for i in 35:
		var offset := Vector3(random.randf_range(-1.55, 1.55), random.randf_range(-1, 1), random.randf_range(-1.55, 1.55))
		_box(tree + Vector3.UP * 5.2 + offset, Vector3.ONE * random.randf_range(1.2, 2.1),
			LEAVES[int((offset.y + 1) * 1.99)])
	for bush in [Vector3(5, 0, -6), Vector3(7, 0, 4), Vector3(-8, 0, 6), Vector3(-6, 1.62, -9)]:
		for i in 8:
			_box(bush + Vector3(random.randf_range(-1, 1), 0.4, random.randf_range(-0.6, 0.6)),
				Vector3.ONE * random.randf_range(0.6, 1.1), LEAVES[i % 3])
	for i in 6:
		var pos := Vector3(5, 0.2 + floori(i / 3.0) * 0.41, 1 + (i % 3) * 0.42)
		_box(pos, Vector3(2.3, 0.4, 0.4), WOOD)
		_box(pos + Vector3.RIGHT * 1.16, Vector3(0.03, 0.31, 0.31), "dea75e")


func _people() -> void:
	var points := [Vector3(0, 0, 1), Vector3(1.9, 0, 4), Vector3(-5, 1.62, -7),
		Vector3(2.5, 0, -4.5), Vector3(-7.65, 0, 4.04), Vector3(5, 0, -2.6)]
	var colors := ["de4430", "249eaa", "925fc9", "e47c34", "de5552", "4473cf"]
	for i in points.size():
		var person := Sample.new()
		person.setup(Color(colors[i]))
		terrain.add_child(person)
		person.position = points[i]
		person.flip_h = i % 2 == 1
		var contact := MeshInstance3D.new()
		var disk := CylinderMesh.new()
		disk.height = 0.012
		disk.top_radius = 0.39
		disk.bottom_radius = 0.39
		var shade := StandardMaterial3D.new()
		shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shade.albedo_color = Color(0.12, 0.08, 0.06, 0.55)
		disk.material = shade
		contact.mesh = disk
		person.add_child(contact)
		contact.position.y = 0.015
		people.append(person)
	for pose in [1, 2]:
		steps.append(people[0].draw_pose(Color(colors[0]), pose))
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.outer_radius = 0.84
	torus.inner_radius = 0.69
	var gold := StandardMaterial3D.new()
	gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.albedo_color = Color("ffeb63")
	torus.material = gold
	ring.mesh = torus
	terrain.add_child(ring)
	ring.position = people[1].position + Vector3.UP * 0.08


func _process(delta: float) -> void:
	# Presentation loop only. No gameplay state or navigation.
	elapsed += delta
	var t := fmod(elapsed, 10.0)
	people[0].position.z = 4.0 - 1.6 * absf(t - 5.0)
	people[0].flip_h = t < 5
	people[0].texture = steps[int(elapsed * 6) % 2]


func set_evening(warm: bool) -> void:
	sun.light_energy = 0.48 if warm else 1.45
	sun.light_color = Color("ffae78") if warm else Color("fff4df")
	lamp.light_energy = 5.0 if warm else 0.8


func set_variant(index: int) -> void:
	variant = index
	for person in people:
		person.billboard = [BaseMaterial3D.BILLBOARD_FIXED_Y, BaseMaterial3D.BILLBOARD_ENABLED,
			BaseMaterial3D.BILLBOARD_DISABLED][index]
		person.rotation.y = PI / 4 if index == 2 else 0.0
		person.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS if index == 2 else BaseMaterial3D.TEXTURE_FILTER_NEAREST


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_L: set_evening(lamp.light_energy < 2)
			KEY_B: set_variant((variant + 1) % 3)
			KEY_1: $CameraRig/Camera3D.size = 20
			KEY_2: $CameraRig/Camera3D.size = 40
			KEY_3: $CameraRig/Camera3D.size = 60
