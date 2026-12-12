extends RefCounted


# An empty string indicates success. Each check receives a fresh main scene.
static func camera(scene: Node) -> String:
	var active := scene.get_viewport().get_camera_3d()
	if active == null or active.projection != Camera3D.PROJECTION_ORTHOGONAL:
		return "Expected an active orthographic camera."
	return ""


static func ground(scene: Node) -> String:
	var mesh := scene.get_node_or_null("WorldView/Terrain/Ground") as MeshInstance3D
	if mesh == null or mesh.mesh == null or not mesh.is_visible_in_tree():
		return "Missing or hidden ground mesh."
	var active := scene.get_viewport().get_camera_3d()
	if active == null or not active.is_position_in_frustum(mesh.global_position):
		return "The ground center is outside the camera view."
	return ""


static func sun(scene: Node) -> String:
	var light := scene.get_node_or_null("WorldView/DirectionalLight3D") as DirectionalLight3D
	if light == null or not light.is_visible_in_tree() or light.light_energy <= 0.0:
		return "Missing or inactive directional light."
	return ""
