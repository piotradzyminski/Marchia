extends RefCounted
## Read-only city projections. The prototype has one player settlement.

const Session := preload("res://scripts/core/game_session.gd")
const State := Session.State
const Buildings := Session.Buildings
const Inventory := Session.Inventory
const Production := Session.Production
const CATEGORIES := {
	&"hut": &"housing", &"warehouse": &"storage", &"granary": &"storage",
	&"logging_camp": &"resources", &"mine": &"resources", &"well": &"infrastructure",
	&"field": &"food", &"mill": &"food", &"bakery": &"food",
	&"sawmill": &"industry", &"charcoal_kiln": &"industry", &"smelter": &"industry",
	&"forge": &"industry",
	&"clay_pit": &"resources", &"quarry": &"resources",
	&"brick_kiln": &"industry", &"pottery": &"industry", &"stonecutter": &"industry",
	&"carpenter_shop": &"industry", &"bowyer_shop": &"industry", &"armorer_shop": &"industry",
}

var session: Session


func _init(source: Session) -> void:
	session = source


func residents(role: StringName = &"all", housing: StringName = &"all",
		skill: StringName = &"all", minimum_level := 1, age_group: StringName = &"all") -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var world := session.world
	var ids := world.character_ids()
	ids.sort()
	for id in ids:
		var unit := world.character(id)
		if not unit.alive or unit.owner_id != State.PLAYER_ID:
			continue
		var home: State.BuildingState = world.buildings.get(unit.home_id)
		var housed := home != null and home.owner_id == State.PLAYER_ID
		if not _age_matches(unit.age_years, age_group):
			continue
		if role != &"all" and unit.profession_id != role:
			continue
		if (housing == &"housed" and not housed) or (housing == &"homeless" and housed):
			continue
		if skill != &"all" and (State.Skills.definition(skill) == null or unit.skill_level(skill) < clampi(minimum_level, 0, 100)):
			continue
		var levels: Dictionary[StringName, int] = {}
		for skill_id in unit.skill_xp:
			var level := unit.skill_level(skill_id)
			if level > 0:
				levels[skill_id] = level
		rows.append({"id": id, "name": unit.character_name, "role": unit.profession_id, "female": unit.is_female,
			"home": unit.home_id if housed else 0, "skills": levels, "age": unit.age_years, "display_name": unit.display_name()})
	return rows


static func _age_matches(age: int, group: StringName) -> bool:
	match group:
		&"all": return true
		&"under18": return age < 18
		&"18_25": return age >= 18 and age <= 25
		&"26_35": return age >= 26 and age <= 35
		&"36_50": return age >= 36 and age <= 50
		&"51_plus": return age >= 51
	return false


func catalog(category: StringName = &"all") -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for id: StringName in Buildings.DEFINITIONS:
		var use: StringName = CATEGORIES.get(id, &"other")
		if category != &"all" and category != use:
			continue
		var definition: Buildings.Definition = Buildings.DEFINITIONS[id]
		rows.append({"id": id, "category": use, "name": definition.name_key,
			"cost": definition.construction_cost.duplicate()})
	return rows


func _player_inventories() -> Dictionary:
	var ids := {}
	var world := session.world
	if world.warehouse_id:
		ids[world.warehouse_id] = true
	for sites: Dictionary in [world.buildings, world.salvage_sites]:
		for site: State.BuildingState in sites.values():
			if site.owner_id != State.PLAYER_ID:
				continue
			for id: int in [site.input_inventory_id, site.output_inventory_id, site.saved_input, site.saved_output]:
				if id and world.inventory(id) != null:
					ids[id] = true
	for id in world.character_ids():
		var unit := world.character(id)
		if unit.owner_id == State.PLAYER_ID and unit.inventory_id:
			ids[unit.inventory_id] = true
	return ids


func goods() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var totals := {}
	var world := session.world
	# Physical stacks only: a reservation is not a second copy of an item.
	# Loaded deliveries already reside in a backpack; never add JobState.amount.
	for id: int in _player_inventories():
		var store := world.inventory(id)
		if store == null:
			continue
		for item in store.stacks:
			totals[item] = int(totals.get(item, 0)) + store.stacks[item]
	for id in world.character_ids():
		var unit := world.character(id)
		if unit.owner_id == State.PLAYER_ID:
			for item: StringName in unit.equipment.values():
				totals[item] = int(totals.get(item, 0)) + 1
	for item: Inventory.Item in Inventory.ITEMS:
		rows.append({"id": item.id, "category": item.category, "amount": int(totals.get(item.id, 0))})
	return rows


func _store_row(id: int, site_id: int, kind: StringName) -> Dictionary:
	var store := session.world.inventory(id)
	if store == null:
		return {}
	return {"id": id, "site": site_id, "kind": kind, "used": store.used_capacity,
		"capacity": store.capacity, "reserved": store.reserved_in_capacity,
		"fill": 100.0 * store.used_capacity / store.capacity if store.capacity > 0 else -1.0,
		"stocks": store.stacks.duplicate()}


func stores() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var depot := _store_row(session.world.warehouse_id, 0, &"depot")
	if not depot.is_empty():
		rows.append(depot)
	var ids := session.world.buildings.keys()
	ids.sort()
	for id in ids:
		var site: State.BuildingState = session.world.buildings[id]
		if site.owner_id != State.PLAYER_ID or site.def_id not in [&"warehouse", &"granary"]:
			continue
		if site.stage != &"operational" and not site.saved_input:
			continue
		var row := _store_row(site.saved_input if site.saved_input else site.input_inventory_id, id, site.def_id)
		if not row.is_empty():
			rows.append(row)
	return rows


func _is_producer(kind: StringName) -> bool:
	for recipe: Production.Recipe in Production.RECIPES.values():
		if recipe.building_tags.has(kind):
			return true
	return false


func production_status(site: State.BuildingState) -> Array[StringName]:
	var statuses: Array[StringName] = []
	if site.stage != &"operational":
		statuses.append(&"upgrading" if site.saved_input else &"construction")
		return statuses
	var recipe := session.production.recipe_for(site.id)
	if recipe == null:
		return [&"no_recipe"]
	if site.production_paused:
		return [&"production_paused"]
	var cycle: State.JobState = session.world.jobs.get(site.cycle_id)
	if cycle != null:
		# Its own reservations must not be interpreted as missing ingredients.
		return [&"working" if cycle.phase == &"working" else &"approaching"]
	var assigned: Dictionary = session.world.assigned_workers.get(site.id, {})
	var qualified := false
	for id: int in assigned:
		var worker := session.world.character(id)
		if worker != null and worker.alive and worker.owner_id == site.owner_id \
				and worker.assignment == site.id and recipe.accepts(worker.profession_id):
			qualified = true
			break
	if not qualified:
		statuses.append(&"no_worker")
	# The production service owns the blocking rules and their priority.
	var reason := session.production.readiness(site, recipe)
	if reason != &"accepted":
		statuses.append(reason)
	elif qualified:
		statuses.append(&"waiting")
	return statuses


func production() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var ids := session.world.buildings.keys()
	ids.sort()
	for id in ids:
		var site: State.BuildingState = session.world.buildings[id]
		if site.owner_id != State.PLAYER_ID or not _is_producer(site.def_id):
			continue
		var input := _store_row(site.saved_input if site.saved_input else site.input_inventory_id, id, site.def_id)
		var output := _store_row(site.saved_output if site.saved_output else site.output_inventory_id, id, site.def_id)
		rows.append({"id": id, "kind": site.def_id, "input": input, "output": output,
			"statuses": production_status(site)})
	return rows
