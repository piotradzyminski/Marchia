extends Node2D

const Session := preload("res://scripts/core/game_session.gd")
const KINDS := [&"line", &"column", &"shield_wall", &"brace"]

@onready var session: Session = $"../../GameSession"
@onready var camera: Camera3D = $"../../CameraRig/Camera3D"
var squad_id: int
var kind := &"line"
var front := Vector2.UP
var anchor := Vector2(4, 3)
var tracking := false


func _ready() -> void:
	squad_id = session.formations.create_squad(1, PackedInt64Array(session.world.character_ids()))


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		tracking = true
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_TAB:
				kind = KINDS[(KINDS.find(kind) + 1) % KINDS.size()]
			KEY_R:
				front = front.rotated(PI / 4.0)
			_:
				return
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var mouse := get_viewport().get_mouse_position()
	var point: Variant = Plane(Vector3.UP).intersects_ray(
		camera.project_ray_origin(mouse), camera.project_ray_normal(mouse))
	if tracking and point != null and get_viewport_rect().has_point(mouse):
		anchor = Vector2(point.x, point.z)
	queue_redraw()


func _draw() -> void:
	var layout := session.formations.preview(squad_id, kind, anchor, front)
	if layout == null:
		return
	preload("res://scripts/presentation/slot_preview.gd").paint(self, camera, layout, anchor)
	var title := tr("Linia")
	var requirement := tr("Bez wymagań sprzętowych")
	match kind:
		&"column":
			title = tr("Kolumna")
		&"shield_wall":
			title = tr("Mur tarcz")
			requirement = tr("Brakujące tarcze: %d") % layout.missing
		&"brace":
			title = tr("Postawa stacjonarna")
			requirement = tr("Brakujące długie włócznie: %d") % layout.missing
	if layout.fallback == &"line":
		requirement += tr("   •   Proponowany szyk: linia")
	var label := tr("%s   •   Tab – zmień szyk   •   R – obrót   •   Blokady %d   •   %s")
	var text := label % [title, layout.blocked.size(), requirement]
	var font := ThemeDB.fallback_font
	var pos := Vector2(18, 30)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color.BLACK)
	draw_string(font, pos, text)
