extends Node2D

const Session := preload("res://scripts/core/game_session.gd")
const GOLD := Color("f6ce80")
const GREEN := Color("71e4ad")
const BLUE := Color("85caff")
@onready var session: Session = $"../../GameSession"
@onready var camera: Camera3D = $"../../CameraRig/Camera3D"


func _unhandled_input(event: InputEvent) -> void:
	if session.world.forest_id:
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_T:
			for site in session.world.buildings.values():
				if site.def_id == &"sawmill":
					session.runner.submit_assignment(3, &"carrier", session.world.warehouse_id if event.shift_pressed else site.id)
		KEY_U:
			session.runner.submit_assignment(3, &"")
		_:
			return
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	queue_redraw()


func _point(cell: Vector2i) -> Vector2:
	var p := session.navigation.cell_to_world(cell)
	return camera.unproject_position(Vector3(p.x, 0.06, p.y))


func _label(at: Vector2, text: String, color: Color) -> void:
	draw_string_outline(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, Color("16232e"))
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)


func _status(site: Session.State.BuildingState) -> String:
	var w := session.world
	if site.cycle_id:
		var cycle := w.jobs[site.cycle_id]
		if cycle.phase == &"working":
			return tr("Praca %d%%") % floori(100.0 * cycle.progress / cycle.duration_ticks)
		return tr("Dojście do stanowiska")
	var unit: Session.State.CharacterState
	for id: int in w.assigned_workers.get(site.id, {}):
		if w.character(id).profession_id in [&"woodcutter", &"craftsman"]:
			unit = w.character(id)
			break
	if unit == null:
		return tr("Brak pracownika")
	var job: Session.State.JobState = w.jobs.get(unit.active_job_id)
	if job != null and job.kind == &"delivery":
		return tr("Samodzielna dostawa")
	match unit.idle_reason:
		&"output_full": return tr("Odbierz produkt")
		&"depleted": return tr("Brak drzew")
		&"no_input", &"no_demand": return tr("Czeka na drewno")
		&"direct_order": return tr("Rozkaz gracza")
	return tr("Oczekiwanie")


func _guide(site: Session.State.BuildingState) -> void:
	var w := session.world
	var base := Vector2(18, get_viewport_rect().size.y - 150)
	draw_rect(Rect2(base, Vector2(294, 134)), Color("14212cf5"))
	var done := site.stage == &"operational"
	_label(base + Vector2(14, 24), tr("Chata ukończona") if done else tr("Zbuduj chatę z własnych desek"), GREEN if done else GOLD)
	var roles := {&"logging_camp": tr("Drwal → obóz drwali"), &"sawmill": tr("Rzemieślnik → tartak"),
		&"depot": tr("Tragarz → magazyn"), &"hut": tr("Budowniczy → plan chaty")}
	var line := 0
	for kind in roles:
		var assigned: bool = w.assigned_workers.has(w.warehouse_id)
		if kind != &"depot":
			for place in w.buildings.values():
				if place.def_id == kind:
					var workers: Dictionary = w.assigned_workers.get(place.id, {})
					if kind == &"hut":
						assigned = done or workers.values().has(&"builder")
					else:
						assigned = workers.values().has(&"woodcutter") or workers.values().has(&"craftsman")
					break
		var pos := base + Vector2(20, 50 + line * 23)
		draw_circle(pos + Vector2(0, -5), 4, GREEN if assigned else Color("697986"))
		_label(pos + Vector2(14, 0), roles[kind], GREEN if assigned else Color.WHITE)
		line += 1


func _draw() -> void:
	var w := session.world
	var depot := w.inventory(w.warehouse_id)
	if depot == null:
		return
	_label(Vector2(20, 32), tr("Kliknij mieszkańca, wybierz profesję i wskaż miejsce pracy."), GOLD)
	var at := _point(w.warehouse_access)
	draw_circle(at, 8, GOLD)
	_label(at + Vector2(-165, 32), tr("Magazyn · drewno %d · deski %d") % [depot.stacks.get(&"wood", 0), depot.stacks.get(&"plank", 0)], GOLD)
	for site in w.buildings.values():
		var mill: bool = site.def_id == &"sawmill"
		var tint := BLUE if mill else GREEN
		if site.def_id == &"hut" and site.stage != &"operational":
			tint = GOLD
		for cell in site.cells:
			var p := _point(cell)
			var dx := (_point(cell + Vector2i.RIGHT) - p) * 0.47
			var dy := (_point(cell + Vector2i.DOWN) - p) * 0.47
			draw_colored_polygon(PackedVector2Array([p-dx-dy, p+dx-dy, p+dx+dy, p-dx+dy]), Color(tint, 0.65))
		if site.def_id == &"hut":
			_guide(site)
			var definition: Session.Buildings.Definition = Session.Buildings.DEFINITIONS[site.def_id]
			var count: int = w.inventory(site.input_inventory_id).stacks.get(&"plank", 0)
			var caption := tr("Chata · deski %d/%d") % [count, definition.construction_cost[&"plank"]]
			if site.stage == &"constructing":
				caption = tr("Budowa chaty · %d%%") % floori(100.0 * site.work_done / definition.work_ticks)
			elif site.stage == &"operational":
				caption = tr("Chata · gotowe")
			_label(_point(site.cell) + Vector2(8, -16), caption, tint)
			continue
		var output := w.inventory(site.output_inventory_id)
		var pos := _point(site.cell) + Vector2(-82, -40)
		if mill and w.forest_id:
			pos = _point(site.cell) + Vector2(-243, 6)
		var title := tr("Tartak") if mill else tr("Obóz drwali")
		_label(pos, title + " · " + _status(site), tint)
		var counts := tr("Drewno %d · deski %d/4") % [w.inventory(site.input_inventory_id).stacks.get(&"wood", 0), output.stacks.get(&"plank", 0)] if mill else tr("Drzewa %d · drewno %d/2") % [w.resource_nodes[site.resource_id].remaining, output.stacks.get(&"wood", 0)]
		_label(pos + Vector2(0, 22), counts, Color.WHITE)
