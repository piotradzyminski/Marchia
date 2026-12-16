extends "res://scripts/jobs/logistics_system.gd"
## Marchia M4-02: storage policies and safe clearing of workshops before recipe changes.
## Extends existing physical reservation/transport implementation; no stock teleportation.

const StateV2 := preload("res://scripts/core/world_state.gd")


func can_serve(unit: StateV2.CharacterState, destination: int) -> bool:
	if unit == null:
		return false
	if super.can_serve(unit, destination):
		return true
	# A producer already carrying obsolete INPUT materials may finish that trip
	# even when a carrier has just been assigned to the workshop.
	var site: StateV2.BuildingState = _world.buildings.get(destination)
	var job: StateV2.JobState = _world.jobs.get(unit.active_job_id)
	return site != null and site.pending_recipe_id != &"" and site.stage == &"operational" \
		and unit.alive and unit.owner_id == StateV2.PLAYER_ID and unit.assignment == destination \
		and job != null and job.kind == &"delivery" and job.source_id == site.input_inventory_id \
		and _nav.contains_cell(station(destination))


func _targets(site: StateV2.BuildingState) -> Dictionary:
	# Do not order fresh ingredients for a workshop which has switched its order.
	if site != null and site.stage == &"operational" and site.pending_recipe_id != &"":
		return {}
	return super._targets(site)


func needs_collection(site: StateV2.BuildingState) -> bool:
	if site != null and site.stage == &"operational" and site.pending_recipe_id != &"" and site.cycle_id == 0:
		for store_id: int in [site.input_inventory_id, site.output_inventory_id]:
			var store := _world.inventory(store_id)
			if store != null:
				for item in store.stacks:
					if _inventory.get_available(store_id, item) > 0:
						return true
	return super.needs_collection(site)


func _store_inventory(assignment: int) -> int:
	if assignment == _world.warehouse_id:
		return assignment
	if is_store(assignment):
		return _world.buildings[assignment].input_inventory_id
	return 0


func _store_ids() -> Array[int]:
	var ids: Array[int] = []
	if _world.inventory(_world.warehouse_id) != null:
		ids.append(_world.warehouse_id)
	for site: StateV2.BuildingState in _world.buildings.values():
		if is_store(site.id):
			ids.append(site.input_inventory_id)
	return ids


func _destination(item: StringName, source_id: int) -> int:
	var result := 0
	var best := INF
	var source := _world.inventory(source_id)
	var source_site: StateV2.BuildingState = _world.buildings.get(source.owner_id) if source != null else null
	var origin := source_site.access_cell() if source_site != null else _world.warehouse_access
	for store_id in _store_ids():
		if store_id == source_id or _inventory.space_for(store_id, item) <= 0:
			continue
		var site: StateV2.BuildingState = _world.buildings.get(_world.inventory(store_id).owner_id)
		var dest_cell := site.access_cell() if site != null else _world.warehouse_access
		var distance := origin.distance_squared_to(dest_cell)
		if distance < best:
			best = distance
			result = store_id
	return result


func _make_offer(unit: StateV2.CharacterState, source_id: int, destination_id: int,
		item: StringName, quantity: int, priority: int, source_cell: Vector2i) -> StateV2.JobState:
	if destination_id == 0 or quantity <= 0:
		return null
	var free := free_cargo(unit)
	var amount := mini(quantity, free)
	amount = mini(amount, _inventory.get_available(source_id, item))
	amount = mini(amount, _inventory.space_for(unit.inventory_id, item))
	amount = mini(amount, _inventory.space_for(destination_id, item))
	if amount <= 0:
		return null
	var offer := StateV2.JobState.new()
	offer.destination_id = unit.assignment
	offer.station = station(unit.assignment)
	offer.source_id = source_id
	offer.pickup_cell = source_cell
	offer.buffer_id = destination_id
	offer.item_id = item
	offer.amount = amount
	offer.priority = priority
	return offer


func _cleanup_offer(unit: StateV2.CharacterState, item_filter: StringName) -> StateV2.JobState:
	if unit.profession_id != &"carrier" and unit.assignment == 0:
		return null
	for site: StateV2.BuildingState in _world.buildings.values():
		if site.stage != &"operational" or site.pending_recipe_id == &"" or site.cycle_id:
			continue
		if unit.profession_id != &"carrier" and unit.assignment != site.id:
			continue
		if unit.profession_id == &"carrier" and unit.assignment not in [site.id, _world.warehouse_id] \
				and not is_store(unit.assignment):
			continue
		for source_id: int in [site.output_inventory_id, site.input_inventory_id]:
			var source := _world.inventory(source_id)
			if source == null:
				continue
			for item: StringName in source.stacks:
				if item_filter != &"" and item_filter != item:
					continue
				var destination_id := _destination(item, source_id)
				var offer := _make_offer(unit, source_id, destination_id, item,
					source.stacks[item], site.priority + 2, site.access_cell())
				if offer != null:
					return offer
	return null


func _acquire_offer(unit: StateV2.CharacterState, item_filter: StringName) -> StateV2.JobState:
	var dest := _store_inventory(unit.assignment)
	var target := _world.inventory(dest)
	if target == null:
		return null
	for item: StringName in target.good_policies:
		if target.good_policies[item] != &"acquire" or (item_filter != &"" and item != item_filter):
			continue
		var needed: int = _inventory.policy_target(dest, item) \
			- target.stacks.get(item, 0) - target.reserved_in.get(item, 0)
		if needed <= 0:
			continue
		var best := INF
		var best_offer: StateV2.JobState
		# Intermediate output buffers and other storage facilities are physical sources.
		for site: StateV2.BuildingState in _world.buildings.values():
			if site.stage != &"operational" or site.owner_id != StateV2.PLAYER_ID:
				continue
			var source_id := site.input_inventory_id if is_store(site.id) else site.output_inventory_id
			if source_id <= 0 or source_id == dest:
				continue
			var available := _inventory.get_available(source_id, item)
			if is_store(site.id) and _inventory.policy(source_id, item) == &"acquire":
				available -= _inventory.policy_target(source_id, item)
			if available <= 0:
				continue
			var origin := site.access_cell()
			var distance := origin.distance_squared_to(station(unit.assignment))
			var offer := _make_offer(unit, source_id, dest, item, mini(available, needed), 2, origin)
			if offer != null and distance < best:
				best_offer = offer
				best = distance
		# The starting depot is also a source when acquiring for another warehouse.
		if dest != _world.warehouse_id:
			var avail := _inventory.get_available(_world.warehouse_id, item)
			if _inventory.policy(_world.warehouse_id, item) == &"acquire":
				avail -= _inventory.policy_target(_world.warehouse_id, item)
			var depot_offer := _make_offer(unit, _world.warehouse_id, dest, item,
				mini(avail, needed), 2, _world.warehouse_access)
			if depot_offer != null and _world.warehouse_access.distance_squared_to(station(unit.assignment)) < best:
				best_offer = depot_offer
		if best_offer != null:
			return best_offer
	return null


func _dispose_offer(unit: StateV2.CharacterState, item_filter: StringName) -> StateV2.JobState:
	var source_id := _store_inventory(unit.assignment)
	var source := _world.inventory(source_id)
	if source == null:
		return null
	for item: StringName in source.good_policies:
		if source.good_policies[item] != &"dispose" or (item_filter != &"" and item != item_filter):
			continue
		var excess := _inventory.get_available(source_id, item) - _inventory.policy_target(source_id, item)
		if excess <= 0:
			continue
		var target := _destination(item, source_id)
		var offer := _make_offer(unit, source_id, target, item, excess, 1, station(unit.assignment))
		if offer != null:
			return offer
	return null


func offer_for(unit: StateV2.CharacterState, item_filter: StringName = &"") -> StateV2.JobState:
	if unit == null:
		return null
	if unit.supplies_home():
		return super.offer_for(unit, item_filter)
	if not can_serve(unit, unit.assignment):
		return null
	if unit.inventory_id != 0:
		var cleanup := _cleanup_offer(unit, item_filter)
		if cleanup != null:
			return cleanup
		if unit.profession_id == &"carrier" and (unit.assignment == _world.warehouse_id or is_store(unit.assignment)):
			var acquired := _acquire_offer(unit, item_filter)
			if acquired != null:
				return acquired
			var disposal := _dispose_offer(unit, item_filter)
			if disposal != null:
				return disposal
	return super.offer_for(unit, item_filter)


func valid_target(job: StateV2.JobState) -> bool:
	if super.valid_target(job):
		return true
	# The original logistics contract accepts a producer's OUTPUT buffer as a
	# source. During deferred switching, its INPUT buffer must also be emptied.
	if job.station != station(job.destination_id) or job.loaded:
		return false
	var source := _world.inventory(job.source_id)
	if source == null:
		return false
	var site: StateV2.BuildingState = _world.buildings.get(source.owner_id)
	return site != null and site.pending_recipe_id != &"" and site.cycle_id == 0 \
		and site.stage == &"operational" and site.input_inventory_id == job.source_id \
		and site.access_cell() == job.pickup_cell
