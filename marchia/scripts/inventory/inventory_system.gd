class_name InventorySystem
extends RefCounted

signal equipment_changed(character_id: int)

const State := preload("res://scripts/core/world_state.gd")
const Item := preload("res://scripts/content/item_def.gd")
const ITEMS := [
	preload("res://resources/items/wood.tres"),
	preload("res://resources/items/grain.tres"),
	preload("res://resources/items/flour.tres"),
	preload("res://resources/items/bread.tres"),
	preload("res://resources/items/ore.tres"),
	preload("res://resources/items/charcoal.tres"),
	preload("res://resources/items/iron.tres"),
	preload("res://resources/items/water.tres"),
	preload("res://resources/items/plank.tres"),
	preload("res://resources/items/shield.tres"),
	preload("res://resources/items/spear.tres"),
	preload("res://resources/items/long_spear.tres"),
	preload("res://resources/items/clay.tres"),
	preload("res://resources/items/brick.tres"),
	preload("res://resources/items/tile.tres"),
	preload("res://resources/items/ceramic.tres"),
	preload("res://resources/items/stone.tres"),
	preload("res://resources/items/stone_block.tres"),
	preload("res://resources/items/furniture.tres"),
	preload("res://resources/items/bow.tres"),
	preload("res://resources/items/crossbow.tres"),
]
const SOURCES := [&"production", &"import", &"reward", &"extraction"]
const SINKS := [&"recipe", &"consumption", &"export", &"destruction", &"construction"]
const POLICY_MODES := [&"accept", &"reject", &"acquire", &"dispose"]

class Entry:
	var inventory_id: int
	var item_id: StringName
	var amount: int

	func _init(store: int, item: StringName, quantity: int) -> void:
		inventory_id = store
		item_id = item
		amount = quantity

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
	pack.used_capacity = capacity - remaining
	for id in stock:
		_record(id, stock[id], &"initial")
	return &"accepted"


func get_available(inventory_id: int, item_id: StringName) -> int:
	var pack := _world.inventory(inventory_id)
	if pack == null:
		return 0
	return pack.stacks.get(item_id, 0) - pack.reserved_out.get(item_id, 0)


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
	if item.category != &"equipment" or slot != item.equipment_slot:
		return &"invalid_slot"
	if unit.equipment.has(slot):
		return &"slot_occupied"
	var main: Item = _items.get(equipped(character_id, &"main_hand"))
	if item.two_handed and unit.equipment.has(&"off_hand"):
		return &"hand_conflict"
	if slot == &"off_hand" and main != null and main.two_handed:
		return &"hand_conflict"
	if get_available(source_inventory_id, item_id) < 1:
		return &"insufficient_stock"
	_adjust(pack.stacks, item_id, -1)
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
	if pack.stacks.get(item_id, 0) + pack.reserved_in.get(item_id, 0) >= _items[item_id].stack_limit:
		return &"stack_full"

	unit.equipment.erase(slot)
	_adjust(pack.stacks, item_id, 1)
	equipment_changed.emit(character_id)
	return &"accepted"


func material_capacity(cost: Dictionary[StringName, int]) -> int:
	for id in cost:
		if not is_material(id):
			return 0
	return goods_capacity(cost)


func goods_capacity(cost: Dictionary[StringName, int]) -> int:
	var total := 0
	for id in cost:
		var item: Item = _items.get(id)
		if item == null or cost[id] <= 0 or cost[id] > item.stack_limit:
			return 0
		@warning_ignore("integer_division")
		if cost[id] > (9223372036854775807 - total) / item.weight_units:
			return 0
		total += cost[id] * item.weight_units
	return total


func create_storage(capacity: int, categories: Array[StringName] = [], owner_id: int = 0) -> int:
	if capacity <= 0:
		return 0
	for category in categories:
		if not _items.values().any(func(item: Item) -> bool: return item.category == category):
			return 0
	var store := _world._create_inventory(capacity)
	if store == null:
		return 0
	store.allowed_categories = categories.duplicate()
	if owner_id != 0:
		store.owner_id = owner_id
	return store.id


func expand_storage(id: int, capacity: int) -> void:
	var store := _world.inventory(id)
	if store == null or capacity <= store.capacity:
		return
	for item: Item in _items.values():
		if item.category == &"material":
			store.item_limits[item.id] = floori(float(item.stack_limit) * capacity / store.capacity)
	store.capacity = capacity


func _adjust(counts: Dictionary[StringName, int], item_id: StringName, delta: int) -> void:
	var total: int = counts.get(item_id, 0) + delta
	if total == 0:
		counts.erase(item_id)
	else:
		counts[item_id] = total


func _record(item_id: StringName, delta: int, reason: StringName) -> void:
	var totals: Dictionary = _world.stock_ledger.get_or_add(item_id, {})
	totals[reason] = totals.get(reason, 0) + delta


func ledger_balance(item_id: StringName) -> int:
	var total := 0
	for value: int in _world.stock_ledger.get(item_id, {}).values():
		total += value
	return total


func is_policy_store(id: int) -> bool:
	if id <= 0 or _world.inventory(id) == null:
		return false
	if id == _world.warehouse_id:
		return true
	var owner: int = _world.inventory(id).owner_id
	var site: State.BuildingState = _world.buildings.get(owner)
	return site != null and site.stage == &"operational" and site.input_inventory_id == id \
		and site.def_id in [&"warehouse", &"granary"]


func policy(id: int, item: StringName) -> StringName:
	var store := _world.inventory(id)
	return store.good_policies.get(item, &"accept") if is_policy_store(id) else &"accept"


func policy_target(id: int, item: StringName) -> int:
	var store := _world.inventory(id)
	return int(store.good_targets.get(item, 0)) if is_policy_store(id) else 0


func validate_policy(id: int, item: StringName, mode: StringName, target: int) -> StringName:
	if not is_policy_store(id):
		return &"invalid_target"
	var definition: Item = _items.get(item)
	if definition == null or mode not in POLICY_MODES or target < 0 or target > definition.stack_limit:
		return &"invalid_command"
	if mode == &"acquire" and target <= 0:
		return &"invalid_command"
	return &"accepted"


func set_policy(id: int, item: StringName, mode: StringName, target: int) -> StringName:
	var check := validate_policy(id, item, mode, target)
	if check != &"accepted":
		return check
	var store := _world.inventory(id)
	if mode == &"accept":
		store.good_policies.erase(item)
		store.good_targets.erase(item)
	else:
		store.good_policies[item] = mode
		store.good_targets[item] = target if mode in [&"acquire", &"dispose"] else 0
	return &"accepted"



func _space(store: State.InventoryState, item: Item, quantity: int, extra_load: int = 0, return_cargo := false) -> StringName:
	if not store.allowed_goods.is_empty() and not store.allowed_goods.has(item.id):
		return &"category_denied"
	if not store.allowed_categories.is_empty() and not store.allowed_categories.has(item.category):
		return &"category_denied"
	var occupied: int = store.stacks.get(item.id, 0) + store.reserved_in.get(item.id, 0)
	# quantity == 0 means an already-reserved delivery is being committed.
	# A later policy change must not destroy or strand goods already in transit.
	if quantity > 0 and not return_cargo and is_policy_store(store.id):
		var mode := policy(store.id, item.id)
		if mode in [&"reject", &"dispose"]:
			return &"category_denied"
		if mode == &"acquire" and occupied + quantity > policy_target(store.id, item.id):
			return &"stack_full"
	if quantity > int(store.item_limits.get(item.id, item.stack_limit)) - occupied:
		return &"stack_full"
	var free := store.capacity - store.used_capacity - store.reserved_in_capacity - extra_load
	if free < 0:
		return &"insufficient_capacity"
	@warning_ignore("integer_division")
	if quantity > free / item.weight_units:
		return &"insufficient_capacity"
	return &"accepted"


func _change_stock(store: State.InventoryState, item: Item, delta: int) -> void:
	_adjust(store.stacks, item.id, delta)
	store.used_capacity += delta * item.weight_units


func add_stock(inventory_id: int, item_id: StringName, quantity: int, reason: StringName) -> StringName:
	if reason not in SOURCES:
		return &"invalid_reason"
	return _external_change(inventory_id, item_id, quantity, reason, true)


func consume(inventory_id: int, item_id: StringName, quantity: int, reason: StringName) -> StringName:
	if reason not in SINKS:
		return &"invalid_reason"
	return _external_change(inventory_id, item_id, quantity, reason, false)


func _external_change(inventory_id: int, item_id: StringName, quantity: int,
		reason: StringName, incoming: bool) -> StringName:
	var store := _world.inventory(inventory_id)
	if store == null:
		return &"invalid_inventory"
	var item: Item = _items.get(item_id)
	if item == null:
		return &"unknown_item"
	if quantity <= 0:
		return &"invalid_quantity"
	if incoming:
		var result := _space(store, item, quantity)
		if result != &"accepted":
			return result
	elif quantity > get_available(inventory_id, item_id):
		return &"insufficient_stock"
	var delta := quantity if incoming else -quantity
	_change_stock(store, item, delta)
	_record(item_id, delta, reason)
	return &"accepted"


# One active bundle per job. Repeated lines for the same store and item are merged.
func reserve_bundle(job_id: int, outbound: Array[Entry], inbound: Array[Entry]) -> StringName:
	if job_id <= 0 or (outbound.is_empty() and inbound.is_empty()):
		return &"invalid_reservation"
	if _world.reservations.has(job_id):
		return &"already_reserved"
	var bundle := State.ReservationBundle.new()
	var result := _stage(bundle, job_id, outbound, false)
	if result != &"accepted":
		return result
	result = _stage(bundle, job_id, inbound, true)
	if result != &"accepted":
		return result
	for entry in bundle.entries:
		entry.id = _world._allocate_id()
		if entry.id == 0:
			return &"id_exhausted"
	for entry in bundle.entries:
		_apply_reservation(entry, 1)
	_world.reservations[job_id] = bundle
	return &"accepted"


func _stage(bundle: State.ReservationBundle, job_id: int, lines: Array[Entry], inbound: bool, return_cargo := false) -> StringName:
	var grouped: Dictionary[int, Dictionary] = {}
	for line in lines:
		if line == null or _world.inventory(line.inventory_id) == null:
			return &"invalid_inventory"
		var item: Item = _items.get(line.item_id)
		if item == null:
			return &"unknown_item"
		var amounts: Dictionary = grouped.get_or_add(line.inventory_id, {})
		var previous: int = amounts.get(item.id, 0)
		var limit: int = _world.inventory(line.inventory_id).item_limits.get(item.id, item.stack_limit)
		if line.amount <= 0 or line.amount > limit - previous:
			return &"invalid_quantity"
		amounts[item.id] = previous + line.amount
	for store_id in grouped:
		var store := _world.inventory(store_id)
		var extra_load := 0
		for item_id: StringName in grouped[store_id]:
			var amount: int = grouped[store_id][item_id]
			var item := _items[item_id]
			if inbound:
				var result := _space(store, item, amount, extra_load, return_cargo)
				if result != &"accepted":
					return result
				extra_load += amount * item.weight_units
			elif amount > get_available(store_id, item_id):
				return &"insufficient_stock"
			var entry := State.ReservationState.new()
			entry.job_id = job_id
			entry.inventory_id = store_id
			entry.inbound = inbound
			entry.item_id = item_id
			entry.amount = amount
			entry.capacity_units = amount * item.weight_units
			entry.created_tick = _world.tick
			bundle.entries.append(entry)
	return &"accepted"


func _apply_reservation(entry: State.ReservationState, signum: int) -> void:
	var store := _world.inventory(entry.inventory_id)
	if store == null and signum < 0:
		return
	if entry.inbound:
		_adjust(store.reserved_in, entry.item_id, signum * entry.amount)
		store.reserved_in_capacity += signum * entry.capacity_units
	else:
		_adjust(store.reserved_out, entry.item_id, signum * entry.amount)


# Validate the complete recipe before mutating stock. No partial commits or callbacks.
func commit_recipe(cycle_id: int, site: State.BuildingState, inputs: Dictionary[StringName, int],
		outputs: Dictionary[StringName, int]) -> bool:
	var bundle: State.ReservationBundle = _world.reservations.get(cycle_id)
	if bundle == null or site.cycle_id != cycle_id or bundle.entries.size() != inputs.size() + outputs.size():
		return false
	for line in bundle.entries:
		var store := _world.inventory(line.inventory_id)
		if store == null or store.owner_id != site.id:
			return false
		if line.inbound:
			if store.id != site.output_inventory_id or outputs.get(line.item_id, 0) != line.amount \
					or store.reserved_in.get(line.item_id, 0) < line.amount or store.used_capacity + store.reserved_in_capacity > store.capacity:
				return false
		elif store.id != site.input_inventory_id or inputs.get(line.item_id, 0) != line.amount \
				or store.reserved_out.get(line.item_id, 0) < line.amount or store.stacks.get(line.item_id, 0) < line.amount:
			return false
	release_reservations(cycle_id)
	for line in bundle.entries:
		var delta := line.amount if line.inbound else -line.amount
		_change_stock(_world.inventory(line.inventory_id), _items[line.item_id], delta)
		_record(line.item_id, delta, &"production" if line.inbound else &"recipe")
	return true


# The site owns this bundle across worker changes. Validate every line before committing.
func extend_construction(site_id: int, store_id: int, lines: Array[Entry]) -> bool:
	var bundle: State.ReservationBundle = _world.reservations.get(site_id)
	var store := _world.inventory(store_id)
	if store == null or store.owner_id != site_id or bundle == null or lines.size() != bundle.entries.size():
		return false
	for i in lines.size():
		var entry := bundle.entries[i]
		var extra := lines[i].amount - entry.amount
		if entry.inbound or entry.inventory_id != store_id or entry.item_id != lines[i].item_id \
				or extra < 0 or extra > get_available(store_id, entry.item_id):
			return false
	for i in lines.size():
		var entry := bundle.entries[i]
		_adjust(store.reserved_out, entry.item_id, lines[i].amount - entry.amount)
		entry.amount = lines[i].amount
	return true


func finish_construction(site_id: int, store_id: int, cost: Dictionary[StringName, int]) -> bool:
	var bundle: State.ReservationBundle = _world.reservations.get(site_id)
	var store := _world.inventory(store_id)
	if store == null or store.owner_id != site_id or bundle == null or bundle.entries.size() != cost.size():
		return false
	for entry in bundle.entries:
		if entry.inbound or entry.inventory_id != store_id or entry.amount != cost.get(entry.item_id, 0) \
				or store.stacks.get(entry.item_id, 0) < entry.amount or store.reserved_out.get(entry.item_id, 0) < entry.amount:
			return false
	release_reservations(site_id)
	for entry in bundle.entries:
		_change_stock(store, _items[entry.item_id], -entry.amount)
		_record(entry.item_id, -entry.amount, &"construction")
	return true


func release_reservations(job_id: int) -> StringName:
	var bundle: State.ReservationBundle = _world.reservations.get(job_id)
	if bundle == null:
		return &"invalid_reservation"
	for entry in bundle.entries:
		_apply_reservation(entry, -1)
	_world.reservations.erase(job_id)
	return &"accepted"


# Consume exactly one outgoing and one incoming line. Other lines remain reserved.
func transfer_reserved(source_id: int, destination_id: int, item_id: StringName,
		quantity: int, job_id: int, lock_cargo := false) -> StringName:
	var source := _world.inventory(source_id)
	var destination := _world.inventory(destination_id)
	if source == null or destination == null or source == destination:
		return &"invalid_inventory"
	if quantity <= 0:
		return &"invalid_quantity"
	var bundle: State.ReservationBundle = _world.reservations.get(job_id)
	if bundle == null:
		return &"invalid_reservation"
	var outgoing: State.ReservationState
	var incoming: State.ReservationState
	for entry in bundle.entries:
		if entry.job_id != job_id or entry.item_id != item_id or entry.amount != quantity:
			continue
		if entry.inbound and entry.inventory_id == destination_id:
			incoming = entry
		if not entry.inbound and entry.inventory_id == source_id:
			outgoing = entry
	if incoming == null or outgoing == null:
		return &"reservation_mismatch"
	var item := _items[item_id]
	# Check the current limits with this delivery already included in reserved_in.
	var result := _space(destination, item, 0)
	if result != &"accepted":
		return result
	if source.reserved_out.get(item_id, 0) < quantity or get_available(source_id, item_id) < 0:
		return &"insufficient_stock"
	if destination.reserved_in.get(item_id, 0) < quantity or destination.reserved_in_capacity < incoming.capacity_units:
		return &"reservation_mismatch"
	_apply_reservation(outgoing, -1)
	_apply_reservation(incoming, -1)
	_change_stock(source, item, -quantity)
	_change_stock(destination, item, quantity)
	bundle.entries.erase(outgoing)
	if lock_cargo:
		incoming.inbound = false
		_apply_reservation(incoming, 1)
	else:
		bundle.entries.erase(incoming)
	if bundle.entries.is_empty():
		_world.reservations.erase(job_id)
	return &"accepted"


func is_material(item_id: StringName) -> bool:
	return _items.has(item_id) and _items[item_id].category == &"material"


func material_load(inventory_id: int) -> int:
	var store := _world.inventory(inventory_id)
	if store == null:
		return 0
	var total := 0
	for item in store.stacks:
		if _items[item].category == &"material":
			total += store.stacks[item]
	for item in store.reserved_in:
		if _items[item].category == &"material":
			total += store.reserved_in[item]
	return total


func space_for(id: int, item_id: StringName) -> int:
	var store := _world.inventory(id)
	var item: Item = _items.get(item_id)
	if store == null or item == null or _space(store, item, 1) != &"accepted":
		return 0
	var free := store.capacity - store.used_capacity - store.reserved_in_capacity
	var occupied: int = store.stacks.get(item_id, 0) + store.reserved_in.get(item_id, 0)
	@warning_ignore("integer_division")
	var maximum := mini(int(store.item_limits.get(item.id, item.stack_limit)) - occupied, free / item.weight_units)
	if is_policy_store(id) and policy(id, item_id) == &"acquire":
		maximum = mini(maximum, policy_target(id, item_id) - occupied)
	return maxi(0, maximum)


# Keep the outgoing lock on the backpack, but release the abandoned destination.
func release_inbound(job_id: int) -> void:
	var bundle := _world.reservations[job_id]
	for entry in bundle.entries.duplicate():
		if entry.inbound:
			_apply_reservation(entry, -1)
			bundle.entries.erase(entry)


func reserve_return(job_id: int, destination: int) -> StringName:
	var bundle: State.ReservationBundle = _world.reservations.get(job_id)
	if bundle == null or bundle.entries.size() != 1 or bundle.entries[0].inbound:
		return &"invalid_reservation"
	var cargo := bundle.entries[0]
	if cargo.inventory_id == destination:
		return &"invalid_inventory"
	var staged := State.ReservationBundle.new()
	var result := _stage(staged, job_id, [Entry.new(destination, cargo.item_id, cargo.amount)], true, true)
	if result != &"accepted":
		return result
	var entry := staged.entries[0]
	entry.id = _world._allocate_id()
	if entry.id == 0:
		return &"id_exhausted"
	bundle.entries.append(entry)
	_apply_reservation(entry, 1)
	return &"accepted"


func drop_backpack(unit: State.CharacterState) -> void:
	var pack := _world.inventory(unit.inventory_id)
	if unit.alive or pack == null:
		return
	for item_id: StringName in unit.equipment.values():
		_adjust(pack.stacks, item_id, 1)
	unit.equipment.clear()
	unit.inventory_id = 0
	pack.owner_id = pack.id
	_world.recovery_points[pack.id] = unit.position_xz
	equipment_changed.emit(unit.id)
