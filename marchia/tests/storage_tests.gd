extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Entry := Inventory.Entry


static func _balanced(session: Session) -> bool:
	var world := session.world
	var weights := {&"ore": 1, &"charcoal": 1, &"iron": 1, &"wood": 1, &"plank": 1, &"shield": 2, &"spear": 2, &"long_spear": 3,
		&"grain": 1, &"flour": 1, &"bread": 1, &"water": 1}
	var totals := {}
	for id in world.inventory_ids():
		var store := world.inventory(id)
		var load_units := 0
		var reserved := 0
		for item: StringName in weights:
			var count: int = store.stacks.get(item, 0)
			if session.inventory.get_available(id, item) < 0:
				return false
			var owner := world.character(store.owner_id)
			if owner != null:
				count += owner.equipment.values().count(item)
			totals[item] = totals.get(item, 0) + count
			load_units += count * weights[item]
			reserved += store.reserved_in.get(item, 0) * weights[item]
		if store.used_capacity != load_units or store.reserved_in_capacity != reserved:
			return false
		if load_units + reserved > store.capacity:
			return false
	for item: StringName in weights:
		if session.inventory.ledger_balance(item) != totals.get(item, 0):
			return false
	return true


static func last_item(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var inv := session.inventory
	var src := inv.create_storage(1)
	var dst := inv.create_storage(1)
	var other := inv.create_storage(1)
	if inv.add_stock(src, &"plank", 1, &"production") != &"accepted":
		return "Cannot seed storage."
	var line := Entry.new(src, &"plank", 1)
	if inv.reserve_bundle(10, [line], [Entry.new(dst, &"plank", 1)]) != &"accepted":
		return "First reservation failed."
	if inv.reserve_bundle(11, [line], [Entry.new(other, &"plank", 1)]) != &"insufficient_stock":
		return "Last item reserved twice."
	line.amount = 99
	if inv.get_available(src, &"plank") != 0 or session.world.inventory(other).reserved_in_capacity != 0:
		return "Caller mutation or partial reservation."
	if inv.consume(src, &"plank", 1, &"consumption") != &"insufficient_stock":
		return "Consumed reserved stock."
	for id in [src, dst]:
		if inv.add_stock(id, &"plank", 1, &"import") != &"insufficient_capacity":
			return "Used reserved capacity or freed outgoing load early."
	if inv.transfer_reserved(src, dst, &"plank", 1, 11) == &"accepted" \
			or inv.transfer_reserved(src, dst, &"plank", 2, 10) == &"accepted" \
			or inv.transfer_reserved(src, other, &"plank", 1, 10) == &"accepted":
		return "Wrong job, quantity or destination accepted."
	if not _balanced(session) or inv.get_available(dst, &"plank") != 0:
		return "Failed transfer changed balance."
	if inv.transfer_reserved(src, dst, &"plank", 1, 10) != &"accepted":
		return "Reserved transfer failed."
	if inv.transfer_reserved(src, dst, &"plank", 1, 10) == &"accepted" or not session.world.reservations.is_empty():
		return "Duplicate transfer or stale reservation."
	if inv.get_available(dst, &"plank") != 1 or not _balanced(session):
		return "Transfer changed physical count."
	if inv.consume(dst, &"plank", 1, &"construction") != &"accepted" or not _balanced(session):
		return "Consumption was not recorded."
	if session.world.stock_ledger[&"plank"] != {&"production": 1, &"construction": -1}:
		return "Transfer polluted source/sink ledger."
	return ""


static func atomic_bundle(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var inv := session.inventory
	var src := inv.create_storage(4)
	var dst := inv.create_storage(3)
	inv.add_stock(src, &"plank", 2, &"extraction")
	inv.add_stock(src, &"shield", 1, &"reward")
	var one := Entry.new(src, &"plank", 1)
	var two := Entry.new(dst, &"plank", 2)
	var shield := Entry.new(dst, &"shield", 1)
	if inv.reserve_bundle(1, [one, one], [two, shield]) != &"insufficient_capacity":
		return "Combined weight was ignored."
	if inv.reserve_bundle(1, [one], [one]) != &"insufficient_capacity":
		return "Same-store output used uncollected space."
	if inv.reserve_bundle(1, [one, one, one], []) != &"insufficient_stock":
		return "Duplicate lines exceeded available stock."
	if not session.world.reservations.is_empty() or inv.get_available(src, &"plank") != 2 or not _balanced(session):
		return "Failed bundle leaked reservations."
	if inv.reserve_bundle(1, [one, one, Entry.new(src, &"shield", 1)], [two]) != &"accepted":
		return "Valid bundle rejected."
	if inv.reserve_bundle(1, [one], []) != &"already_reserved":
		return "Job overwritten."
	if inv.transfer_reserved(src, dst, &"plank", 2, 1) != &"accepted" or inv.get_available(src, &"shield"):
		return "Transfer released unrelated line."
	if inv.release_reservations(1) != &"accepted" or inv.get_available(src, &"shield") != 1:
		return "Remainder not released."
	if inv.release_reservations(1) == &"accepted" or not _balanced(session):
		return "Repeated release changed stock."
	return ""


static func backpack_reservations(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var inv := session.inventory
	inv.initialize_backpack(1, 4, {&"shield": 2})
	var pack := session.world.character(1).inventory_id
	var dst := inv.create_storage(2)
	if inv.reserve_bundle(5, [Entry.new(pack, &"shield", 1)], [Entry.new(dst, &"shield", 1)]) != &"accepted":
		return "Cannot reserve from backpack."
	if inv.equip(1, pack, &"shield", &"off_hand") != &"accepted" or not _balanced(session):
		return "Equip lost reserved stock."
	if inv.add_stock(pack, &"plank", 1, &"import") != &"insufficient_capacity":
		return "Equipping freed carrying capacity."
	if inv.unequip(1, &"off_hand") != &"accepted" or not _balanced(session):
		return "Unequip lost reserved stock."
	# Simulate a destination whose capacity was reduced after booking.
	session.world.inventory(dst).capacity = 1
	if inv.transfer_reserved(pack, dst, &"shield", 1, 5) != &"insufficient_capacity":
		return "Stale capacity accepted."
	session.world.inventory(dst).capacity = 2
	if inv.get_available(pack, &"shield") != 1 or not _balanced(session):
		return "Refusal changed the reservation."
	if inv.transfer_reserved(pack, dst, &"shield", 1, 5) != &"accepted" or not _balanced(session):
		return "Backpack transfer broke balance."
	inv.reserve_bundle(6, [Entry.new(pack, &"shield", 1)], [])
	if inv.equip(1, pack, &"shield", &"off_hand") != &"insufficient_stock":
		return "Equipped reserved item."
	inv.initialize_backpack(2, 1, {})
	var empty := session.world.character(2).inventory_id
	inv.reserve_bundle(7, [], [Entry.new(empty, &"plank", 1)])
	if session.remove_character(2):
		return "Removed reserved destination."
	inv.release_reservations(7)
	if not session.remove_character(2) or not _balanced(session):
		return "Cannot release empty backpack."
	session.new_game()
	if not session.world.reservations.is_empty() or not session.world.stock_ledger.is_empty():
		return "State leaked into new session."
	return ""


static func storage_validation(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var inv := session.inventory
	if inv.create_storage(0) or inv.create_storage(1, [&"unknown"]):
		return "Invalid storage accepted."
	var id := inv.create_storage(500, [&"material"])
	if inv.add_stock(id, &"shield", 1, &"import") != &"category_denied" \
			or inv.reserve_bundle(1, [], [Entry.new(id, &"shield", 1)]) != &"category_denied":
		return "Category filter bypassed."
	if inv.add_stock(id, &"plank", 1, &"export") != &"invalid_reason" \
			or inv.consume(id, &"plank", 1, &"reward") != &"invalid_reason":
		return "Invalid ledger direction."
	if inv.reserve_bundle(1, [], [null]) == &"accepted" or inv.reserve_bundle(0, [], []) == &"accepted":
		return "Invalid reservation accepted."
	for amount in [-1, 0, 9223372036854775807]:
		if inv.reserve_bundle(1, [], [Entry.new(id, &"plank", amount)]) == &"accepted" \
				or inv.add_stock(id, &"plank", amount, &"production") == &"accepted":
			return "Invalid quantity accepted."
	inv.add_stock(id, &"plank", 99, &"import")
	inv.reserve_bundle(2, [], [Entry.new(id, &"plank", 1)])
	if inv.add_stock(id, &"plank", 1, &"production") != &"stack_full" or not _balanced(session):
		return "Inbound stack space reused."
	return ""
