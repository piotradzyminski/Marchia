extends PanelContainer

const Selection := preload("res://scripts/presentation/selection.gd")
const Orders := preload("res://scripts/presentation/order_input.gd")
const State := preload("res://scripts/core/world_state.gd")
const Order := preload("res://scripts/core/command.gd")

@onready var selection: Selection = $"../Selection"
@onready var orders: Orders = $"../Selection/Orders"
var title := Label.new()
var status := Label.new()
var hint := Label.new()
var actions := GridContainer.new()
var primary := Button.new()
var regroup := Button.new()
var _last_ids: Array[int] = []
var _message := ""
var _buttons: Dictionary[StringName, Button] = {}


func _ready() -> void:
	var background := StyleBoxFlat.new()
	background.bg_color = Color("17242ef5")
	background.border_color = Color("a88752")
	background.set_border_width_all(1)
	background.set_corner_radius_all(7)
	background.set_content_margin_all(12)
	add_theme_stylebox_override("panel", background)
	var box := VBoxContainer.new()
	add_child(box)
	box.add_theme_constant_override("separation", 6)
	title.add_theme_color_override("font_color", Color("ffdf93"))
	title.add_theme_font_size_override("font_size", 18)
	box.add_child(title)
	box.add_child(status)
	primary.name = "Primary"
	primary.focus_mode = Control.FOCUS_NONE
	primary.pressed.connect(_primary)
	box.add_child(primary)
	actions.columns = 2
	box.add_child(actions)
	_add_choice(&"line", "Line", tr("Linia"))
	_add_choice(&"column", "Column", tr("Kolumna"))
	_add_choice(&"shield_wall", "Wall", tr("Mur tarcz"))
	_add_choice(&"brace", "Brace", tr("Na sztorc"))
	regroup.name = "Regroup"
	regroup.focus_mode = Control.FOCUS_NONE
	regroup.text = tr("Przegrupuj")
	regroup.pressed.connect(orders.regroup)
	box.add_child(regroup)
	hint.custom_minimum_size.x = 244
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 14)
	box.add_child(hint)
	orders.feedback.connect(_feedback)
	selection.session.world_reset.connect(_reset)
	gui_input.connect(selection.on_panel_input)
	_reset()


func _reset() -> void:
	_last_ids.clear()
	_message = ""
	hide()


func _add_choice(kind: StringName, node_name: String, caption: String) -> void:
	var button := Button.new()
	button.name = node_name
	button.focus_mode = Control.FOCUS_NONE
	button.text = caption
	button.custom_minimum_size.x = 120
	button.toggle_mode = true
	button.pressed.connect(orders.place.bind(kind))
	actions.add_child(button)
	_buttons[kind] = button


func _primary() -> void:
	var ids := selection.selected_ids()
	if ids.is_empty():
		return
	var id := selection.session.world.character(ids[0]).squad_id
	if id != 0:
		selection.select_squad(id)
	else:
		orders.submit(Order.new(State.PLAYER_ID, &"create_squad", PackedInt64Array(ids), Vector2.ZERO))


func _feedback(result: StringName) -> void:
	match result:
		&"", &"accepted":
			_message = ""
		&"blocked", &"invalid_target":
			_message = tr("Brak miejsca. Wybierz wolny teren na mapie.")
		&"missing_equipment":
			_message = tr("Brakuje wyposażenia. Wybierz linię.")
		&"squad_changed", &"invalid_squad", &"already_assigned":
			_message = tr("Skład się zmienił. Zaznacz oddział ponownie.")
		&"regroup_required":
			_message = tr("Najpierw przegrupuj oddział.")
		_:
			_message = tr("Nie można wykonać rozkazu.")


func _process(_delta: float) -> void:
	var ids := selection.selected_ids()
	if ids != _last_ids:
		_last_ids = ids
		_message = ""
	visible = not ids.is_empty()
	if not visible:
		return
	var world := selection.session.world
	var group := selection.selected_squad()
	primary.visible = group == null
	actions.visible = group != null
	regroup.visible = group != null
	hint.modulate = Color("ffc590") if _message != "" else Color("bee7da")
	if group == null:
		var first := world.character(ids[0]).squad_id
		var mixed := false
		for id in ids:
			if world.character(id).squad_id != first:
				mixed = true
		title.text = tr("Zaznaczono: %d") % ids.size()
		primary.text = tr("Wybierz cały oddział") if first else tr("Utwórz oddział")
		primary.disabled = mixed
		status.text = tr("Różne oddziały") if mixed else tr("PPM • ruch   X • stop   H • stój")
		hint.text = _message if _message != "" else (tr("Wybierz jedną grupę.") if mixed else "")
		hint.visible = hint.text != ""
		return
	hint.show()
	title.text = tr("Oddział %d   ·   Skład: %d") % [group.id, ids.size()]
	var states := {&"formed": tr("W szyku"), &"forming": tr("Formowanie"), &"moving": tr("Marsz"),
		&"loose": tr("Luźny marsz"), &"regrouping": tr("Przegrupowanie")}
	status.text = tr("Wybierz szyk") if group.formation_id == &"" else tr("%s · %d%% spójności") % [
		states.get(group.formation_state, tr("Postój")), roundi(group.cohesion * 100)]
	regroup.disabled = group.formation_id == &""
	var choice := orders.placing if orders.placing != &"" else group.formation_id
	for kind in _buttons:
		_buttons[kind].set_pressed_no_signal(kind == choice)
	if _message != "":
		hint.text = _message
	elif orders.placing != &"":
		var layout := selection.session.formations.preview(group.id, choice, group.anchor_xz, orders.front)
		if layout.missing > 0:
			var missing := tr("Brakujące tarcze: %d") if choice == &"shield_wall" else tr("Brakujące długie włócznie: %d")
			hint.text = (missing % layout.missing) + tr(". Wybierz linię.")
		else:
			hint.text = tr("PPM • ustaw   R • obróć\nEsc • anuluj")
	else:
		hint.text = tr("PPM • marsz   X • stop   H • stój")
		if not group.front_ids.is_empty():
			var ready := selection.session.formations.active_stance(group.front_ids[0], group.facing, true)
			hint.text = tr("Postawa gotowa") if ready != &"" else tr("Postawa nieaktywna")
		for id in ids:
			if world.character(id).movement_status in [&"blocked", &"no_path"]:
				hint.text = tr("Brak drogi. Wybierz inny cel.")
				break
