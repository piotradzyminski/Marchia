class_name InventorySystem
extends RefCounted

signal equipment_changed(character_id: int)

const State := preload("res://scripts/core/world_state.gd")
const Item := preload("res://scripts/content/item_def.gd")
const ITEMS := [
	preload("res://resources/items/shield.tres"),
	preload("res://resources/items/spear.tres"),
	preload("res://resources/items/long_spear.tres"),
]

var _world: State
var _items: Dictionary[StringName, Item] = {}


func _init(world: State) -> void:
	_world = world
	for item: Item in ITEMS:
		if not item.is_valid() or _items.has(item.id):
			_items.clear()
			push_error("Invalid or duplicate equipment definition: %s" % item.id)
			return
		_items[item.id] = item


# A scenario may supply initial stock once. Worn items still count towards load.
func initialize_backpack(character_id: int, capacity: int, stock: Dictionary[StringName, int]) -> StringName:
	var unit := _world.character(character_id)
	if unit == null or not unit.alive:
		return &"invalid_character"
	if unit.inventory_id != 0:
		return &"already_initialized"
	if capacity <= 0:
		return &"invalid_capacity"
	var remaining := capacity
	for id in stock:
		var item: Item = _items.get(id)
		if item == null:
			return &"unknown_item"
		var count := stock[id]
		if count <= 0 or count > item.stack_limit:
			return &"invalid_quantity"
		@warning_ignore("integer_division")
		if count > remaining / item.weight_units:
			return &"insufficient_capacity"
		remaining -= count * item.weight_units
	var pack := _world.attach_backpack(character_id, capacity)
	if pack == null:
		return &"id_exhausted"
	pack.stacks.assign(stock)
	return &"accepted"


func get_available(inventory_id: int, item_id: StringName) -> int:
	var pack := _world.inventory(inventory_id)
	return pack.stacks.get(item_id, 0) if pack != null else 0


func equipped(character_id: int, slot: StringName) -> StringName:
	var unit := _world.character(character_id)
	return unit.equipment.get(slot, &"") if unit != null else &""


func has_equipped_tag(character_id: int, tag: StringName) -> bool:
	var unit := _world.character(character_id)
	if unit == null:
		return false
	for id: StringName in unit.equipment.values():
		if _items[id].tags.has(tag):
			return true
	return false


func equip(character_id: int, source_inventory_id: int, item_id: StringName, slot: StringName) -> StringName:
	var unit := _world.character(character_id)
	if unit == null or not unit.alive:
		return &"invalid_character"
	var pack := _world.inventory(source_inventory_id)
	if pack == null or pack.owner_id != character_id or unit.inventory_id != source_inventory_id:
		return &"invalid_source"
	var item: Item = _items.get(item_id)
	if item == null:
		return &"unknown_item"
	if slot != item.equipment_slot:
		return &"invalid_slot"
	if unit.equipment.has(slot):
		return &"slot_occupied"
	var main: Item = _items.get(equipped(character_id, &"main_hand"))
	if item.two_handed and unit.equipment.has(&"off_hand"):
		return &"hand_conflict"
	if slot == &"off_hand" and main != null and main.two_handed:
		return &"hand_conflict"
	var count := get_available(source_inventory_id, item_id)
	if count < 1:
		return &"insufficient_stock"

	if count == 1:
		pack.stacks.erase(item_id)
	else:
		pack.stacks[item_id] = count - 1
	unit.equipment[slot] = item_id
	equipment_changed.emit(character_id)
	return &"accepted"


func unequip(character_id: int, slot: StringName) -> StringName:
	var unit := _world.character(character_id)
	if unit == null or not unit.alive:
		return &"invalid_character"
	if slot not in Item.SLOTS:
		return &"invalid_slot"
	if not unit.equipment.has(slot):
		return &"empty_slot"
	var pack := _world.inventory(unit.inventory_id)
	if pack == null or pack.owner_id != character_id:
		return &"invalid_source"
	var item_id := unit.equipment[slot]
	var count := get_available(pack.id, item_id)
	if count >= _items[item_id].stack_limit:
		return &"stack_full"

	unit.equipment.erase(slot)
	pack.stacks[item_id] = count + 1
	equipment_changed.emit(character_id)
	return &"accepted"
