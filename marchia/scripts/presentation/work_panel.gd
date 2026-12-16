extends PanelContainer

const Selection := preload("res://scripts/presentation/selection.gd")
const State := preload("res://scripts/core/world_state.gd")
const Buildings := preload("res://scripts/buildings/building_system.gd")
const Production := preload("res://scripts/production/production_system.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const ROLES := {&"builder": "Budowniczy", &"carrier": "Tragarz", &"woodcutter": "Drwal", &"craftsman": "Rzemieślnik",
	&"farmer": "Rolnik", &"miller": "Młynarz", &"baker": "Piekarz", &"miner": "Górnik", &"blacksmith": "Kowal", &"brickmaker": "Ceglarz", &"potter": "Garncarz", &"stonemason": "Kamieniarz",
	&"carpenter": "Stolarz", &"bowyer": "Łuczarz", &"armorer": "Płatnerz"}
const FEMALE_ROLES := {&"carrier": "Tragarka", &"farmer": "Rolniczka", &"baker": "Piekarka"}
const HINTS := {&"builder": "Kliknij plan budowy.", &"carrier": "Kliknij studnię, magazyn, warsztat lub plan.",
	&"farmer": "Kliknij pole.", &"miller": "Kliknij młyn.", &"baker": "Kliknij piekarnię.",
	&"woodcutter": "Kliknij obóz drwali lub tartak.", &"craftsman": "Kliknij tartak, węglarnię lub hutę.",
	&"miner": "Kliknij kopalnię.", &"blacksmith": "Kliknij kuźnię.", &"brickmaker": "Kliknij cegielnię.",
	&"potter": "Kliknij garncarnię.", &"stonemason": "Kliknij warsztat kamieniarza.",
	&"carpenter": "Kliknij stolarnię.", &"bowyer": "Kliknij warsztat łuczarza.",
	&"armorer": "Kliknij warsztat płatnerza."}

const GOLD := Color("ffda91")
const UNIT_TABS := ["Potrzeby", "Profesja", "Umiejętności", "Informacje"]
const SITE_TABS := ["Mieszkańcy", "Pracownicy", "Produkcja", "Dostawy"]
const ITEMS := {&"wood": "Drewno", &"plank": "Deski", &"shield": "Tarcza", &"spear": "Włócznia", &"long_spear": "Długa włócznia",
	&"grain": "Zboże", &"flour": "Mąka", &"bread": "Chleb", &"water": "Woda",
	&"ore": "Ruda", &"iron": "Żelazo", &"charcoal": "Węgiel drzewny", &"clay": "Glina", &"brick": "Cegły", &"tile": "Dachówki",
	&"ceramic": "Ceramika", &"stone": "Kamień", &"stone_block": "Bloki kamienne",
	&"furniture": "Meble", &"bow": "Łuk", &"crossbow": "Kusza"}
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
var _cancel_plan: Button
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
var _recipe_picker := OptionButton.new()
var _policy_panel := VBoxContainer.new()
var _policy_item := OptionButton.new()
var _policy_mode := OptionButton.new()
var _policy_target := SpinBox.new()
var _policy_apply: Button
var _policy_store := 0
var _policy_cache_item: StringName
const POLICY_LABELS := ["Przyjmuj", "Nie przyjmuj", "Pozyskaj", "Pozbądź się"]
const POLICY_MODES := [&"accept", &"reject", &"acquire", &"dispose"]
var _picker_site := 0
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
	_cancel_plan = _button("CancelPlan", tr("Anuluj budowę"))
	_cancel_plan.pressed.connect(_cancel_selected_plan)
	_cancel_plan.hide()
	selected.add_child(_cancel_plan)
	selected.add_child(_target_box)
	_target_box.hide()
	_target_label.tooltip_text = tr("Zapas całej osady z zaplanowaną produkcją. Po osiągnięciu celu budynek wstrzyma kolejne cykle.")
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
	detail.add_child(_policy_panel)
	_policy_panel.hide()
	var policy_title := Label.new()
	policy_title.text = tr("Polityka magazynu · wybierz towar")
	_policy_panel.add_child(policy_title)
	var policy_top := HBoxContainer.new()
	_policy_panel.add_child(policy_top)
	_policy_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_policy_item.item_selected.connect(_policy_item_changed)
	policy_top.add_child(_policy_item)
	for definition in Inventory.ITEMS:
		_policy_item.add_item(_item(definition.id))
		_policy_item.set_item_metadata(_policy_item.item_count - 1, definition.id)
	_policy_mode.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for title in POLICY_LABELS:
		_policy_mode.add_item(tr(title))
	_policy_mode.item_selected.connect(_policy_mode_changed)
	policy_top.add_child(_policy_mode)
	var policy_bottom := HBoxContainer.new()
	_policy_panel.add_child(policy_bottom)
	_policy_target.min_value = 0
	_policy_target.max_value = 1000
	_policy_target.step = 1
	_policy_target.value = 10
	_policy_target.custom_minimum_size.x = 82
	policy_bottom.add_child(_policy_target)
	_policy_apply = _button("ApplyStoragePolicy", tr("Zastosuj politykę"))
	_policy_apply.pressed.connect(_apply_storage_policy)
	policy_bottom.add_child(_policy_apply)
	_pause_cycle = _button("PauseCycle", tr("Wstrzymaj"))
	_pause_cycle.pressed.connect(_toggle_cycle)
	_controls.add_child(_pause_cycle)
	var caption := Label.new()
	caption.text = tr("Priorytet")
	caption.add_theme_font_size_override("font_size", 13)
	_controls.add_child(caption)
	_controls.add_child(_priorities)
	_priorities.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_recipe_picker.tooltip_text = tr("Zmiana produktu uruchamia fizyczny zwrot starych surowców i towarów; obecny cykl zostanie ukończony.")
	_recipe_picker.item_selected.connect(_select_recipe)
	_controls.add_child(_recipe_picker)
	for label in ["Niski", "Normalny", "Wysoki", "Pilny"]:
		var index := _priorities.get_child_count()
		var button := _button("Priority%d" % index, tr(label))
		button.toggle_mode = true
		button.pressed.connect(_set_priority.bind(index - 1))
		button.tooltip_text = tr("Priorytet zadań produkcji i odbioru towaru. Pełne bufory są opróżniane w pierwszej kolejności.")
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
	var unemployed := _button(&"NoProfession", tr("Bez profesji"))
	unemployed.pressed.connect(_choose.bind(&""))
	grid.add_child(unemployed)
	_buttons[&""] = unemployed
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
	_picker_site = 0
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
		if not session.world.character(id).allows_role(role):
			_error = tr("Pominięto osoby bez dostępu do zawodu.")
			continue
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
		if place and not (role == &"builder" and session.world.character(id).automatic_site):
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
	for item in store.reserved_in:
		text += "\n" + tr("Przyjęcie: %s × %d") % [_item(item), store.reserved_in[item]]
	for item in store.reserved_out:
		text += "\n" + tr("Rezerwacja: %s × %d") % [_item(item), store.reserved_out[item]]
		text += "\n" + tr("Dostępne: %s × %d") % [_item(item), session.inventory.get_available(id, item)]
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


func _select_recipe(index: int) -> void:
	if _site_id <= 0 or index < 0:
		return
	var id := StringName(_recipe_picker.get_item_metadata(index))
	if session.runner.submit_recipe(_site_id, id) != &"accepted":
		_error = tr("Nie można zlecić zmiany receptury.")
		_picker_site = 0

func _refresh_recipe_picker(site: State.BuildingState) -> void:
	if site == null or site.stage != &"operational":
		_recipe_picker.hide()
		return
	if _picker_site != site.id:
		_picker_site = site.id
		_recipe_picker.clear()
		for recipe_id: StringName in Production.RECIPES:
			var recipe = Production.RECIPES[recipe_id]
			if not recipe.building_tags.has(site.def_id):
				continue
			var labels := PackedStringArray()
			for item in recipe.outputs:
				labels.append(_item(item))
			_recipe_picker.add_item(", ".join(labels))
			_recipe_picker.set_item_metadata(_recipe_picker.item_count - 1, recipe_id)
	_recipe_picker.visible = _recipe_picker.item_count > 1
	for i in _recipe_picker.item_count:
		if _recipe_picker.get_item_metadata(i) == (site.pending_recipe_id if site.pending_recipe_id != &"" else site.recipe_id):
			_recipe_picker.select(i)
			break

func _selected_policy_item() -> StringName:
	if _policy_item.selected < 0:
		return &""
	return StringName(_policy_item.get_item_metadata(_policy_item.selected))


func _refresh_policy(store_id: int) -> void:
	var item := _selected_policy_item()
	if store_id <= 0 or item == &"":
		return
	if _policy_store == store_id and _policy_cache_item == item:
		return
	_policy_store = store_id
	_policy_cache_item = item
	var mode := session.inventory.policy(store_id, item)
	var index := POLICY_MODES.find(mode)
	_policy_mode.select(index if index >= 0 else 0)
	var definition = Inventory.ITEMS.filter(func(definition): return definition.id == item)
	if not definition.is_empty():
		_policy_target.max_value = definition[0].stack_limit
	var current := session.inventory.policy_target(store_id, item)
	_policy_target.value = current if current > 0 else mini(10, int(_policy_target.max_value))
	_policy_target.visible = mode in [&"acquire", &"dispose"]


func _policy_item_changed(_index: int) -> void:
	_policy_cache_item = &""
	_refresh_policy(_policy_store)


func _policy_mode_changed(index: int) -> void:
	_policy_target.visible = POLICY_MODES[index] in [&"acquire", &"dispose"]


func _apply_storage_policy() -> void:
	var item := _selected_policy_item()
	if item == &"" or _policy_store == 0:
		return
	var mode: StringName = POLICY_MODES[_policy_mode.selected]
	var target := int(_policy_target.value) if mode in [&"acquire", &"dispose"] else 0
	if session.runner.submit_storage_policy(_policy_store, item, mode, target) == &"accepted":
		_policy_apply.text = tr("Zapis w kolejce")
	else:
		_policy_apply.text = tr("Błędna polityka")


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
	_refresh_recipe_picker(site)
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
	var extra := "\n" + tr("Cykl: %d min · %s") % [recipe.duration_world_minutes, tr(ROLES[recipe.required_job])]
	for role in recipe.alternate_jobs:
		extra += " / " + tr(ROLES[role])
	if recipe.minimum_skill_level > 0:
		extra += "\n" + tr("Wymagana umiejętność: %s · poziom %d") % [
			tr(String(recipe.required_skill)), recipe.minimum_skill_level]
	if site.pending_recipe_id != &"":
		extra += "\n" + tr("Zmiana receptury w kolejce — odbiór zapasów")
	if site.resource_id and session.world.resource_nodes.has(site.resource_id):
		var node := session.world.resource_nodes[site.resource_id]
		var deposit := node.kind in [&"ore_deposit", &"clay_deposit", &"stone_deposit"]
		inputs.append(tr("1 × Partia złoża") if deposit else tr("1 × Drzewo"))
		extra += "\n" + (tr("Pozostałe partie złoża: %d") if deposit else tr("Drzewa w lesie: %d")) % node.remaining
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
		if recipe.minimum_skill_level > 0:
			var skilled := false
			for worker_id: int in session.world.assigned_workers.get(site.id, {}):
				if session.production.qualified(recipe, session.world.character(worker_id)):
					skilled = true
			if not skilled:
				return text + tr("Brak pracownika z wymaganą umiejętnością.") + extra
		match session.production.readiness(site, recipe):
			&"switching_recipe": text += tr("Trwa zmiana receptury i zwrot towarów.")
			&"target_reached": text += tr("Osiągnięto docelowy zapas.")
			&"output_full": text += tr("Brak miejsca na produkt.")
			&"no_input":
				var missing := PackedStringArray()
				for item in recipe.inputs:
					var need := recipe.inputs[item] - session.inventory.get_available(site.input_inventory_id, item)
					if need > 0:
						missing.append("%s × %d" % [_item(item), need])
				text += tr("Brakuje do cyklu: %s") % ", ".join(missing)
			&"depleted": text += tr("Wyczerpane źródło surowca.")
			&"source_busy": text += tr("Źródło jest zarezerwowane.")
			_: text += tr("Oczekiwanie na pracownika.")
	return text + extra


func _upgrade_site() -> void:
	if session.runner.submit_upgrade(_site_id) == &"accepted":
		_upgrade.disabled = true


func _cancel_selected_plan() -> void:
	if session.runner.submit_cancel_building(_site_id) == &"accepted":
		_cancel_plan.disabled = true


func _store_name(id: int) -> String:
	if id == session.world.warehouse_id:
		return tr("Magazyn startowy")
	var store := session.world.inventory(id)
	if store == null:
		return "—"
	var site: State.BuildingState = session.world.buildings.get(store.owner_id)
	if site == null:
		return tr("Odzysk materiałów")
	return "%s #%d" % [tr(Buildings.DEFINITIONS[site.def_id].name_key), site.id]


func _deliveries() -> String:
	var rows := PackedStringArray()
	for trip in session.runner.jobs.deliveries_for(_site_id):
		var phase := tr("Oczekiwanie na pracownika")
		match trip.phase:
			&"to_source": phase = tr("Po odbiór")
			&"to_destination": phase = tr("W drodze")
			&"returning": phase = tr("Zwrot")
			&"recovery": phase = tr("Oczekiwanie na zwrot")
			&"blocked": phase = tr("Dostawa zablokowana")
		if not trip.worker_id:
			rows.append("%s · %s" % [_item(trip.item_id), phase])
			continue
		var target := session.world.warehouse_id if trip.phase in [&"returning", &"recovery"] else trip.buffer_id
		rows.append("[color=#8bddca]%s × %d[/color] · %s · #%d" % [_item(trip.item_id), trip.amount, phase, trip.worker_id])
		rows.append("%s → %s" % [_store_name(trip.source_id), _store_name(target)])
	return "\n".join(rows) if not rows.is_empty() else tr("Brak aktywnych dostaw.")


func _building(site: State.BuildingState) -> void:
	_cancel_plan.visible = session.buildings.can_cancel(_site_id)
	if _cancel_plan.visible:
		_cancel_plan.disabled = session.world.pending_commands.any(func(order): return order.type == &"cancel_building" and order.assignment == _site_id)
		_cancel_plan.text = tr("W kolejce") if _cancel_plan.disabled else (tr("Anuluj ulepszenie") if site.saved_input else tr("Anuluj budowę"))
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
			if not session.world.assigned_workers.get(site.id, {}).values().has(&"builder"):
				status += "\n" + tr("Brak budowniczego")
			elif site.work_done >= session.buildings.work_limit(site):
				status += "\n" + tr("Czeka na materiały")
	_site_card.text = title + "\n" + status
	_staff.get_parent().visible = _site_tab == 1
	_details.visible = _site_tab != 1
	_controls.visible = _site_tab == 2
	_target_box.visible = _controls.visible
	if _controls.visible:
		_show_settings(site)
	var store_id := 0
	if site == null:
		store_id = _site_id
	elif site.stage == &"operational" and site.def_id in [&"warehouse", &"granary"]:
		store_id = site.input_inventory_id
	_policy_panel.visible = session.inventory.is_policy_store(store_id) and _site_tab in [1, 3]
	if _policy_panel.visible:
		_refresh_policy(store_id)
	else:
		_policy_store = 0
		_policy_cache_item = &""
	match _site_tab:
		0:
			var occupants := PackedStringArray()
			for id in session.world.character_ids():
				var person := session.world.character(id)
				if person.alive and person.home_id == site.id:
					occupants.append((tr("Mieszkanka %d") if person.is_female else tr("Mieszkaniec %d")) % id)
			var pantry := session.world.inventory(site.input_inventory_id)
			for item in pantry.allowed_goods:
				occupants.append(tr("%s: %d/%d · w drodze: %d") % [_item(item), pantry.stacks.get(item, 0), pantry.item_limits[item], pantry.reserved_in.get(item, 0)])
			_details.text = tr("Zajęte miejsca: %d/%d") % [occupants.size(), Buildings.DEFINITIONS[site.def_id].beds] + "\n" + "\n".join(occupants)
		1: _staff_list()
		2: _details.text = _production(site)
		3:
			var trips := _deliveries()
			if _details.text != trips:
				_details.text = trips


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
		_cancel_plan.hide()
		_site_card.visible = target != 0
		_pack_tabs.visible = not target
		_unit_tabs.visible = not target
		_store_title.visible = target != 0
		_site_tabs.visible = target != 0
		_staff.get_parent().hide()
		_controls.hide()
		_policy_panel.hide()
		_policy_store = 0
		_policy_cache_item = &""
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
	_title.text = (tr("Mieszkanka %d") if unit.is_female else tr("Mieszkaniec %d")) % _worker if ids.size() == 1 else tr("Zaznaczono: %d") % ids.size()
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
		0: _details.text = _needs_text(unit)
		2: _details.text = tr("Poziomy umiejętności nie są jeszcze dostępne.")
		3:
			var name_text := (tr("Mieszkanka %d") if unit.is_female else tr("Mieszkaniec %d")) % _worker
			_details.text = name_text + "\n" + tr("Siła: %d\nUdźwig surowców: %d\nRozkazy w kolejce: %d") % [unit.strength, unit.cargo_limit(), unit.order_queue.size()]
	if not _jobs.visible:
		return
	var labels := FEMALE_ROLES if unit.is_female else ROLES
	var current := tr(labels.get(unit.profession_id, "Bez profesji"))
	if unit.assignment and unit.assignment == session.world.warehouse_id:
		current += " · " + tr("Magazyn")
	elif session.world.buildings.has(unit.assignment):
		var site := session.world.buildings[unit.assignment]
		var definition: Buildings.Definition = Buildings.DEFINITIONS[site.def_id]
		current += " · " + tr(definition.name_key)
		if site.def_id == &"hut" and unit.profession_id == &"carrier" and site.stage == &"operational":
			current += " · " + tr("Zaopatrzenie domu")
		if site.def_id == &"well" and unit.profession_id == &"carrier":
			current += " · " + tr("Nosiwoda")
	if unit.supplies_home():
		current += " · " + tr("Zaopatrzenie domu")
	elif unit.automatic_site:
		current += " · " + tr("Auto")
	_current.text = current
	_current.get_parent().get_node("Unassign").visible = unit.assignment != 0
	for role in _buttons:
		_buttons[role].visible = unit.allows_role(role)
		if _buttons[role].visible:
			_buttons[role].text = tr(labels.get(role, "Bez profesji"))
		_buttons[role].set_pressed_no_signal(role == (_choice if _choice else unit.profession_id))
	_hint.modulate = Color("ffab91") if _error else Color("9ed8fa")
	if _error:
		_hint.text = _error
	elif _sequence:
		_hint.text = tr("Przydział w kolejce.")
	elif _choice:
		_hint.text = tr(HINTS[_choice])
	elif unit.waiting_for_site or unit.automatic_site:
		_hint.text = tr("Wskaż plac budowy PPM.")
	elif unit.assignment or unit.recovery_job_id or unit.active_job_id:
		_hint.text = _status(unit)
	else:
		_hint.text = tr("Wybierz profesję, a potem kliknij miejsce pracy PPM.")


func _needs_text(unit: State.CharacterState) -> String:
	var rows := PackedStringArray()
	rows.append(tr("Sytość: %d%%") % ceili(100.0 * unit.food_minutes / State.RESIDENT.meal_minutes))
	rows.append(tr("Energia: %d%%") % ceili(100.0 * unit.awake_left / State.RESIDENT.awake_minutes))
	rows.append(tr("Chata %d") % unit.home_id if unit.home_id else tr("Brak miejsca w chacie"))
	if not unit.food_minutes:
		rows.append(tr("Głód · wydajność pracy %d%%") % State.RESIDENT.hungry_efficiency)
	var task: State.JobState = session.world.jobs.get(unit.active_job_id)
	if task != null and task.kind in [&"meal", &"rest"]:
		rows.append(_status(unit))
	else:
		match unit.need_issue:
			&"no_bread": rows.append(tr("Brak chleba w magazynach."))
			&"pack_full": rows.append(tr("Brak miejsca w plecaku."))
			&"no_route": rows.append(tr("Brak dojścia. Ponowię próbę."))
	return "\n".join(rows)


func _status(unit: State.CharacterState) -> String:
	var job: State.JobState = session.world.jobs.get(unit.recovery_job_id if unit.recovery_job_id else unit.active_job_id)
	if job != null:
		if job.kind == &"meal":
			return tr("W drodze po chleb")
		if job.kind == &"rest":
			return tr("Odpoczywa w chacie") if job.phase == &"working" else tr("Wraca do chaty")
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
