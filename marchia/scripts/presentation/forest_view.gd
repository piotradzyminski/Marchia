extends Node3D

const Session := preload("res://scripts/core/game_session.gd")
@onready var session: Session = $"../GameSession"
var _crowns: Array[Node3D] = []
var _remaining := -1


func _ready() -> void:
	var area := session.forest_cells
	var trunk := _mesh(0.13, 0.75, Color("795138"))
	var foliage := [_mesh(0.68, 1.65, Color("28614b")), _mesh(0.64, 1.5, Color("417b50"))]
	var tip := _mesh(0.48, 1.25, Color("64914e"))
	for x in range(area.position.x, area.end.x):
		for z in range(area.position.y, area.end.y):
			var p := session.navigation.cell_to_world(Vector2i(x, z))
			var base := Vector3(p.x, 0, p.y)
			_part(self, trunk, base + Vector3.UP * 0.375)
			var crown := _part(self, foliage[(x + z) % 2], base + Vector3.UP * 1.25)
			_part(crown, tip, Vector3.UP * 0.58)
			crown.scale.y = 0.9 + 0.1 * ((x + 2 * z) % 4)
			_crowns.append(crown)
	_process(0.0)


func _mesh(radius: float, height: float, color: Color) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 7
	mesh.height = height
	mesh.bottom_radius = radius
	mesh.top_radius = radius if radius < 0.2 else 0.0
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	return mesh


func _part(parent: Node3D, mesh: Mesh, point: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = point
	parent.add_child(part)
	return part


func _process(_delta: float) -> void:
	var world := session.world
	var source: Session.State.ResourceNodeState = world.resource_nodes.get(world.forest_id)
	var count := source.remaining if source else 0
	if _remaining == count:
		return
	_remaining = count
	for i in _crowns.size():
		_crowns[i].visible = i * session.starting_trees < count * _crowns.size()
