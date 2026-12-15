extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const State := Session.State
const Runner := Session.Runner
const Nav := Session.Navigation
const Motion := preload("res://scripts/navigation/movement_system.gd")
const Order := preload("res://scripts/core/command.gd")
const Model := preload("res://scripts/presentation/city_management_model.gd")
const WorkPanel := preload("res://scripts/presentation/character_work_panel.gd")
const Buttons := preload("res://tests/squad_panel_tests.gd")
const Logistics := preload("res://tests/logistics_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")


static func identity(scene: Node) -> String:
	var s: Session = scene.get_node("GameSession")
	s.set_physics_process(false)
	var unit := s.world.character(1)
	var original_name := unit.character_name
	var attributes := unit.attributes()
	if original_name.is_empty() or attributes.size() != 8 or unit.health != 100 or unit.cargo_limit() != 2:
		return "Missing default character identity, attributes or health."
	for key in attributes:
		if attributes[key] != 10:
			return "Non-neutral starting attribute: %s" % key
	attributes[&"STR"] = 20
	if unit.strength != 10:
		return "Attribute readout can modify the authoritative state."
	var npc_id := s.create_character(Vector2(-8.5, -8.5), 2, true, "Eadgyth")
	var npc := s.world.character(npc_id)
	if npc == null or npc_id == unit.id or npc.owner_id != 2 or not npc.is_female \
			or npc.character_name != "Eadgyth" or npc.attributes() != unit.attributes():
		return "NPC does not share the character model."
	if s.create_character(Vector2.ZERO, 1, false, "[bad]") != 0:
		return "Invalid name accepted during creation."
	if not s.characters.rename(unit.id, "  Oswin  ") or unit.character_name != "Oswin" \
			or s.characters.rename(unit.id, " ") or s.characters.rename(unit.id, "[bad]"):
		return "Name validation or persistence failed."
	if not s.characters.set_attribute(unit.id, &"STR", 20) or unit.cargo_limit() != 5 \
			or s.characters.set_attribute(unit.id, &"STR", 21) or s.characters.set_attribute(unit.id, &"unknown", 10):
		return "STR compatibility or attribute bounds failed."
	if not s.characters.set_attribute(unit.id, &"DEX", 20) \
			or not is_equal_approx(unit.manual_work_multiplier(1.0), 1.2) \
			or not is_equal_approx(unit.manual_work_multiplier(0.5), 1.1) \
			or not is_equal_approx(unit.manual_work_multiplier(0.0), 1.0):
		return "DEX preparation does not respect the work weight."
	if s.runner.submit_assignment(unit.id, &"carrier") != &"accepted":
		return "Existing assignment command rejected."
	s.runner.step()
	if unit.profession_id != &"carrier" or unit.character_name != "Oswin" or unit.strength != 20 or unit.dexterity != 20:
		return "Profession change reset character identity or attributes."
	var model := Model.new(s)
	for row in model.residents():
		if row.id == npc_id:
			return "Non-player NPC leaked into resident register."
		if row.id == unit.id and row.name != "Oswin":
			return "City model did not project the stored name."
	s.new_game()
	if s.world.character(1).character_name != original_name or s.world.character(1).strength != 10 \
			or not s.characters.set_attribute(1, &"PER", 12) or s.world.character(1).perception != 12:
		return "New session did not rebuild the character service and neutral defaults."
	return ""


static func health(scene: Node) -> String:
	var s: Session = scene.get_node("GameSession")
	s.set_physics_process(false)
	var unit := s.world.character(1)
	var id := unit.id
	var events: Array[int] = []
	s.characters.character_died.connect(func(dead_id: int) -> void: events.append(dead_id))
	if not s.characters.set_attribute(id, &"CON", 15) or unit.max_health() != 125 or unit.health != 125:
		return "CON did not change maximum and full health."
	if s.characters.damage(id, 40) != 40 or unit.health != 85 or not unit.alive:
		return "Damage is not applied to the canonical HP."
	if s.characters.heal(id, 20) != 20 or unit.health != 105:
		return "Healing did not restore the expected HP."
	if not s.characters.set_attribute(id, &"CON", 5) or unit.max_health() != 75 or unit.health != 55:
		return "CON change failed to preserve missing HP."
	if s.characters.set_attribute(id, &"CON", 0) or s.characters.damage(id, -1) != 0 \
			or s.characters.heal(id, -10) != 0 or s.characters.damage(99999, 5) != 0:
		return "Invalid health or attribute operation accepted."
	if s.characters.heal(id, 1000) != 20 or unit.health != 75 or s.characters.heal(id, 1) != 0:
		return "Healing exceeded the maximum."
	if s.characters.damage(id, 1000) != 75 or unit.alive or unit.health != 0 \
			or s.world.character(id) != unit or events != [id]:
		return "Lethal damage lost identity or emitted death incorrectly."
	if s.characters.heal(id, 1000) != 0 or s.characters.damage(id, 1) != 0 \
			or s.characters.set_attribute(id, &"CON", 20) or events != [id]:
		return "Dead unit was changed or death was processed twice."
	if s.runner.submit(Order.new(State.PLAYER_ID, &"move", [id], Vector2(5, 5))) == &"accepted":
		return "Dead unit accepted a new order."
	if is_instance_valid(s.world_view.unit_view(id)):
		return "Dead character remained in the active view."
	s.world_view.rebuild(s.world)
	if is_instance_valid(s.world_view.unit_view(id)):
		return "Rebuilding views resurrected a dead character."
	return ""


static func agility(_scene: Node) -> String:
	# Three unobstructed lanes, measured over the same ticks after path startup.
	var world := State.new()
	var nav := Nav.new(Rect2i(0, 0, 40, 14))
	var runner := Runner.new(world, nav)
	var units: Array[State.CharacterState] = []
	for i in 3:
		var y := 2.5 + 4.0 * i
		var id := world.create_character(Vector2(1.5, y))
		var unit := world.character(id)
		unit.agility = [1, 10, 20][i]
		units.append(unit)
		if runner.submit(Order.new(State.PLAYER_ID, &"move", [id], Vector2(30.5, y))) != &"accepted":
			return "AGI movement setup failed."
	for i in 90:
		runner.step()
		if units.all(func(unit: State.CharacterState) -> bool: return unit.movement_status == &"moving"):
			break
	if not units.all(func(unit: State.CharacterState) -> bool: return unit.movement_status == &"moving"):
		return "Movement did not start in all three lanes."
	var starts := PackedVector2Array()
	for unit in units:
		starts.append(unit.position_xz)
	for i in 30:
		runner.step()
	var multipliers := [0.775, 1.0, 1.25]
	for i in 3:
		var travelled := units[i].position_xz.distance_to(starts[i])
		if absf(travelled - Motion.SPEED * multipliers[i]) > 0.03:
			return "Incorrect AGI travel in lane %d: %.3f" % [i, travelled]
	# A formed march must use one speed; assert the slowest member wins.
	var group := world._register_squad(State.PLAYER_ID)
	group.member_ids = PackedInt64Array([units[0].id, units[1].id, units[2].id])
	group.speed_factor = 0.8
	var motion := Motion.new(world, nav, Runner.TICKS_PER_SECOND)
	for unit in units:
		unit.squad_id = group.id
		unit.order_queue.clear()
		var order := Order.new(State.PLAYER_ID, &"move", [unit.id], Vector2(30.5, unit.position_xz.y))
		order.squad_id = group.id
		order.squad_revision = group.revision
		order.formation_anchor = Vector2(30.5, 6.5)
		unit.order_queue.append(order)
		if not is_equal_approx(motion._stride(unit), Motion.SPEED / Runner.TICKS_PER_SECOND * 0.8 * 0.775):
			return "Formation stride ignores its slowest member."
	return ""


static func death_delivery(scene: Node) -> String:
	var s := Logistics._setup(scene)
	s.set_physics_process(false)
	var job := Logistics._loaded(s)
	if job == null:
		return "No loaded trip in health/death fixture."
	var unit := s.world.character(job.worker_id)
	var id := unit.id
	var pack_id := unit.inventory_id
	var amount := job.amount
	var stock := s.inventory.ledger_balance(&"plank")
	var at := unit.position_xz
	if s.characters.damage(id, unit.health) <= 0 or unit.alive or unit.assignment != 0 \
			or unit.active_job_id != 0 or not unit.order_queue.is_empty():
		return "Fatal damage did not stop the carrier."
	if unit.inventory_id != 0 or s.world.recovery_points.get(pack_id) != at \
			or s.world.inventory(pack_id).stacks.get(&"plank", 0) != amount:
		return "Fatal damage lost the physical delivery or recovery point."
	for i in 30:
		s.runner.step()
	if not s.world.reservations.is_empty() or s.inventory.ledger_balance(&"plank") != stock or not Storage._balanced(s):
		return "Death corrupted the economy or left reservations."
	return ""


static func hud(scene: Node) -> String:
	var s: Session = scene.get_node("GameSession")
	s.set_physics_process(false)
	var panel: WorkPanel = scene.get_node("HUD/WorkPanel")
	var tree := scene.get_tree()
	await tree.process_frame
	await tree.process_frame
	panel.selection.inspect_worker(1)
	await tree.process_frame
	await tree.process_frame
	if not panel.visible:
		return "Cannot open the character HUD."
	s.characters.damage(1, 17)
	Buttons._click(panel._unit_tabs.get_child(0) as Button)
	await tree.process_frame
	await tree.process_frame
	if panel._unit_tab != 0 or not panel._health_row.is_visible_in_tree() or panel._health_value.text != "83/100" \
			or panel._health_bar.value != 83 or panel._health_bar.max_value != 100 \
			or panel._health_row.get_index() >= panel._unit_tabs.get_index():
		return "Persistent health header does not show real HP above the tabs."
	if panel._details.text.contains("HP") or panel._details.text.contains("Zdrowie") \
			or not panel._needs_box.is_visible_in_tree() or panel._need_bars.size() != 3:
		return "Health was duplicated in Needs or the three needs are absent."
	var unit := s.world.character(1)
	unit.thirst_minutes = 720
	await tree.process_frame
	await tree.process_frame
	if panel._need_values[&"thirst"].text != "50%":
		return "Thirst bar does not reflect simulation state."
	s.characters.set_attribute(1, &"AGI", 20)
	Buttons._click(panel._unit_tabs.get_child(3) as Button)
	await tree.process_frame
	await tree.process_frame
	var text := panel._details.text
	if not panel._health_row.is_visible_in_tree() or panel._health_value.text != "83/100" \
			or text.contains("HP") or text.contains("Zdrowie") or panel._needs_box.visible:
		return "Health header was hidden or duplicated on Information."
	for expected in [s.world.character(1).character_name, "STR 10", "DEX 10", "CON 10", "PER 10", "INT 10", "CHA 10", "WIL 10", "AGI 20", "125%"]:
		if not text.contains(expected):
			return "Missing character detail: " + expected
	if not s.world.pending_commands.is_empty():
		return "Read-only character HUD issued a world command."
	return ""
