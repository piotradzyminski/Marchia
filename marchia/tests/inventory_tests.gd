extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const Item := preload("res://scripts/content/item_def.gd")
const State := preload("res://scripts/core/world_state.gd")


static func _total(unit: State.CharacterState, world: State, id: StringName) -> int:
	var pack := world.inventory(unit.inventory_id)
	return pack.stacks.get(id, 0) + unit.equipment.values().count(id)


static func balance(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var inventory := session.inventory
	var unit := session.world.character(1)
	var initial: Dictionary[StringName, int] = {&"shield": 2, &"spear": 1}
	if inventory.initialize_backpack(1, 6, initial) != &"accepted":
		return "Cannot initialize exact capacity."
	initial.clear()
	var pack := unit.inventory_id
	for cycle in 10:
		if inventory.equip(1, pack, &"shield", &"off_hand") != &"accepted":
			return "Cannot equip shield."
		if inventory.equip(1, pack, &"spear", &"main_hand") != &"accepted":
			return "One-handed combination rejected."
		if inventory.get_available(pack, &"shield") != 1 or inventory.get_available(pack, &"spear") != 0:
			return "Worn items counted in backpack."
		if not inventory.has_equipped_tag(1, &"shield") or inventory.has_equipped_tag(1, &"polearm"):
			return "Wrong equipped tags."
		if _total(unit, session.world, &"shield") != 2 or _total(unit, session.world, &"spear") != 1:
			return "Equipping changed item totals."
		if inventory.equip(1, pack, &"shield", &"off_hand") != &"slot_occupied":
			return "Overwrote occupied slot."
		if inventory.unequip(1, &"main_hand") != &"accepted" or inventory.unequip(1, &"off_hand") != &"accepted":
			return "Cannot return items to backpack."
		if inventory.unequip(1, &"off_hand") != &"empty_slot":
			return "Empty slot returned an item."
		if not unit.equipment.is_empty() or inventory.get_available(pack, &"shield") != 2 or inventory.get_available(pack, &"spear") != 1:
			return "Round trip changed stock."
	return ""


static func hands(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var inv := session.inventory
	var unit := session.world.character(1)
	if inv.initialize_backpack(1, 5, {&"shield": 1, &"long_spear": 1}) != &"accepted":
		return "Invalid fixture."
	var pack := unit.inventory_id
	if inv.equip(1, pack, &"shield", &"off_hand") != &"accepted":
		return "Shield rejected."
	if inv.equip(1, pack, &"long_spear", &"main_hand") != &"hand_conflict":
		return "Both hands required."
	if inv.get_available(pack, &"long_spear") != 1 or inv.equipped(1, &"off_hand") != &"shield":
		return "Conflict changed shield or stock."
	inv.unequip(1, &"off_hand")
	if inv.equip(1, pack, &"long_spear", &"main_hand") != &"accepted":
		return "Empty hands rejected."
	if inv.equip(1, pack, &"shield", &"off_hand") != &"hand_conflict":
		return "Off hand was not locked."
	if not inv.has_equipped_tag(1, &"polearm") or unit.equipment.size() != 1:
		return "Two-handed item must occupy one physical location."
	if _total(unit, session.world, &"long_spear") != 1 or _total(unit, session.world, &"shield") != 1:
		return "Conflict changed stock."
	if inv.unequip(1, &"main_hand") != &"accepted" or inv.equip(1, pack, &"shield", &"off_hand") != &"accepted":
		return "Off hand remained locked."
	return ""


static func validation(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var inv := session.inventory
	var unit := session.world.character(1)
	var bad := Item.new()
	if bad.is_valid():
		return "Empty definition accepted."
	if inv.initialize_backpack(1, 1, {&"shield": 1}) != &"insufficient_capacity":
		return "Capacity exceeded."
	if inv.initialize_backpack(1, 10, {&"shield": 1, &"unknown": 1}) != &"unknown_item":
		return "Unknown definition accepted."
	for count in [-1, 0, 11]:
		if inv.initialize_backpack(1, 100, {&"shield": count}) != &"invalid_quantity":
			return "Invalid quantity accepted."
	if unit.inventory_id != 0:
		return "Failed initialization left a backpack."
	if inv.initialize_backpack(1, 2, {&"shield": 1}) != &"accepted":
		return "Valid stock rejected."
	var pack := unit.inventory_id
	if inv.initialize_backpack(1, 2, {&"shield": 1}) != &"already_initialized":
		return "Initial stock granted twice."
	if inv.equip(2, pack, &"shield", &"off_hand") != &"invalid_source":
		return "Equipment taken from another character."
	if inv.equip(1, pack, &"shield", &"head") != &"invalid_slot":
		return "Wrong slot accepted."
	if inv.equip(1, pack, &"spear", &"main_hand") != &"insufficient_stock":
		return "Created missing item."
	unit.alive = false
	if inv.equip(1, pack, &"shield", &"off_hand") != &"invalid_character":
		return "Dead character equipped item."
	if inv.get_available(pack, &"shield") != 1 or not unit.equipment.is_empty():
		return "Failed operation changed inventory."
	return ""


static func lifecycle(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var inv := session.inventory
	if inv.initialize_backpack(1, 2, {&"shield": 1}) != &"accepted":
		return "Initial stock failed."
	var pack := session.world.character(1).inventory_id
	if session.world.character(pack) != null or session.remove_character(1):
		return "ID collision or lost backpack."
	if inv.equip(1, pack, &"shield", &"off_hand") != &"accepted" or session.remove_character(1):
		return "Removal lost equipped item."
	if inv.initialize_backpack(2, 1, {}) != &"accepted":
		return "Empty backpack rejected."
	var empty := session.world.character(2).inventory_id
	if not session.remove_character(2) or session.world.inventory(empty) != null:
		return "Orphaned empty backpack."
	if session.create_character(Vector2.ZERO) <= empty:
		return "Reused inventory ID."
	session.new_game()
	if session.inventory == inv or session.inventory.has_equipped_tag(1, &"shield") or session.world.inventory(pack) != null:
		return "Stock leaked across sessions."
	return ""
