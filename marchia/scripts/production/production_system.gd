class_name ProductionSystem
extends RefCounted

signal cycle_invalidated(job_id: int, reason: StringName)

const State := preload("res://scripts/core/world_state.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Recipe := preload("res://scripts/content/recipe_def.gd")
const BUFFER_CYCLES := 3
const RECIPES := {
	&"saw_planks": preload("res://resources/recipes/saw_planks.tres"),
	&"harvest_grain": preload("res://resources/recipes/harvest_grain.tres"),
	&"grind_flour": preload("res://resources/recipes/grind_flour.tres"),
	&"bake_bread": preload("res://resources/recipes/bake_bread.tres"),
	&"mine_ore": preload("res://resources/recipes/mine_ore.tres"),
	&"burn_charcoal": preload("res://resources/recipes/burn_charcoal.tres"),
	&"smelt_iron": preload("res://resources/recipes/smelt_iron.tres"),
	&"forge_spear": preload("res://resources/recipes/forge_spear.tres"),
	&"draw_water": preload("res://resources/recipes/draw_water.tres"),
	&"fell_tree": preload("res://resources/recipes/fell_tree.tres"),
	&"dig_clay": preload("res://resources/recipes/dig_clay.tres"),
	&"quarry_stone": preload("res://resources/recipes/quarry_stone.tres"),
	&"fire_bricks": preload("res://resources/recipes/fire_bricks.tres"),
	&"fire_tiles": preload("res://resources/recipes/fire_tiles.tres"),
	&"make_ceramics": preload("res://resources/recipes/make_ceramics.tres"),
	&"cut_stone": preload("res://resources/recipes/cut_stone.tres"),
	&"make_furniture": preload("res://resources/recipes/make_furniture.tres"),
	&"make_bow": preload("res://resources/recipes/make_bow.tres"),
	&"make_crossbow": preload("res://resources/recipes/make_crossbow.tres"),
	&"make_shield": preload("res://resources/recipes/make_shield.tres"),
}

var _world: State
var _inventory: Inventory
var _ticks_per_minute: int


func _init(world: State, inventory: Inventory, ticks_per_minute: int) -> void:
	_world = world
	_inventory = inventory
	_ticks_per_minute = ticks_per_minute


func create_source(kind: StringName, quantity: int) -> int:
	if kind not in [&"tree", &"ore_deposit", &"clay_deposit", &"stone_deposit"] or quantity <= 0:
		return 0
	var node := State.ResourceNodeState.new()
	node.id = _world._allocate_id()
	if node.id == 0:
		return 0
	node.kind = kind
	node.remaining = quantity
	_world.resource_nodes[node.id] = node
	return node.id


func configure(id: int, recipe_id: StringName, source_id := 0) -> bool:
	var site: State.BuildingState = _world.buildings.get(id)
	var recipe: Recipe = RECIPES.get(recipe_id)
	if site == null or site.stage != &"operational" or site.owner_id != State.PLAYER_ID \
			or recipe == null or not recipe.is_valid() or not recipe.building_tags.has(site.def_id):
		return false
	var node: State.ResourceNodeState = _world.resource_nodes.get(source_id)
	if recipe.source_kind != &"":
		if node == null or node.kind != recipe.source_kind:
			return false
		if node.min_cell.x >= 0 and not Rect2i(node.min_cell,
				node.max_cell - node.min_cell).has_point(site.cell):
			return false
	elif source_id:
		return false
	var store := _world.inventory(site.input_inventory_id)
	var load_in := _inventory.material_capacity(recipe.inputs)
	var load_out := _inventory.goods_capacity(recipe.outputs)
	if store == null or store.owner_id != id or load_out <= 0 \
			or (not recipe.inputs.is_empty() and load_in <= 0):
		return false
	if not site.output_inventory_id:
		var categories: Array[StringName] = []
		for item in recipe.outputs:
			var category := &"material" if _inventory.is_material(item) else &"equipment"
			if not categories.has(category):
				categories.append(category)
		site.output_inventory_id = _inventory.create_storage(load_out * BUFFER_CYCLES, categories, id)
	var output := _world.inventory(site.output_inventory_id)
	if output == null or output == store or output.owner_id != id or output.capacity < load_out:
		return false
	if store.used_capacity + store.reserved_in_capacity > load_in * BUFFER_CYCLES or output.used_capacity + output.reserved_in_capacity > load_out * BUFFER_CYCLES:
		return false
	if site.recipe_id != recipe_id:
		for item in store.stacks:
			if store.stacks[item] > 0 and not recipe.inputs.has(item):
				return false
		for item in output.stacks:
			if output.stacks[item] > 0 and not recipe.outputs.has(item):
				return false
	if site.cycle_id:
		if site.recipe_id == recipe_id and site.resource_id == source_id:
			return true
		cycle_invalidated.emit(site.cycle_id, &"recipe_changed")
		if site.cycle_id:
			return false
	if site.recipe_id != recipe_id:
		if site.recipe_id != &"":
			site.recipe_stock_targets[site.recipe_id] = site.stock_target
		site.stock_target = site.recipe_stock_targets.get(recipe_id, 0)
	site.recipe_id = recipe_id
	site.resource_id = source_id
	store.capacity = maxi(1, load_in * BUFFER_CYCLES)
	output.capacity = load_out * BUFFER_CYCLES
	site.input_targets = recipe.inputs.duplicate()
	for item in site.input_targets:
		site.input_targets[item] *= BUFFER_CYCLES
	store.item_limits = site.input_targets.duplicate()
	store.allowed_goods.assign(recipe.inputs.keys())
	output.allowed_goods.assign(recipe.outputs.keys())
	# A previously used workshop may change output categories (material/equipment).
	var output_categories: Array[StringName] = []
	for item in recipe.outputs:
		var category := &"material" if _inventory.is_material(item) else &"equipment"
		if not output_categories.has(category):
			output_categories.append(category)
	output.allowed_categories = output_categories
	output.item_limits.clear()
	return true



func qualified(recipe: Recipe, unit: State.CharacterState) -> bool:
	return unit != null and unit.alive and recipe != null and recipe.accepts(unit.profession_id) \
		and (recipe.minimum_skill_level <= 0 or unit.skill_level(recipe.required_skill) >= recipe.minimum_skill_level)


func can_request_recipe(id: int, recipe_id: StringName) -> bool:
	var site: State.BuildingState = _world.buildings.get(id)
	var recipe: Recipe = RECIPES.get(recipe_id)
	return site != null and site.stage == &"operational" and site.owner_id == State.PLAYER_ID \
		and recipe != null and recipe.is_valid() and recipe.building_tags.has(site.def_id) \
		and recipe.source_kind == &""


func request_recipe(id: int, recipe_id: StringName) -> bool:
	if not can_request_recipe(id, recipe_id):
		return false
	var site: State.BuildingState = _world.buildings[id]
	if site.recipe_id == recipe_id:
		site.pending_recipe_id = &""
		return true
	site.pending_recipe_id = recipe_id
	process_pending()
	return true


func process_pending() -> void:
	for site: State.BuildingState in _world.buildings.values():
		if site.pending_recipe_id == &"" or site.cycle_id or site.stage != &"operational":
			continue
		var input := _world.inventory(site.input_inventory_id)
		var output := _world.inventory(site.output_inventory_id)
		if input == null or output == null or not input.stacks.is_empty() or not output.stacks.is_empty() \
				or not input.reserved_in.is_empty() or not input.reserved_out.is_empty() \
				or not output.reserved_in.is_empty() or not output.reserved_out.is_empty():
			continue
		if configure(site.id, site.pending_recipe_id):
			site.pending_recipe_id = &""


func seed_local_deposits(kind: StringName, total: int, map_size: Vector2i) -> void:
	# Register fixed quotas without allocating world IDs in an unrelated game.
	# Each of four regions creates its source only on the first actual extraction.
	if kind not in [&"clay_deposit", &"stone_deposit"] or total <= 0 or map_size.x < 2 or map_size.y < 2:
		return
	if _world.local_deposit_quotas.has(kind):
		return
	_world.deposit_map_size = map_size
	var quotas: Dictionary = {}
	for y in 2:
		for x in 2:
			var part: int = y * 2 + x
			quotas[Vector2i(x, y)] = int(total / 4) + int(part < total % 4)
	_world.local_deposit_quotas[kind] = quotas


func source_at(kind: StringName, cell: Vector2i) -> int:
	var size := _world.deposit_map_size
	if size.x < 2 or size.y < 2 or cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
		return 0
	var region := Vector2i(int(cell.x * 2 / size.x), int(cell.y * 2 / size.y))
	var quotas: Dictionary = _world.local_deposit_quotas.get(kind, {})
	if not quotas.has(region) or quotas[region] <= 0:
		# Quota was consumed to create one persistent source, possibly now depleted.
		for source: State.ResourceNodeState in _world.resource_nodes.values():
			if source.kind == kind and source.min_cell.x >= 0 and Rect2i(source.min_cell,
					source.max_cell - source.min_cell).has_point(cell):
				return source.id
		return 0
	var source_id := create_source(kind, quotas[region])
	if source_id <= 0:
		return 0
	quotas[region] = 0
	var source: State.ResourceNodeState = _world.resource_nodes[source_id]
	source.min_cell = Vector2i(int(size.x * region.x / 2), int(size.y * region.y / 2))
	source.max_cell = Vector2i(int(size.x * (region.x + 1) / 2), int(size.y * (region.y + 1) / 2))
	source.center_cell = Vector2i(int((source.min_cell.x + source.max_cell.x) / 2),
		int((source.min_cell.y + source.max_cell.y) / 2))
	if kind == &"clay_deposit" and _world.clay_deposit_id == 0:
		_world.clay_deposit_id = source_id
	if kind == &"stone_deposit" and _world.stone_deposit_id == 0:
		_world.stone_deposit_id = source_id
	return source_id


func can_select_recipe(id: int, recipe_id: StringName) -> bool:
	var site: State.BuildingState = _world.buildings.get(id)
	var recipe: Recipe = RECIPES.get(recipe_id)
	if site == null or site.stage != &"operational" or site.owner_id != State.PLAYER_ID \
			or recipe == null or not recipe.is_valid() or not recipe.building_tags.has(site.def_id) \
			or recipe.source_kind != &"":
		return false
	var input := _world.inventory(site.input_inventory_id)
	var output := _world.inventory(site.output_inventory_id)
	if input == null or output == null:
		return false
	for item in input.stacks:
		if input.stacks[item] > 0 and not recipe.inputs.has(item):
			return false
	for item in output.stacks:
		if output.stacks[item] > 0 and not recipe.outputs.has(item):
			return false
	return true

func recipe_for(id: int) -> Recipe:
	var site: State.BuildingState = _world.buildings.get(id)
	if site == null or site.stage != &"operational" or site.owner_id != State.PLAYER_ID or (site.entrances.is_empty() and site.def_id != &"field"):
		return null
	var recipe: Recipe = RECIPES.get(site.recipe_id)
	return recipe if recipe != null and recipe.building_tags.has(site.def_id) else null


func duration(recipe: Recipe) -> int:
	return recipe.duration_world_minutes * _ticks_per_minute


func projected_stock(item: StringName) -> int:
	# A pickup reserves both the outgoing stack and warehouse space. Count it once.
	var total := 0
	var warehouse := _world.inventory(_world.warehouse_id)
	if warehouse != null:
		total += _inventory.get_available(warehouse.id, item) + warehouse.reserved_in.get(item, 0)
	for site in _world.buildings.values():
		if site.owner_id == State.PLAYER_ID and site.stage == &"operational" and site.def_id in [&"warehouse", &"granary"]:
			var store := _world.inventory(site.input_inventory_id)
			total += _inventory.get_available(store.id, item) + store.reserved_in.get(item, 0)
		if site.owner_id != State.PLAYER_ID or site.stage != &"operational" or not site.output_inventory_id:
			continue
		var output := _world.inventory(site.output_inventory_id)
		if output != null and output.owner_id == site.id:
			total += _inventory.get_available(output.id, item) + output.reserved_in.get(item, 0)
	return total


func readiness(site: State.BuildingState, recipe: Recipe) -> StringName:
	if site.pending_recipe_id != &"" and site.cycle_id == 0:
		return &"switching_recipe"
	if site.production_paused:
		return &"production_paused"
	if site.cycle_id:
		return &"occupied"
	if site.stock_target > 0 and projected_stock(recipe.outputs.keys()[0]) >= site.stock_target:
		return &"target_reached"
	var input := _world.inventory(site.input_inventory_id)
	if input == null or input.owner_id != site.id:
		return &"invalid_target"
	var output := _world.inventory(site.output_inventory_id)
	if output == null or output.owner_id != site.id or site.input_inventory_id == site.output_inventory_id:
		return &"invalid_target"
	if output.capacity - output.used_capacity - output.reserved_in_capacity < _inventory.goods_capacity(recipe.outputs):
		return &"output_full"
	for item in recipe.outputs:
		if _inventory.space_for(output.id, item) < recipe.outputs[item]:
			return &"output_full"
	if recipe.source_kind != &"":
		var node: State.ResourceNodeState = _world.resource_nodes.get(site.resource_id)
		if node == null or node.kind != recipe.source_kind or node.remaining <= 0:
			return &"depleted"
		if node.reserved_by:
			return &"source_busy"
	for item in recipe.inputs:
		if _inventory.get_available(site.input_inventory_id, item) < recipe.inputs[item]:
			return &"no_input"
	return &"accepted"


func claim(job: State.JobState, unit: State.CharacterState) -> bool:
	var recipe := recipe_for(job.destination_id)
	if recipe == null or job.kind != &"produce" or job.phase != &"pending" or not unit.alive \
			or unit.owner_id != State.PLAYER_ID or unit.assignment != job.destination_id or not qualified(recipe, unit):
		return false
	var site := _world.buildings[job.destination_id]
	if readiness(site, recipe) != &"accepted":
		return false
	var take: Array[Inventory.Entry] = []
	var put: Array[Inventory.Entry] = []
	for item in recipe.inputs:
		take.append(Inventory.Entry.new(site.input_inventory_id, item, recipe.inputs[item]))
	for item in recipe.outputs:
		put.append(Inventory.Entry.new(site.output_inventory_id, item, recipe.outputs[item]))
	if _inventory.reserve_bundle(job.id, take, put) != &"accepted":
		return false
	job.recipe_id = recipe.id
	job.resource_id = site.resource_id
	job.source_id = site.input_inventory_id
	job.buffer_id = site.output_inventory_id
	job.duration_ticks = duration(recipe)
	if job.resource_id:
		_world.resource_nodes[job.resource_id].reserved_by = job.id
	site.cycle_id = job.id
	return true


func valid(job: State.JobState, unit: State.CharacterState) -> bool:
	var recipe := recipe_for(job.destination_id)
	if recipe == null or not unit.alive or unit.active_job_id != job.id or job.worker_id != unit.id \
			or recipe.id != job.recipe_id or not qualified(recipe, unit) \
			or unit.assignment != job.destination_id or not _world.reservations.has(job.id):
		return false
	var site := _world.buildings[job.destination_id]
	if site.cycle_id != job.id or site.input_inventory_id != job.source_id or site.output_inventory_id != job.buffer_id \
			or site.resource_id != job.resource_id or _world.inventory(job.source_id) == null or _world.inventory(job.buffer_id) == null:
		return false
	if job.resource_id:
		var node: State.ResourceNodeState = _world.resource_nodes.get(job.resource_id)
		return node != null and node.reserved_by == job.id and node.remaining > 0 and node.kind == recipe.source_kind
	return recipe.source_kind.is_empty()


func finish(job: State.JobState, unit: State.CharacterState) -> bool:
	if job.phase != &"working" or job.progress != job.duration_ticks or not valid(job, unit):
		return false
	var recipe := recipe_for(job.destination_id)
	var site := _world.buildings[job.destination_id]
	if not _inventory.commit_recipe(job.id, site, recipe.inputs, recipe.outputs):
		return false
	if job.resource_id:
		_world.resource_nodes[job.resource_id].remaining -= 1
	return true


func release(job: State.JobState) -> void:
	var site: State.BuildingState = _world.buildings.get(job.destination_id)
	if site != null and site.cycle_id == job.id:
		site.cycle_id = 0
	var node: State.ResourceNodeState = _world.resource_nodes.get(job.resource_id)
	if node != null and node.reserved_by == job.id:
		node.reserved_by = 0
