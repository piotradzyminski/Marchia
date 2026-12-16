extends RefCounted
## M4-02: isolated checks of production state and inventory contracts.

const State := preload("res://scripts/core/world_state.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Production := preload("res://scripts/production/production_system.gd")
const Navigation := preload("res://scripts/navigation/navigation_service.gd")
const Logistics := preload("res://scripts/jobs/logistics_v2.gd")
const JobSystem := preload("res://scripts/jobs/job_system.gd")


static func qualifications(_scene: Node) -> String:
	var recipe = Production.RECIPES[&"make_crossbow"]
	if recipe.minimum_skill_level != 35 or recipe.required_skill != &"bowmaking":
		return "Missing crossbow skill threshold."
	var world := State.new()
	var inventory := Inventory.new(world)
	var system := Production.new(world, inventory, 30)
	var worker := State.CharacterState.new(1, Vector2.ZERO, State.PLAYER_ID)
	worker.profession_id = &"bowyer"
	if system.qualified(recipe, worker):
		return "Inexperienced bowyer can make crossbows."
	worker.skill_xp[&"bowmaking"] = 1000000000
	if not system.qualified(recipe, worker):
		return "Expert bowyer cannot make crossbows."
	worker.profession_id = &"carpenter"
	if system.qualified(recipe, worker):
		return "Carpentry is producing weapons."
	return ""


static func storage_policies(_scene: Node) -> String:
	var world := State.new()
	var inventory := Inventory.new(world)
	var store := inventory.create_storage(100, [&"material"])
	world.warehouse_id = store
	if inventory.add_stock(store, &"wood", 5, &"import") != &"accepted":
		return "Test stock initialization failed."
	if inventory.set_policy(store, &"wood", &"reject", 0) != &"accepted":
		return "Cannot apply warehouse rejection."
	if inventory.space_for(store, &"wood") > 0 or inventory.get_available(store, &"wood") != 5:
		return "Reject removed goods or still accepts deliveries."
	inventory.set_policy(store, &"wood", &"acquire", 7)
	if inventory.space_for(store, &"wood") != 2:
		return "Acquire target does not cap incoming stock."
	inventory.set_policy(store, &"wood", &"dispose", 2)
	if inventory.space_for(store, &"wood") != 0 or inventory.get_available(store, &"wood") != 5:
		return "Dispose unexpectedly accepts inbound goods or removes stock."
	inventory.set_policy(store, &"wood", &"accept", 0)
	if inventory.space_for(store, &"wood") <= 0:
		return "Accept failed to restore warehouse capacity."
	# A reservation created before a policy change must still be deliverable.
	var source_id := inventory.create_storage(100, [&"material"])
	inventory.add_stock(source_id, &"wood", 2, &"import")
	if inventory.reserve_bundle(42, [Inventory.Entry.new(source_id, &"wood", 1)],
			[Inventory.Entry.new(store, &"wood", 1)]) != &"accepted":
		return "Cannot create a test delivery reservation."
	inventory.set_policy(store, &"wood", &"reject", 0)
	if inventory.transfer_reserved(source_id, store, &"wood", 1, 42) != &"accepted":
		return "Policy change stranded an already reserved shipment."
	return ""


static func local_deposits(_scene: Node) -> String:
	var world := State.new()
	var inventory := Inventory.new(world)
	var system := Production.new(world, inventory, 30)
	system.seed_local_deposits(&"clay_deposit", 31, Vector2i(20, 14))
	var first := system.source_at(&"clay_deposit", Vector2i(1, 1))
	var other := system.source_at(&"clay_deposit", Vector2i(18, 12))
	if not first or not other or first == other:
		return "Local clay sources are not independent."
	if first != system.source_at(&"clay_deposit", Vector2i(2, 2)):
		return "Buildings in one sector do not share one finite deposit."
	var total := 0
	for source: State.ResourceNodeState in world.resource_nodes.values():
		if source.kind == &"clay_deposit":
			total += source.remaining
	for remaining in world.local_deposit_quotas[&"clay_deposit"].values():
		total += int(remaining)
	if total != 31:
		return "Regional deposits minted or lost initial quantities."
	system.seed_local_deposits(&"clay_deposit", 31, Vector2i(20, 14))
	var repeated := 0
	for source: State.ResourceNodeState in world.resource_nodes.values():
		if source.kind == &"clay_deposit":
			repeated += source.remaining
	for remaining in world.local_deposit_quotas[&"clay_deposit"].values():
		repeated += int(remaining)
	return "" if repeated == 31 else "Repeated initialization duplicated clay deposits."


static func deferred_recipe(_scene: Node) -> String:
	var world := State.new()
	var inventory := Inventory.new(world)
	var system := Production.new(world, inventory, 30)
	var site := State.BuildingState.new()
	site.id = world._allocate_id()
	site.owner_id = State.PLAYER_ID
	site.def_id = &"brick_kiln"
	site.stage = &"operational"
	site.entrances = [Vector2i(5, 5)]
	site.input_inventory_id = inventory.create_storage(100, [&"material"], site.id)
	world.buildings[site.id] = site
	if not system.configure(site.id, &"fire_bricks"):
		return "Cannot initialize brick kiln."
	site.stock_target = 20
	site.cycle_id = 123
	if not system.request_recipe(site.id, &"fire_tiles") or site.recipe_id != &"fire_bricks" \
			or site.cycle_id != 123:
		return "Queued change interrupted an existing production cycle."
	site.cycle_id = 0
	if inventory.add_stock(site.input_inventory_id, &"clay", 2, &"import") != &"accepted":
		return "Cannot supply old recipe."
	if not system.request_recipe(site.id, &"fire_tiles") or site.pending_recipe_id != &"fire_tiles":
		return "Recipe change rejected while ingredients remain."
	system.process_pending()
	if site.recipe_id != &"fire_bricks":
		return "Changed recipe without clearing old input."
	inventory.consume(site.input_inventory_id, &"clay", 2, &"export")
	system.process_pending()
	if site.recipe_id != &"fire_tiles" or site.pending_recipe_id != &"":
		return "Recipe did not change after input was physically removed."
	if site.stock_target != 0:
		return "Previous product target leaked into new recipe."
	site.stock_target = 8
	if not system.request_recipe(site.id, &"fire_bricks") or site.stock_target != 20:
		return "Returning to bricks did not restore the remembered target."
	return ""


static func logistics_policies(_scene: Node) -> String:
	var world := State.new()
	var inventory := Inventory.new(world)
	var nav := Navigation.new(Rect2i(0, 0, 20, 14))
	var depot := inventory.create_storage(200, [&"material"])
	world.warehouse_id = depot
	world.warehouse_access = Vector2i(1, 1)
	var site := State.BuildingState.new()
	site.id = world._allocate_id()
	site.owner_id = State.PLAYER_ID
	site.def_id = &"warehouse"
	site.stage = &"operational"
	site.warehouse_id = depot
	site.cells = [Vector2i(8, 8)]
	site.entrances = [Vector2i(8, 7)]
	site.input_inventory_id = inventory.create_storage(200, [&"material"], site.id)
	world.buildings[site.id] = site
	var worker_id := world.create_character(Vector2(8.5, 6.5))
	var worker := world.character(worker_id)
	worker.profession_id = &"carrier"
	worker.assignment = site.id
	if inventory.initialize_backpack(worker_id, 50, {}) != &"accepted":
		return "Carrier backpack unavailable."
	var logistics := Logistics.new(world, inventory, nav, JobSystem.PROFESSIONS)
	inventory.add_stock(site.input_inventory_id, &"wood", 8, &"import")
	inventory.set_policy(site.input_inventory_id, &"wood", &"dispose", 2)
	var outgoing := logistics.offer_for(worker)
	if outgoing == null or outgoing.source_id != site.input_inventory_id or outgoing.buffer_id != depot \
			or outgoing.amount <= 0 or outgoing.amount > 6:
		return "Dispose did not schedule a physical warehouse-to-depot trip."
	var filtered_out := logistics.offer_for(worker, &"plank")
	if filtered_out != null and filtered_out.item_id != &"plank":
		return "Dispose ignored the requested item."
	inventory.add_stock(depot, &"wood", 12, &"import")
	inventory.set_policy(site.input_inventory_id, &"wood", &"acquire", 10)
	var inbound := logistics.offer_for(worker)
	if inbound == null or inbound.source_id != depot or inbound.buffer_id != site.input_inventory_id \
			or inbound.amount != 2:
		return "Acquire did not request exactly the warehouse shortage."
	var filtered_in := logistics.offer_for(worker, &"plank")
	if filtered_in != null and filtered_in.item_id != &"plank":
		return "Acquire ignored the requested item."
	return ""
