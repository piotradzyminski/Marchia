extends PanelContainer

const Selection := preload("res://scripts/presentation/selection.gd")
const State := preload("res://scripts/core/world_state.gd")
const Buildings := preload("res://scripts/buildings/building_system.gd")
const ROLES := {&"builder": "Budowniczy", &"carrier": "Tragarz", &"woodcutter": "Drwal", &"craftsman": "Rzemieślnik",
	&"farmer": "Rolnik", &"miller": "Młynarz", &"baker": "Piekarz", &"miner": "Górnik", &"blacksmith": "Kowal"}
const HINTS := {&"builder": "Kliknij plan budowy.", &"carrier": "Kliknij studnię, magazyn, warsztat lub plan.",
	&"farmer": "Kliknij pole.", &"miller": "Kliknij młyn.", &"baker": "Kliknij piekarnię.",
	&"woodcutter": "Kliknij obóz drwali lub tartak.", &"craftsman": "Kliknij tartak, węglarnię lub hutę.",
	&"miner": "Kliknij kopalnię.", &"blacksmith": "Kliknij kuźnię."}

const GOLD := Color("ffda91")
const UNIT_TABS := ["Potrzeby", "Profesja", "Umiejętności", "Informacje"]
const SITE_TABS := ["Mieszkańcy", "Pracownicy", "Produkcja"]
const ITEMS := {&"wood": "Drewno", &"plank": "Deski", &"shield": "Tarcza", &"spear": "Włócznia", &"long_spear": "Długa włócznia",
	&"grain": "Zboże", &"flour": "Mąka", &"bread": "Chleb", &"water": "Woda",
	&"ore": "Ruda", &"iron": "Żelazo", &"charcoal": "Węgiel drzewny"}
const SLOTS := {&"head": "Głowa", &"torso": "Tułów", &"off_hand": "Lewa ręka", &"main_hand": "Prawa ręka", &"legs": "Nogi"}

@onready var selection: Selection = $"../Selection"
@onready var session := selection.session
var _title := Label.new()
var _current := Label.new()
var _hint := Label.new()
var _buttons: Dictionary[StringName, Button] = {}
var _worker := 0
var _choice: StringName
var _sequence := 0
var _error := ""
var _site_id := 0
var _ids: Array[int] = []
var _portraits := GridContainer.new()
var _site_card := Label.new()
var _upgrade: Button
var _unit_tabs := HBoxContainer.new()
var _site_tabs := HBoxContainer.new()
var _pack_tabs := HBoxContainer.new()
var _store_title := Label.new()
var _inventory := RichTextLabel.new()
var _details := RichTextLabel.new()
var _jobs := VBoxContainer.new()
var _staff := VBoxContainer.new()
var _unit_tab := 1
var _site_tab := 1
var _controls := HBoxContainer.new()
var _priorities := HBoxContainer.new()
var _pause_cycle: Button
var _shown_priority := 0
var _shown_pause := false
var _target_box := VBoxContainer.new()
var _target_label := Label.new()
var _target_buttons := HBoxContainer.new()
var _shown_target := 0
var _pack_tab := 0
var _members: Dictionary = {}
var _hiring: StringName
var _staff_site := 0
var _staff_stage: StringName
var _staff_info: Label
var _active_style := StyleBoxFlat.new()


func _ready() -> void:
	custom_minimum_size = Vector2(816, 172)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("14212c")
	style.border_color = Color("92764d")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	add_theme_stylebox_override("panel", style)
	_active_style.bg_color = Color("314852")
	_active_style.border_color = Color("e4b76a")
	_active_style.set_border_width_all(1)
	_active_style.set_corner_radius_all(4)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	var selected := _column(row, 156)
	_header(selected, _title)
	_portraits.columns = 3
	_scroll(selected, _portraits)
	_site_card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_site_card.add_theme_font_size_override("font_size", 15)
	selected.add_child(_site_card)
	_upgrade = _button("Upgrade", tr("Ulepsz do II"))
	_upgrade.pressed.connect(_upgrade_site)
	selected.add_child(_upgrade)
	_upgrade.hide()
	selected.add_child(_target_box)
	_target_box.hide()
	_target_box.add_child(_target_label)
	_target_label.add_theme_font_size_override("font_size", 13)
	_target_box.add_child(_target_buttons)
	for change: int in [-10, -1, 1, 10, 0]:
		var button := _button("Target%d" % _target_buttons.get_child_count(), "%+d" % change if change else "∞")
		button.tooltip_text = tr("Bez limitu") if not change else tr("Zmień docelowy zapas o %+d") % change
		button.pressed.connect(_adjust_target.bind(change))
		_target_buttons.add_child(button)
	var stock := _column(row, 216)
	_tabs(stock, _pack_tabs, ["Sloty", "Plecak"])
	_store_title.text = tr("Magazyn")
	_header(stock, _store_title)
	_text(stock, _inventory)
	var detail := _column(row, 376)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs(detail, _unit_tabs, UNIT_TABS)
	_tabs(detail, _site_tabs, SITE_TABS)
	_text(detail, _details)
	detail.add_child(_controls)
	_controls.hide()
	_pause_cycle = _button("PauseCycle", tr("Wstrzymaj"))
	_pause_cycle.pressed.connect(_toggle_cycle)
	_controls.add_child(_pause_cycle)
	var caption := Label.new()
	caption.text = tr("Priorytet")
	caption.add_theme_font_size_override("font_size", 13)
	_controls.add_child(caption)
	_controls.add_child(_priorities)
	_priorities.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for label in ["Niski", "Normalny", "Wysoki", "Pilny"]:
		var index := _priorities.get_child_count()
		var button := _button("Priority%d" % index, tr(label))
		button.toggle_mode = true
		button.pressed.connect(_set_priority.bind(index - 1))
		_priorities.add_child(button)
	_scroll(detail, _staff)
	detail.add_child(_jobs)
	_jobs.add_theme_constant_override("separation", 3)
	_current.add_theme_font_size_override("font_size", 14)
	var workplace_row := HBoxContainer.new()
	_jobs.add_child(workplace_row)
	workplace_row.add_child(_current)
	var grid := GridContainer.new()
	grid.columns = 4
	var picker := _button("ProfessionPicker", tr("Wybierz profesję ▾"))
	_jobs.add_child(picker)
	picker.pressed.connect(func() -> void: grid.visible = not grid.visible)
	_jobs.add_child(grid)
	grid.hide()
	for role: StringName in ROLES:
		var b := _button(role, tr(ROLES[role]))
		b.toggle_mode = true
		b.pressed.connect(_choose.bind(role))
		grid.add_child(b)
		_buttons[role] = b
	var bottom := HBoxContainer.new()
	_jobs.add_child(bottom)
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.add_theme_font_size_override("font_size", 13)
	bottom.add_child(_hint)
	var clear := _button(&"Unassign", "×")
	clear.size_flags_horizontal = Control.SIZE_SHRINK_END
	clear.pressed.connect(_unassign)
	clear.tooltip_text = tr("Usuń miejsce pracy")
	workplace_row.add_child(clear)
	gui_input.connect(selection.on_panel_input)
	session.world_reset.connect(_reset)
	_reset()


func _column(row: HBoxContainer, width: int) -> VBoxContainer:
	if row.get_child_count():
		row.add_child(VSeparator.new())
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = width
	row.add_child(box)
	return box


func _header(box: VBoxContainer, title: Label) -> void:
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_font_size_override("font_size", 15)
	title.custom_minimum_size.y = 26
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(title)


func _text(box: VBoxContainer, content: RichTextLabel) -> void:
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.bbcode_enabled = true
	content.add_theme_font_size_override("normal_font_size", 14)
	content.gui_input.connect(selection.on_panel_input)
	box.add_child(content)


func _scroll(box: VBoxContainer, list: Control) -> void:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.gui_input.connect(selection.on_panel_input)
	box.add_child(scroll)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)


func _button(id: StringName, caption: String) -> Button:
	var b := Button.new()
	b.name = id
	b.text = caption
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_force_pass_scroll_events = false
	b.gui_input.connect(selection.on_panel_input)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_pressed_color", GOLD)
	b.add_theme_stylebox_override("pressed", _active_style)
	b.add_theme_stylebox_override("hover_pressed", _active_style)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


func _tabs(box: VBoxContainer, strip: HBoxContainer, captions: Array) -> void:
	box.add_child(strip)
	for i in captions.size():
		var tab := _button("Tab%d" % i, tr(captions[i]))
		tab.toggle_mode = true
		tab.pressed.connect(_switch.bind(strip, i))
		strip.add_child(tab)


func _switch(strip: HBoxContainer, index: int) -> void:
	if strip == _pack_tabs:
		_pack_tab = index
	elif strip == _unit_tabs:
		_unit_tab = index
		_choice = &""
	else:
		_site_tab = index
		_hiring = &""
	_details.get_v_scroll_bar().value = 0


func _highlight(strip: HBoxContainer, index: int) -> void:
	for b: Button in strip.get_children():
		b.set_pressed_no_signal(b.get_index() == index)


func _reset() -> void:
	_ids.clear()
	_site_id = 0
	_members.clear()
	_staff_site = 0
	_track(0)
	hide()
	session.runner.command_processed.connect(_processed)


func _track(id: int) -> void:
	_worker = id
	_hiring = &""
	selection.active_id = id
	_choice = &""
	_sequence = 0
	_error = ""


func _clear(list: Control) -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()


func _portraits_for(ids: Array[int]) -> void:
	_clear(_portraits)
	for id in ids:
		var b := _button("Unit%d" % id, str(id))
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(43, 52)
		var view := session.world_view.unit_view(id)
		var sprite := view.get_child(0) as Sprite3D
		if sprite:
			b.icon = sprite.texture
			b.texture_filter = Control.TEXTURE_FILTER_NEAREST
			b.expand_icon = true
		b.pressed.connect(_track.bind(id))
		_portraits.add_child(b)


func _choose(role: StringName) -> void:
	var plans := $"../Plans"
	if plans.is_visible_in_tree() and plans.active:
		plans._stop_placement()
	_buttons[role].get_parent().hide()
	_error = ""
	var ids := selection.selected_ids()
	var skipped := 0
	for id in ids:
		var job := selection.planned_job(id)
		if job.role == role:
			continue
		if ids.size() > 1 and job.place:
			skipped += 1
			continue
		var sequence := session.world.next_sequence
		if session.runner.submit_assignment(id, role, 0) == &"accepted":
			_sequence = sequence
	if skipped:
		_error = tr("Pominięto osoby z miejscem pracy: %d") % skipped


func _unassign() -> void:
	_choice = &""
	_submit(session.world.character(_worker).profession_id, 0)


func _submit(role: StringName, target: int) -> void:
	if not selection.selected_ids().has(_worker):
		return
	var sequence := session.world.next_sequence
	var result := session.runner.submit_assignment(_worker, role, target)
	if result == &"accepted":
		_sequence = sequence
		_error = ""
	else:
		_error = tr("To miejsce nie pasuje do profesji.")


func _processed(sequence: int, result: StringName) -> void:
	if sequence != _sequence:
		return
	_sequence = 0
	if result == &"accepted":
		_choice = &""
		_error = ""
	else:
		_error = tr("Miejsce pracy jest niedostępne.")


func workplace_at(screen: Vector2) -> int:
	var camera := selection.rig.camera
	var hit: Variant = Plane(Vector3.UP, 0.06).intersects_ray(camera.project_ray_origin(screen), camera.project_ray_normal(screen))
	if hit == null:
		return 0
	var cell := session.navigation.world_to_cell(Vector2(hit.x, hit.z))
	var w := session.world
	if cell == w.warehouse_access:
		return w.warehouse_id
	for site in w.buildings.values():
		if site.cells.has(cell) or site.entrances.has(cell):
			return site.id
	return 0


func assign_by_right_click(screen: Vector2) -> bool:
	var target := workplace_at(screen)
	if not target or selection.selected_ids().is_empty():
		return false
	var handled := false
	for id in selection.selected_ids():
		var job := selection.planned_job(id)
		var role: StringName = job.role
		var place: int = job.place
		if role == &"":
			continue
		handled = true
		if place:
			_error = tr("Najpierw usuń obecne miejsce pracy przyciskiem ×.")
		elif session.runner.submit_assignment(id, role, target) != &"accepted":
			_error = tr("To miejsce nie pasuje do profesji.")
		else:
			_error = ""
	return handled


func try_workplace(target: int) -> bool:
	if not _choice or not selection.selected_ids().has(_worker):
		return false
	_submit(_choice, target)
	return true


func _item(id: StringName) -> String:
	return tr(ITEMS.get(id, String(id))) if id else "—"


func _contents(store: State.InventoryState, held: State.JobState = null) -> String:
	var rows := PackedStringArray()
	if store != null:
		for item in store.stacks:
			var amount := store.stacks[item]
			if held != null and held.item_id == item:
				amount -= held.amount
			if amount > 0:
				rows.append("%s   × %d" % [_item(item), amount])
	return "\n".join(rows) if not rows.is_empty() else tr("Pusto")


func _equipment(unit: State.CharacterState) -> String:
	if _pack_tab == 0:
		var rows := PackedStringArray()
		for slot in SLOTS:
			rows.append("[color=#9ac1d5]%s[/color]   %s" % [tr(SLOTS[slot]), _item(unit.equipment.get(slot, &""))])
		return "\n".join(rows)
	var held: State.JobState = session.world.jobs.get(unit.recovery_job_id if unit.recovery_job_id else unit.active_job_id)
	if held != null and not held.loaded:
		held = null
	var cargo := "%s   × %d" % [_item(held.item_id), held.amount] if held else "—"
	return "[color=#9ac1d5]%s[/color]\n%s\n[color=#9ac1d5]%s[/color]\n%s" % [
		tr("Plecak"), _contents(session.world.inventory(unit.inventory_id), held), tr("Trzymany przedmiot"), cargo]


func _storage(id: int, label: String) -> String:
	var store := session.world.inventory(id)
	if store == null:
		return tr("Brak magazynu")
	var text := "[color=#9ac1d5]%s   %d/%d[/color]\n%s" % [label, store.used_capacity, store.capacity, _contents(store)]
	if store.reserved_in_capacity:
		text += "\n" + tr("Miejsce w rezerwacji: %d") % store.reserved_in_capacity
	for item in store.reserved_out:
		text += "\n" + tr("Rezerwacja: %s × %d") % [_item(item), store.reserved_out[item]]
	return text


func _staff_list() -> void:
	var members: Dictionary = session.world.assigned_workers.get(_site_id, {})
	var site: State.BuildingState = session.world.buildings.get(_site_id)
	var stage := site.stage if site else &"warehouse"
	if _staff_site == _site_id and _staff_stage == stage and _members == members and _staff.get_child_count():
		_staff_info.text = _staff_message(members.size())
		return
	_staff_site = _site_id
	_staff_stage = stage
	_members = members.duplicate()
	_clear(_staff)
	_staff_info = Label.new()
	_staff_info.text = _staff_message(members.size())
	_staff_info.add_theme_font_size_override("font_size", 14)
	_staff.add_child(_staff_info)
	var add := HBoxContainer.new()
	_staff.add_child(add)
	for role: StringName in ROLES:
		if session.runner.jobs.validate_assignment(role, _site_id) != &"accepted":
			continue
		var caption := tr("Tragarz (nosiwoda)") if session.runner.jobs.logistics.is_well(_site_id) else tr(ROLES[role])
		var b := _button("Hire_" + role, "+ " + caption)
		if role in [&"farmer", &"miller"]:
			var place := session.world.buildings[_site_id]
			var definition: Buildings.Definition = Buildings.DEFINITIONS[place.def_id]
			var limit := definition.farmer_slots
			if role == &"miller":
				limit = definition.upgraded_miller_slots if place.level == 2 else definition.miller_slots
			var count := members.values().count(role)
			b.text += " %d/%d" % [count, limit]
			b.disabled = count >= limit
		b.pressed.connect(_hire.bind(role))
		add.add_child(b)
	for id: int in members:
		var line := HBoxContainer.new()
		_staff.add_child(line)
		var worker := _button("Worker%d" % id, tr("Mieszkaniec %d · %s") % [id, tr(ROLES[members[id]])])
		worker.pressed.connect(selection.inspect_worker.bind(id))
		line.add_child(worker)
		var remove := _button("Remove%d" % id, tr("Odwołaj"))
		remove.size_flags_horizontal = Control.SIZE_SHRINK_END
		remove.pressed.connect(_remove_worker.bind(id))
		line.add_child(remove)


func _staff_message(count: int) -> String:
	if _hiring:
		return tr("%s · kliknij mieszkańca na mapie") % tr(ROLES[_hiring])
	if _sequence:
		return tr("Przydział w kolejce.")
	return _error if _error else tr("Pracownicy: %d") % count


func _hire(role: StringName) -> void:
	_hiring = &"" if _hiring == role else role
	_error = ""


func try_hire(id: int) -> bool:
	if not _hiring or not _site_id or _site_id != selection.building_id:
		return false
	var sequence := session.world.next_sequence
	if session.runner.submit_assignment(id, _hiring, _site_id) == &"accepted":
		_sequence = sequence
	else:
		_error = tr("Przydział jest niedostępny.")
	_hiring = &""
	return true


func _remove_worker(id: int) -> void:
	var unit := session.world.character(id)
	if unit != null and unit.assignment == _site_id:
		session.runner.submit_assignment(id, session.world.character(id).profession_id)


func _adjust_target(change: int) -> void:
	var target := maxi(0, _shown_target + change) if change else 0
	if session.runner.submit_stock_target(_site_id, target) == &"accepted":
		_shown_target = target


func _toggle_cycle() -> void:
	session.runner.submit_production(_site_id, not _shown_pause, _shown_priority)
	_show_settings(session.world.buildings.get(_site_id))


func _set_priority(priority: int) -> void:
	session.runner.submit_production(_site_id, _shown_pause, priority)
	_show_settings(session.world.buildings.get(_site_id))


func _show_settings(site: State.BuildingState) -> void:
	if site == null:
		return
	_shown_pause = site.production_paused
	_shown_priority = site.priority
	_shown_target = site.stock_target
	for command in session.world.pending_commands:
		if command.type == &"set_production" and command.assignment == site.id:
			_shown_pause = command.production_paused
			_shown_priority = command.site_priority
		if command.type == &"set_stock_target" and command.assignment == site.id:
			_shown_target = command.stock_target
	var recipe := session.production.recipe_for(site.id)
	var count := session.production.projected_stock(recipe.outputs.keys()[0])
	_target_label.text = tr("Zapas / cel: %d / %s") % [count, str(_shown_target) if _shown_target else "∞"]
	_highlight(_priorities, _shown_priority + 1)
	_pause_cycle.text = tr("Wznów") if _shown_pause else tr("Wstrzymaj")
	if _shown_pause != site.production_paused or _shown_priority != site.priority or _shown_target != site.stock_target:
		_site_card.text += "\n" + tr("Zmiana w kolejce")


func _production(site: State.BuildingState) -> String:
	var recipe := session.production.recipe_for(site.id)
	if recipe == null:
		return tr("Brak receptury.")
	var inputs := PackedStringArray()
	var outputs := PackedStringArray()
	for item in recipe.inputs:
		inputs.append("%d × %s" % [recipe.inputs[item], _item(item)])
	for item in recipe.outputs:
		outputs.append("%d × %s" % [recipe.outputs[item], _item(item)])
	if recipe.renewable:
		inputs.append(tr("Czerpanie wody") if site.def_id == &"well" else tr("Uprawa i zbiór"))
	var extra := ""
	if site.resource_id and session.world.resource_nodes.has(site.resource_id):
		var node := session.world.resource_nodes[site.resource_id]
		var mine := node.kind == &"ore_deposit"
		inputs.append(tr("1 × Partia złoża") if mine else tr("1 × Drzewo"))
		extra = "\n" + (tr("Pozostałe partie złoża: %d") if mine else tr("Drzewa w lesie: %d")) % node.remaining
	var text := "[color=#8bddca]%s  →  %s[/color]\n" % [", ".join(inputs), ", ".join(outputs)]
	if site.production_paused:
		text += tr("Wstrzymano") + " · "
		if not site.cycle_id:
			return text + tr("Brak aktywnego cyklu") + extra
	var cycle: State.JobState = session.world.jobs.get(site.cycle_id)
	if cycle != null:
		text += tr("Pracownik %d · %d%%") % [cycle.worker_id, floori(100.0 * cycle.progress / cycle.duration_ticks)]
		if cycle.phase != &"working":
			text += " · " + tr("Dojście")
	else:
		var qualified := false
		for role: StringName in session.world.assigned_workers.get(site.id, {}).values():
			if recipe.accepts(role):
				qualified = true
		if not qualified:
			return text + tr("Brak pracownika z właściwą profesją.") + extra
		match session.production.readiness(site, recipe):
			&"target_reached": text += tr("Osiągnięto docelowy zapas.")
			&"output_full": text += tr("Brak miejsca na produkt.")
			&"no_input": text += tr("Brak materiałów na wejściu.")
			&"depleted": text += tr("Wyczerpane źródło surowca.")
			&"source_busy": text += tr("Źródło jest zarezerwowane.")
			_: text += tr("Oczekiwanie na pracownika.")
	return text + extra


func _upgrade_site() -> void:
	if session.runner.submit_upgrade(_site_id) == &"accepted":
		_upgrade.disabled = true


func _building(site: State.BuildingState) -> void:
	_upgrade.visible = session.buildings.can_upgrade(_site_id)
	var home := site != null and site.def_id == &"hut" and site.stage == &"operational"
	var productive := site != null and session.production.recipe_for(site.id) != null
	_site_tabs.get_child(0).visible = home
	_site_tabs.get_child(1).visible = not home
	_site_tabs.get_child(2).visible = productive
	if not _site_tabs.get_child(_site_tab).visible:
		_site_tab = 0 if home else 1
		_hiring = &""
	_highlight(_site_tabs, _site_tab)
	_title.text = tr("Budynek %d") % _site_id
	var title := tr("Magazyn")
	var status := tr("Odbiór produktów")
	if site == null:
		var stock := _storage(_site_id, tr("Zapasy"))
		if _inventory.text != stock:
			_inventory.text = stock
	else:
		var definition: Buildings.Definition = Buildings.DEFINITIONS[site.def_id]
		title = tr(definition.name_key)
		if definition.upgrade_enabled:
			title += " II" if site.level == 2 else " I"
		if _upgrade.visible:
			_upgrade.disabled = session.world.pending_commands.any(func(order): return order.type == &"upgrade" and order.assignment == _site_id)
			_upgrade.text = tr("W kolejce") if _upgrade.disabled else tr("Ulepsz do II · Deski × %d") % definition.construction_cost[&"plank"]
			if site.def_id == &"mill":
				_upgrade.tooltip_text = tr("Dwa stanowiska młynarzy")
			elif site.def_id == &"warehouse":
				_upgrade.tooltip_text = tr("Pojemność po ulepszeniu: %d") % definition.upgraded_capacity
			else:
				_upgrade.tooltip_text = tr("Chata II")
		var stock := _storage(site.input_inventory_id, tr("Wejście") if productive else tr("Zapasy"))
		if site.saved_input:
			stock += "\n" + _storage(site.saved_input, tr("Zabezpieczone zapasy"))
			if site.saved_output:
				stock += "\n" + _storage(site.saved_output, tr("Produkty"))
		if site.output_inventory_id:
			stock += "\n" + _storage(site.output_inventory_id, tr("Wyjście"))
		if _inventory.text != stock:
			_inventory.text = stock
		status = tr("Wstrzymano produkcję") if site.production_paused else tr("Gotowy")
		if site.stage != &"operational":
			status = (tr("Ulepszanie · %d%%") if site.saved_input else tr("Budowa · %d%%")) % floori(100.0 * site.work_done / definition.work_ticks)
			for item in definition.construction_cost:
				status += "\n%s  %d/%d" % [_item(item), session.world.inventory(site.input_inventory_id).stacks.get(item, 0), definition.construction_cost[item]]
	_site_card.text = title + "\n" + status
	_staff.get_parent().visible = _site_tab == 1
	_details.visible = _site_tab != 1
	_controls.visible = _site_tab == 2
	_target_box.visible = _controls.visible
	if _controls.visible:
		_show_settings(site)
	match _site_tab:
		0: _details.text = tr("Przydział miejsca zamieszkania nie jest jeszcze dostępny.")
		1: _staff_list()
		2: _details.text = _production(site)


func _process(_delta: float) -> void:
	var ids := selection.selected_ids()
	var target := selection.building_id
	if target != _site_id or ids != _ids:
		_site_id = target
		_ids = ids
		_track(selection.active_id if ids.has(selection.active_id) else (ids[0] if not ids.is_empty() else 0))
		_portraits_for(ids)
		visible = target != 0 or _worker != 0
		_portraits.get_parent().visible = not target
		_upgrade.hide()
		_site_card.visible = target != 0
		_pack_tabs.visible = not target
		_unit_tabs.visible = not target
		_store_title.visible = target != 0
		_site_tabs.visible = target != 0
		_staff.get_parent().hide()
		_controls.hide()
		_target_box.hide()
		_jobs.hide()
		_details.hide()
	if not visible:
		return
	queue_redraw()
	if target:
		_building(session.world.buildings.get(target))
		return
	var unit := session.world.character(_worker)
	_title.text = tr("Mieszkaniec %d") % _worker if ids.size() == 1 else tr("Zaznaczono: %d") % ids.size()
	for i in ids.size():
		_portraits.get_child(i).set_pressed_no_signal(ids[i] == _worker)
	_highlight(_pack_tabs, _pack_tab)
	_highlight(_unit_tabs, _unit_tab)
	var equipment := _equipment(unit)
	if _inventory.text != equipment:
		_inventory.text = equipment
	_jobs.visible = _unit_tab == 1
	_details.visible = not _jobs.visible
	match _unit_tab:
		0: _details.text = tr("Symulacja potrzeb nie jest jeszcze dostępna.")
		2: _details.text = tr("Poziomy umiejętności nie są jeszcze dostępne.")
		3: _details.text = tr("Mieszkaniec %d\nSiła: %d\nUdźwig surowców: %d\nRozkazy w kolejce: %d") % [_worker, unit.strength, unit.cargo_limit(), unit.order_queue.size()]
	if not _jobs.visible:
		return
	var current := tr(ROLES.get(unit.profession_id, "Bez profesji"))
	if unit.assignment and unit.assignment == session.world.warehouse_id:
		current += " · " + tr("Magazyn")
	elif session.world.buildings.has(unit.assignment):
		var site := session.world.buildings[unit.assignment]
		var definition: Buildings.Definition = Buildings.DEFINITIONS[site.def_id]
		current += " · " + tr(definition.name_key)
		if site.def_id == &"well" and unit.profession_id == &"carrier":
			current += " · " + tr("Nosiwoda")
	_current.text = current
	_current.get_parent().get_node("Unassign").visible = unit.assignment != 0
	for role in _buttons:
		_buttons[role].set_pressed_no_signal(role == (_choice if _choice else unit.profession_id))
	_hint.modulate = Color("ffab91") if _error else Color("9ed8fa")
	if _error:
		_hint.text = _error
	elif _sequence:
		_hint.text = tr("Przydział w kolejce.")
	elif _choice:
		_hint.text = tr(HINTS[_choice])
	elif unit.assignment or unit.recovery_job_id or unit.active_job_id:
		_hint.text = _status(unit)
	else:
		_hint.text = tr("Wybierz profesję, a potem kliknij miejsce pracy PPM.")


func _status(unit: State.CharacterState) -> String:
	var job: State.JobState = session.world.jobs.get(unit.recovery_job_id if unit.recovery_job_id else unit.active_job_id)
	if job != null:
		if job.kind == &"delivery":
			if job.phase == &"recovery":
				return tr("Ładunek czeka na zwrot.")
			return tr("Transport · %d szt.") % job.amount if job.loaded else tr("W drodze po materiały")
		if job.phase == &"working":
			return tr("Praca · %d%%") % floori(100.0 * job.progress / job.duration_ticks)
		return tr("W drodze na stanowisko")
	match unit.idle_reason:
		&"no_input": return tr("Brak surowców.")
		&"output_full": return tr("Brak miejsca na produkt.")
		&"depleted": return tr("Źródło wyczerpane.")
		&"direct_order": return tr("Wykonuje rozkaz gracza.")
	return tr("Oczekuje na pracę.")
