extends Node2D

const Session := preload("res://scripts/core/game_session.gd")
const Buildings := preload("res://scripts/buildings/building_system.gd")
const GREEN := Color("71e4ad")
const RED := Color("ff846a")
const GOLD := Color("f6ce80")
const BLUE := Color("85caff")
const INK := Color("16232e")

@onready var session: Session = $"../../GameSession"
@onready var camera: Camera3D = $"../../CameraRig/Camera3D"
var kind := &"hut"
var turns := 0
var active := true
var cell := Vector2i(16, 16)
var plan: Buildings.Preview
var _tracking := false
var _dirty := true
var _pending: Dictionary[int, Buildings.Preview] = {}
var _notice := ""
var _last_tick := -1
var _check_sequence := 0
var _check_destination := 0
var _check_job := 0
var _check_message := ""
var _carrier := 0
var _catalog: VBoxContainer
var _build: Button
var _single_plan := false
var _sandbox := false
var _debug_labels := false
var _rotate_button: Button


func _ready() -> void:
	var path := session.get_parent().scene_file_path
	_sandbox = path == "res://scenes/main/sandbox.tscn"
	if not _sandbox and path not in ["res://scenes/debug/building_plans.tscn", "res://scenes/debug/food_chain.tscn"] and not (
			path == "res://scenes/main/main.tscn" and OS.has_feature("editor")):
		hide()
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	if _sandbox:
		$Legend.position += Vector2(58, 52)
	_create_menu()
	session.world_reset.connect(_reset)
	_reset()


func _create_menu() -> void:
	_catalog = VBoxContainer.new()
	_build = Button.new()
	var dock := VBoxContainer.new()
	dock.name = "Construction"
	add_child(dock)
	dock.custom_minimum_size.x = 178
	_position_menu(dock)
	dock.resized.connect(_position_menu.bind(dock))
	get_viewport().size_changed.connect(_position_menu.bind(dock))
	dock.add_child(_catalog)
	for id: StringName in Buildings.DEFINITIONS:
		var definition: Buildings.Definition = Buildings.DEFINITIONS[id]
		var button := Button.new()
		button.name = id
		button.focus_mode = Control.FOCUS_NONE
		button.text = tr(definition.name_key)
		button.tooltip_text = tr("Koszt budowy: Deski × %d") % definition.construction_cost[&"plank"]
		button.pressed.connect(_place.bind(id))
		button.gui_input.connect($"../Selection".on_panel_input)
		_catalog.add_child(button)
	_rotate_button = Button.new()
	_rotate_button.text = tr("Obróć plan")
	_rotate_button.focus_mode = Control.FOCUS_NONE
	_rotate_button.gui_input.connect($"../Selection".on_panel_input)
	_rotate_button.pressed.connect(_rotate_plan)
	_rotate_button.hide()
	dock.add_child(_rotate_button)
	_build.name = "Build"
	_build.focus_mode = Control.FOCUS_NONE
	_build.pressed.connect(_toggle_menu)
	_build.gui_input.connect($"../Selection".on_panel_input)
	dock.add_child(_build)
	# In the sandbox the city sidebar owns the catalog. Keep only placement controls.
	if _sandbox:
		dock.hide()


func _position_menu(dock: VBoxContainer) -> void:
	dock.position = Vector2(18, get_viewport_rect().size.y - dock.size.y - 20)


func _rotate_plan() -> void:
	turns = (turns + 1) % 4
	_dirty = true


func _toggle_menu() -> void:
	if active:
		_stop_placement()
	else:
		_catalog.visible = not _catalog.visible
		_build.get_parent().reset_size()


func _stop_placement() -> void:
	active = false
	_single_plan = false
	_catalog.hide()
	$Legend.hide()
	plan = null
	queue_redraw()


func begin_placement(id: StringName) -> bool:
	if not Buildings.DEFINITIONS.has(id) or not session.enable_building_test():
		return false
	_place(id)
	return active and kind == id


func cancel_placement() -> void:
	if active:
		_stop_placement()


func _place(id: StringName) -> void:
	if not session.enable_building_test():
		return
	kind = id
	active = true
	_single_plan = true
	_tracking = true
	_dirty = true
	_catalog.hide()
	_build.get_parent().reset_size()
	$Legend.show()


func _reset() -> void:
	_catalog.hide()
	_single_plan = session.get_parent().scene_file_path == "res://scenes/debug/building_plans.tscn"
	active = _single_plan and session.world.warehouse_id != 0
	$Legend.visible = active
	plan = null
	queue_redraw()
	session.runner.command_processed.connect(_processed)
	_pending.clear()
	_check_sequence = 0
	_check_job = 0
	_carrier = 0
	_check_message = ""
	_notice = ""
	_dirty = true


func _processed(sequence: int, result: StringName) -> void:
	if sequence == _check_sequence:
		_check_sequence = 0
		var job := session.runner.jobs.at_station(&"site_check", _check_destination)
		if result == &"accepted" and job != null:
			_check_job = job.id
			_check_message = ""
		else:
			_check_message = tr("Nie można przydzielić pracy")
	if _pending.erase(sequence):
		_notice = tr("Plan przyjęty") if result == &"accepted" else _reason(result)
		_dirty = true


func _latest_plan() -> int:
	var latest := 0
	for site in session.world.buildings.values():
		if session.buildings.can_cancel(site.id):
			latest = site.id
	return latest


func _request_check() -> void:
	var world := session.world
	if _check_sequence != 0:
		return
	var ids: Array[int] = $"../Selection".selected_ids()
	if ids.is_empty():
		ids = world.character_ids()
	_check_destination = _latest_plan()
	if ids.is_empty() or not _check_destination:
		_check_message = tr("Najpierw postaw plan i wybierz postać")
		return
	_check_sequence = world.next_sequence
	var result := session.runner.submit_assignment(ids[0], &"builder", _check_destination, true)
	if result != &"accepted":
		_check_sequence = 0
		_check_message = tr("Nie można przydzielić pracy")
	else:
		_check_message = tr("Przydział w kolejce")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_T, KEY_K, KEY_DELETE:
				if not OS.has_feature("editor") or session.world.warehouse_id == 0:
					return
				_check_job = 0
				_check_message = ""
				var target := _latest_plan()
				if event.keycode == KEY_DELETE:
					if target:
						session.runner.submit_cancel_building(target)
				else:
					var builder: bool = event.keycode == KEY_K
					if not builder and (event.shift_pressed or not target):
						target = session.world.warehouse_id
					var selected: Array[int] = $"../Selection".selected_ids()
					if selected.is_empty():
						for id in session.world.character_ids():
							if session.world.character(id).alive:
								selected.append(id)
							if selected.size() >= (2 if builder else 1):
								break
					if target and not selected.is_empty():
						_carrier = selected[0]
						for id in selected:
							session.runner.submit_assignment(id, &"builder" if builder else &"carrier", target)
			KEY_J:
				if not OS.has_feature("editor") or session.world.warehouse_id == 0:
					return
				_request_check()
			KEY_F6, KEY_B:
				_catalog.hide()
				_single_plan = false
				if not active and not session.enable_building_test():
					return
				active = event.keycode == KEY_F6 or not active
			KEY_ESCAPE:
				if not active:
					return
				_stop_placement()
			KEY_TAB:
				if not active:
					return
				kind = &"warehouse" if kind == &"hut" else &"hut"
			KEY_R:
				if not active:
					return
				turns = (turns + 1) % 4
			_:
				return
		_notice = ""
		$Legend.visible = active
		_dirty = true
	elif active and event is InputEventMouseMotion:
		_tracking = true
		return
	elif active and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_pick(event.position)
			var sequence := session.world.next_sequence
			var candidate := _preview_with_pending()
			var result: StringName = candidate.result
			if result == &"accepted":
				result = session.runner.submit_plan(kind, cell, turns)
			if result == &"accepted":
				_pending[sequence] = candidate
				_notice = tr("Plan w kolejce")
				_dirty = true
				if _single_plan and not event.shift_pressed:
					_stop_placement()
			else:
				_notice = _reason(result)
	else:
		return
	get_viewport().set_input_as_handled()


# Preview accepted but not-yet-executed plans as well as committed buildings.
# This is a read-only UI precheck; the runner still revalidates FIFO on commit.
func _preview_with_pending() -> Buildings.Preview:
	var candidate := session.buildings.preview(kind, cell, turns)
	if candidate.result != &"accepted":
		return candidate
	var blocked: Array[Vector2i] = []
	var goals: Array[Vector2i] = []
	var occupied: Dictionary[Vector2i, bool] = {}
	var queued_doors: Dictionary[Vector2i, bool] = {}
	var has_pending := false
	for command in session.world.pending_commands:
		if command.type != &"plan":
			continue
		var queued: Buildings.Preview = _pending.get(command.sequence)
		if queued == null:
			queued = session.buildings.preview(command.building_def_id, command.cell, command.turns)
		if queued.result != &"accepted":
			continue
		has_pending = true
		for tile in queued.cells:
			occupied[tile] = true
		for door in queued.entrances:
			queued_doors[door] = true
		if queued.entrances.is_empty():
			goals.append_array(queued.cells)
		else:
			blocked.append_array(queued.cells)
			goals.append_array(queued.entrances)
	if not has_pending:
		return candidate
	for tile in candidate.cells:
		if occupied.has(tile):
			candidate.result = &"occupied"
			return candidate
		if queued_doors.has(tile):
			candidate.result = &"invalid_entrance"
			return candidate
	for door in candidate.entrances:
		if blocked.has(door):
			candidate.result = &"invalid_entrance"
			return candidate
	if candidate.entrances.is_empty():
		goals.append_array(candidate.cells)
	else:
		blocked.append_array(candidate.cells)
		goals.append_array(candidate.entrances)
	for building in session.world.buildings.values():
		goals.append_array(building.entrances)
		if building.def_id == &"field":
			goals.append_array(building.cells)
	for salvage in session.world.salvage_sites.values():
		goals.append(salvage.access_cell())
	if not session.navigation.connected_after_block(session.world.warehouse_access, goals, blocked):
		candidate.result = &"disconnected"
	return candidate


func _pick(screen: Vector2) -> void:
	var hit: Variant = Plane(Vector3.UP).intersects_ray(camera.project_ray_origin(screen), camera.project_ray_normal(screen))
	if hit == null:
		return
	var next := session.navigation.world_to_cell(Vector2(hit.x, hit.z))
	if cell != next:
		cell = next
		_dirty = true
		_notice = ""


func _process(_delta: float) -> void:
	var dock := _build.get_parent() as Control
	dock.visible = not _sandbox or active
	if _rotate_button.visible != (_sandbox and active):
		_rotate_button.visible = _sandbox and active
		_build.get_parent().reset_size()
	_build.text = tr("Zakończ planowanie") if active else (tr("Zamknij") if _catalog.visible else tr("Budowa"))
	if active:
		if _tracking:
			_pick(get_viewport().get_mouse_position())
		if _dirty or session.world.tick - _last_tick >= 6:
			plan = _preview_with_pending()
			_last_tick = session.world.tick
			_dirty = false
	queue_redraw()


func _reason(code: StringName) -> String:
	match code:
		&"accepted": return tr("Można zaplanować")
		&"outside_map": return tr("Poza granicą mapy")
		&"occupied": return tr("Teren zajęty")
		&"character_present": return tr("Na terenie stoi postać")
		&"invalid_entrance": return tr("Wejście zablokowane")
		&"disconnected": return tr("Brak drogi do magazynu")
		&"slope": return tr("Nierówny teren")
		_: return tr("Nie można zatwierdzić planu")


func _screen(point: Vector2) -> Vector2:
	return camera.unproject_position(Vector3(point.x, 0.06, point.y))


func _tile(tile: Vector2i, color: Color) -> void:
	var center := session.navigation.cell_to_world(tile)
	var polygon := PackedVector2Array()
	for offset: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		polygon.append(_screen(center + offset * 0.48))
	draw_colored_polygon(polygon, Color(color, 0.52))
	polygon.append(polygon[0])
	draw_polyline(polygon, color, 1.5)


func _label(point: Vector2, text: String, color: Color) -> void:
	draw_string_outline(ThemeDB.fallback_font, point, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, INK)
	draw_string(ThemeDB.fallback_font, point, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)


func _transport_status() -> String:
	var world := session.world
	var unit := world.character(_carrier)
	if unit == null:
		return tr("T   Ostatni plan · Shift+T   Magazyn")
	if not unit.alive:
		return tr("Tragarz zginął · ładunek w punkcie odzysku")
	var id := unit.recovery_job_id if unit.recovery_job_id else unit.active_job_id
	var job: Session.State.JobState = world.jobs.get(id)
	if job != null and job.kind == &"delivery":
		var stages := {&"to_source": tr("Do magazynu"), &"to_destination": tr("Na plac"),
			&"returning": tr("Zwrot"), &"recovery": tr("Ładunek czeka na zwrot")}
		if job.destination_id == world.warehouse_id:
			stages[&"to_source"] = tr("Po odbiór")
			stages[&"to_destination"] = tr("Do magazynu")
		var label: String = stages.get(job.phase, tr("Oczekiwanie"))
		if job.failure_reason == &"return_full":
			label = tr("Brak miejsca na zwrot")
		return tr("STR %d · %s · %s: %d") % [unit.strength, label, tr("Drewno") if job.item_id == &"wood" else tr("Deski"), job.amount if job.loaded else 0]
	if unit.profession_id == &"builder" and unit.idle_reason == &"no_input":
		return tr("Budowa · brak desek w magazynie")
	if unit.profession_id == &"builder" and unit.idle_reason == &"insufficient_carry_capacity":
		return tr("Budowa · brak wolnego udźwigu")
	if unit.profession_id != &"carrier":
		return tr("T   Ostatni plan · Shift+T   Magazyn")
	if unit.idle_reason == &"insufficient_carry_capacity":
		return tr("Brak wolnego udźwigu")
	if unit.idle_reason == &"carrier_full":
		return tr("Plecak pełny")
	if unit.assignment == world.warehouse_id:
		return tr("Magazyn · STR %d · oczekiwanie na odbiór") % unit.strength
	return tr("Plac %d · STR %d · oczekiwanie") % [unit.assignment, unit.strength]


# Only the normal sandbox hides diagnostics. Dedicated debug scenarios keep
# their original overlays; placement previews and footprint drawing never change.
func set_debug_labels(enabled: bool) -> void:
	_debug_labels = enabled
	queue_redraw()


func debug_labels_visible() -> bool:
	return not _sandbox or _debug_labels


func building_caption(building: Session.State.BuildingState) -> String:
	var definition: Buildings.Definition = Buildings.DEFINITIONS[building.def_id]
	var title := tr(definition.name_key)
	var done: bool = building.stage == &"operational"
	if definition.upgrade_enabled:
		title += " II" if building.level == 2 else " I"
	if not debug_labels_visible():
		if done:
			return title
		return title + " · " + (tr("Ulepszanie") if building.saved_input else tr("Budowa"))
	var buffer := session.world.inventory(building.input_inventory_id)
	if buffer == null:
		return title
	var caption := tr("Deski %d/%d · w drodze %d") % [buffer.stacks.get(&"plank", 0),
		definition.construction_cost[&"plank"], buffer.reserved_in.get(&"plank", 0)]
	if done:
		caption = tr("%s · gotowe") % title
		if building.output_inventory_id:
			var output := session.world.inventory(building.output_inventory_id)
			var recipe := session.production.recipe_for(building.id)
			if recipe != null and output != null:
				var item: StringName = recipe.outputs.keys()[0]
				var names := preload("res://scripts/presentation/work_panel.gd").ITEMS
				caption = "%s · %s %d" % [title, tr(names[item]), output.stacks.get(item, 0)]
	elif building.stage == &"constructing":
		caption = tr("Budowa %d%%") % floori(100.0 * building.work_done / definition.work_ticks)
	if building.saved_input:
		caption = tr("Ulepszanie do II · %d%%") % floori(100.0 * building.work_done / definition.work_ticks)
	if _sandbox:
		caption += " · #%d" % building.id
	return caption


func _draw() -> void:
	var world := session.world
	if world.warehouse_id == 0:
		_label(Vector2(22, 32), tr("Wybierz mieszkańca lub otwórz menu Budowa"), GOLD)
		return
	var text := _check_message
	var job: Session.State.JobState = world.jobs.get(_check_job)
	if text.is_empty() and job != null:
		var phases := {&"pending": tr("Oczekiwanie"), &"moving": tr("Dojście"),
			&"working": tr("Praca"), &"complete": tr("Gotowe"), &"blocked": tr("Brak drogi"),
			&"cancelled": tr("Anulowano")}
		text = tr("Kontrola placu · %s · %d%%") % [phases[job.phase], roundi(100.0 * job.progress / job.duration_ticks)]
	if debug_labels_visible() and not text.is_empty():
		_label(Vector2(590, 34), text, GOLD)
	if debug_labels_visible() and _carrier:
		_label(Vector2(590, 64), _transport_status(), BLUE)
	_tile(world.warehouse_access, GOLD)
	var depot := _screen(session.navigation.cell_to_world(world.warehouse_access))
	var store := world.inventory(world.warehouse_id)
	if store != null:
		var summary := tr("Magazyn · drewno %d · deski %d") % [store.stacks.get(&"wood", 0), store.stacks.get(&"plank", 0)]
		if session.get_parent().scene_file_path == "res://scenes/debug/food_chain.tscn":
			summary = tr("Magazyn · chleb %d · woda %d") % [store.stacks.get(&"bread", 0), store.stacks.get(&"water", 0)]
		if not debug_labels_visible():
			summary = tr("Magazyn")
		_label(depot + Vector2(-100, -16), summary, GOLD)
	for salvage in world.salvage_sites.values():
		var door: Vector2i = salvage.access_cell()
		_tile(door, GOLD)
		var count: int = world.inventory(salvage.output_inventory_id).stacks.get(&"plank", 0)
		var caption: String = tr("Odzysk %d · Shift+T") % count if debug_labels_visible() else tr("Odzysk")
		_label(_screen(session.navigation.cell_to_world(door)), caption, GOLD)
	for building in world.buildings.values():
		var done: bool = building.stage == &"operational"
		for tile in building.cells:
			_tile(tile, GREEN if done else BLUE)
		for door in building.entrances:
			_tile(door, GOLD)
		var buffer := world.inventory(building.input_inventory_id)
		if buffer != null:
			var point := _screen(session.navigation.cell_to_world(building.cell))
			var caption := building_caption(building)
			var offset := Vector2(-35, -16)
			if done and building.def_id == &"well":
				offset = Vector2(-175, 6)
			_label(point + offset, caption, GREEN if done else BLUE)
	for queued in _pending.values():
		for tile in queued.cells:
			_tile(tile, Color("d0abff"))
	if not active or plan == null:
		if not _sandbox:
			_label(Vector2(22, 32), tr("Mieszkaniec → profesja → miejsce pracy"), GOLD)
		return
	var color := GREEN if plan.result == &"accepted" else RED
	for tile in plan.cells:
		_tile(tile, color)
	for door in plan.entrances:
		_tile(door, GOLD)
	var definition: Buildings.Definition = Buildings.DEFINITIONS[kind]
	var cost := definition.construction_cost[&"plank"]
	if _sandbox:
		draw_set_transform(Vector2(58, 52))
	draw_rect(Rect2(Vector2(12, 12), $Legend.size), Color("16232ef5"))
	_label(Vector2(26, 38), tr("%s   ·   Deski: %d   ·   Plany: %d") % [tr(definition.name_key), cost, world.buildings.size()], GOLD)
	var controls := tr("LPM: plan · Shift+LPM: kolejne · R: obrót · Esc: koniec") if _sandbox else tr("Tab  Zmień     R  Obróć     LPM  Zatwierdź     Esc  Wyjdź")
	_label(Vector2(26, 65), controls, Color.WHITE)
	_label(Vector2(26, 91), _notice if _notice != "" else _reason(plan.result), BLUE if _notice != "" else color)
	_label(Vector2(312, 91), tr("Żółte pole oznacza wejście"), GOLD)
