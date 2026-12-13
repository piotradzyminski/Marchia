class_name JobSystem
extends RefCounted

const State := preload("res://scripts/core/world_state.gd")
const Order := preload("res://scripts/core/command.gd")
const Motion := preload("res://scripts/navigation/movement_system.gd")
const Nav := preload("res://scripts/navigation/navigation_service.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Profession := preload("res://scripts/content/profession_def.gd")
const Production := preload("res://scripts/production/production_system.gd")
const Buildings := preload("res://scripts/buildings/building_system.gd")
const Logistics := preload("res://scripts/jobs/logistics_system.gd")

const PROFESSIONS := {
	&"craftsman": preload("res://resources/professions/craftsman.tres"),
	&"farmer": preload("res://resources/professions/farmer.tres"),
	&"miller": preload("res://resources/professions/miller.tres"),
	&"baker": preload("res://resources/professions/baker.tres"),
	&"woodcutter": preload("res://resources/professions/woodcutter.tres"),
	&"builder": preload("res://resources/professions/builder.tres"),
	&"carrier": preload("res://resources/professions/carrier.tres"),
}
const SEARCH_LIMIT := 32
const PLAN_INTERVAL := 6
const WORK_INTERVAL := 3
const STALL_TICKS := 150
const RETRY_TICKS := 90
const MAX_ATTEMPTS := 3

var _world: State
var _nav: Nav
var _movement: Motion
var _inventory: Inventory
var _pending: Dictionary[StringName, Array] = {}
var _by_station: Dictionary[Vector2i, int] = {}
var _active: Dictionary[int, State.JobState] = {}
var _delayed: Dictionary[int, State.JobState] = {}
var logistics: Logistics
var production: Production
var buildings: Buildings
var _deliveries: Dictionary[int, Dictionary] = {}
var _recovering: Dictionary[int, State.JobState] = {}


func _init(world: State, nav: Nav, movement: Motion, inventory: Inventory) -> void:
	_world = world
	_nav = nav
	_movement = movement
	_inventory = inventory
	logistics = Logistics.new(world, inventory, nav)
	_world.character_removing.connect(_removing)


func _station(kind: StringName, destination: int) -> Vector2i:
	if kind == &"produce" and production != null and production.recipe_for(destination) != null:
		return _world.buildings[destination].entrances[0]
	if kind == &"delivery":
		return logistics.station(destination)
	if kind == &"depot_check" and destination == _world.warehouse_id and _world.inventory(destination) != null:
		return _world.warehouse_access
	var site: State.BuildingState = _world.buildings.get(destination)
	if kind == &"construct" and site != null and site.owner_id == State.PLAYER_ID \
			and site.stage in [&"waiting_materials", &"constructing"] and not site.entrances.is_empty():
		return site.entrances[0]
	if kind == &"site_check" and site != null and site.owner_id == State.PLAYER_ID \
			and site.stage == &"waiting_materials" and not site.entrances.is_empty():
		return site.entrances[0]
	return Vector2i(-1, -1)


func validate_assignment(profession: StringName, destination: int) -> StringName:
	if profession == &"" and destination == 0:
		return &"accepted"
	var definition: Profession = PROFESSIONS.get(profession)
	if definition == null or not definition.is_valid():
		return &"invalid_profession"
	if destination == 0:
		return &"accepted"
	for kind in definition.job_tags:
		if kind == &"produce":
			var recipe := production.recipe_for(destination) if production != null else null
			if recipe == null or not recipe.accepts(profession):
				continue
		if kind == &"delivery":
			if profession != &"carrier":
				continue
			var site: State.BuildingState = _world.buildings.get(destination)
			if site != null and site.stage == &"operational" and site.input_targets.is_empty():
				continue
		if _nav.contains_cell(_station(kind, destination)):
			return &"accepted"
	return &"invalid_target"


func assign(unit: State.CharacterState, profession: StringName, destination: int, check_only := false) -> void:
	if unit.profession_id == profession and unit.assignment == destination:
		if not check_only and profession == &"builder" and destination:
			var check := at_station(&"site_check", destination)
			if check != null and check.requested_by == unit.id:
				cancel(check.id, &"reassigned")
		return
	# A requested check belongs to this assignee. Releasing it must not block a delivery.
	if unit.assignment and PROFESSIONS.has(unit.profession_id):
		var previous: Profession = PROFESSIONS[unit.profession_id]
		var old := at_station(previous.job_tags[0], unit.assignment)
		if old != null and old.requested_by == unit.id and old.worker_id in [0, unit.id]:
			cancel(old.id, &"reassigned")
	interrupt(unit, &"reassigned")
	if unit.profession_id != profession:
		unit.previous_profession_id = unit.profession_id
		unit.profession_id = profession
	_detach(unit)
	unit.assignment = destination
	if destination != 0:
		var members: Dictionary = _world.assigned_workers.get_or_add(destination, {})
		members[unit.id] = profession
	if profession == &"carrier" and unit.inventory_id == 0:
		_inventory.initialize_backpack(unit.id, State.RESIDENT.backpack_capacity, {})
	unit.idle_reason = &"unassigned" if profession == &"" else &"no_job"


# Jobs here only occupy a workstation. They never deliver goods or advance a building.
func request_check(profession: StringName, destination: int, requester: int) -> bool:
	if destination == 0 or validate_assignment(profession, destination) != &"accepted":
		return false
	var definition: Profession = PROFESSIONS[profession]
	var kind := definition.job_tags[0]
	if kind not in [&"site_check", &"depot_check"]:
		return false
	var existing := at_station(kind, destination)
	if existing != null:
		return existing.destination_id == destination and existing.kind == kind
	var id := post(kind, destination, 150)
	if id == 0:
		return false
	_world.jobs[id].requested_by = requester
	return true


func at_station(kind: StringName, destination: int) -> State.JobState:
	if kind == &"delivery":
		var first: State.JobState
		for delivery: State.JobState in _deliveries.get(destination, {}).values():
			if delivery.phase == &"pending":
				return delivery
			if first == null:
				first = delivery
		return first
	var id: int = _by_station.get(_station(kind, destination), 0)
	return _world.jobs.get(id)


func post(kind: StringName, destination: int, duration_ticks: int, priority: int = 0, item: StringName = &"") -> int:
	var cell := _station(kind, destination)
	if not _nav.contains_cell(cell) or duration_ticks <= 0 or _by_station.has(cell):
		return 0
	if kind == &"construct" and _world.buildings[destination].stage != &"constructing":
		return 0
	if kind == &"delivery" and destination != _world.warehouse_id and not logistics.is_well(destination) \
			and logistics.shortage(_world.buildings.get(destination), item) == 0:
		return 0
	var job := State.JobState.new()
	job.id = _world._allocate_id()
	if job.id == 0:
		return 0
	job.kind = kind
	job.item_id = item
	job.owner_id = State.PLAYER_ID
	job.destination_id = destination
	job.station = cell
	job.duration_ticks = duration_ticks
	job.priority = priority
	job.created_tick = _world.tick
	_world.jobs[job.id] = job
	if kind == &"delivery":
		var trips: Dictionary = _deliveries.get_or_add(destination, {})
		trips[job.id] = job
	else:
		_by_station[cell] = job.id
	_enqueue(job)
	return job.id


func _earlier(a: State.JobState, b: State.JobState) -> bool:
	if a.priority != b.priority:
		return a.priority > b.priority
	if a.created_tick != b.created_tick:
		return a.created_tick < b.created_tick
	return a.id < b.id


func _enqueue(job: State.JobState) -> void:
	job.phase = &"pending"
	var queue: Array = _pending.get_or_add(job.kind, [])
	queue.insert(queue.bsearch_custom(job, _earlier), job)


func configure_production(site: State.BuildingState, paused: bool, priority: int) -> void:
	var cycle := at_station(&"produce", site.id)
	if cycle != null and cycle.kind == &"produce" and cycle.destination_id == site.id:
		if cycle.phase == &"working" and site.production_paused and not paused:
			cycle.last_progress_tick = _world.tick
		cycle.priority = priority
		if cycle.phase == &"pending":
			_pending[cycle.kind].sort_custom(_earlier)
	for delivery: State.JobState in _deliveries.get(site.id, {}).values():
		delivery.priority = priority
	if _deliveries.has(site.id) and _pending.has(&"delivery"):
		_pending[&"delivery"].sort_custom(_earlier)
	site.production_paused = paused
	site.priority = priority


func _pick(unit: State.CharacterState, definition: Profession) -> State.JobState:
	var best: State.JobState
	var distance := INF
	var budget := SEARCH_LIMIT
	for kind in definition.job_tags:
		if kind in [&"construct", &"produce"] and unit.assignment == 0:
			continue
		if kind == &"delivery" and not logistics.can_serve(unit, unit.assignment):
			continue
		var queue: Array = _pending.get(kind, [])
		if unit.assignment != 0:
			if kind == &"produce" and unit.profession_id == &"carrier" and not logistics.is_well(unit.assignment):
				continue
			if kind == &"produce" and _world.buildings.has(unit.assignment) and _world.buildings[unit.assignment].production_paused:
				continue
			var assigned := at_station(kind, unit.assignment)
			if assigned != null and assigned.phase == &"pending" and assigned.destination_id == unit.assignment \
					and assigned.kind == kind and assigned.requested_by in [0, unit.id]:
				return assigned
			continue
		for job: State.JobState in queue:
			if job.requested_by not in [0, unit.id]:
				continue
			if budget <= 0:
				break
			budget -= 1
			if best != null and (job.priority < best.priority or (job.priority == best.priority and job.created_tick > best.created_tick)):
				break
			var cost := unit.position_xz.distance_squared_to(_nav.cell_to_world(job.station))
			if best == null or job.priority > best.priority or job.created_tick < best.created_tick \
					or cost < distance or (cost == distance and job.id < best.id):
				best = job
				distance = cost
	return best


func _sync_site_jobs(unit: State.CharacterState) -> void:
	if _by_station.has(logistics.station(unit.assignment)):
		return
	var site: State.BuildingState = _world.buildings.get(unit.assignment)
	var drawing := unit.profession_id == &"carrier" and logistics.is_well(unit.assignment)
	if drawing or unit.profession_id in [&"woodcutter", &"craftsman", &"farmer", &"miller", &"baker"]:
		var recipe := production.recipe_for(unit.assignment)
		if recipe == null or not recipe.accepts(unit.profession_id):
			unit.idle_reason = &"invalid_target"
			return
		var status := production.readiness(site, recipe)
		if status == &"accepted":
			post(&"produce", site.id, production.duration(recipe), site.priority)
			return
		unit.idle_reason = status
		if status != &"no_input" and not drawing:
			return
	if unit.profession_id == &"builder" and buildings != null and site != null:
		if _by_station.has(_station(&"construct", site.id)):
			return
		if buildings.begin_work(site):
			var definition: Buildings.Definition = Buildings.DEFINITIONS[site.def_id]
			var id := post(&"construct", site.id, definition.work_ticks)
			if id:
				_world.jobs[id].progress = site.work_done
			return
	if not logistics.can_serve(unit, unit.assignment):
		return
	if unit.inventory_id == 0:
		_inventory.initialize_backpack(unit.id, State.RESIDENT.backpack_capacity, {})
	for delivery: State.JobState in _deliveries.get(unit.assignment, {}).values():
		if delivery.phase in [&"pending", &"blocked"]:
			return
	var offer := logistics.offer_for(unit)
	if offer != null:
		post(&"delivery", unit.assignment, 1, offer.priority, offer.item_id)


func plan() -> void:
	if _world.tick % PLAN_INTERVAL != 0:
		return
	for job in _delayed.values():
		if _station(job.kind, job.destination_id) != job.station:
			cancel(job.id, &"invalid_target")
			continue
		if job.failure_reason in [&"no_input", &"output_full"]:
			if _world.tick < job.retry_tick:
				continue
			job.failed_attempts = 0
		elif job.blocked_revision != _nav.nav_revision:
			job.failed_attempts = 0
		elif job.failed_attempts >= MAX_ATTEMPTS or _world.tick < job.retry_tick:
			continue
		_delayed.erase(job.id)
		_enqueue(job)
	for id in _world.character_ids():
		var unit := _world.character(id)
		if not unit.alive and unit.assignment != 0:
			_detach(unit)
		if not unit.alive or unit.owner_id != State.PLAYER_ID or unit.active_job_id != 0:
			continue
		if unit.profession_id == &"" and unit.recovery_job_id == 0:
			continue
		if not unit.order_queue.is_empty() or unit.movement_status == &"holding" or _world.tick < unit.resume_work_tick:
			unit.idle_reason = &"direct_order"
			continue
		if unit.recovery_job_id != 0:
			_resume_return(unit)
			continue
		unit.idle_reason = &"no_job"
		if unit.profession_id == &"carrier" or unit.assignment != 0:
			if unit.assignment == 0:
				unit.idle_reason = &"no_assignment"
				continue
			_sync_site_jobs(unit)
		var job := _pick(unit, PROFESSIONS[unit.profession_id])
		if job == null:
			continue
		if _station(job.kind, job.destination_id) != job.station:
			cancel(job.id, &"invalid_target")
			continue
		if job.kind == &"produce" and not production.claim(job, unit):
			cancel(job.id, &"unavailable")
			continue
		if job.kind == &"delivery":
			var result := logistics.claim(job, unit)
			if result != &"accepted":
				unit.idle_reason = result
				if result in [&"no_demand", &"no_eligible_source"]:
					cancel(job.id, result)
				elif result not in [&"carrier_full", &"insufficient_carry_capacity"]:
					_release(job, result, true)
				continue
		_pending[job.kind].erase(job)
		_start_leg(job, unit, &"to_source" if job.kind == &"delivery" else &"moving")


func _goal(job: State.JobState) -> Vector2:
	if job.phase == &"to_source":
		return _nav.cell_to_world(job.pickup_cell)
	var depot := job.phase == &"returning" or (job.kind == &"delivery" and job.buffer_id == _world.warehouse_id)
	return _nav.cell_to_world(_world.warehouse_access if depot else job.station)


func _start_leg(job: State.JobState, unit: State.CharacterState, phase: StringName) -> void:
	job.worker_id = unit.id
	job.access_point = Vector2.INF
	job.last_position = unit.position_xz
	job.last_progress_tick = _world.tick
	job.failure_reason = &""
	job.phase = phase
	unit.active_job_id = job.id
	unit.idle_reason = &""
	_active[job.id] = job
	var order := Order.new(unit.owner_id, &"move", [unit.id], _goal(job))
	order.job_id = job.id
	unit.order_queue.append(order)
	_movement.begin(unit)


func _resume_return(unit: State.CharacterState) -> void:
	var job := _recovering[unit.recovery_job_id]
	if job.blocked_revision != _nav.nav_revision:
		job.return_attempts = 0
	elif job.retry_tick > _world.tick or job.return_attempts >= MAX_ATTEMPTS:
		return
	var result := _inventory.reserve_return(job.id, _world.warehouse_id)
	if result != &"accepted":
		job.failure_reason = &"return_full"
		job.retry_tick = _world.tick + RETRY_TICKS
		job.blocked_revision = _nav.nav_revision
		return
	_recovering.erase(job.id)
	unit.recovery_job_id = 0
	_start_leg(job, unit, &"returning")


func work() -> void:
	for job in _recovering.values():
		var carrier := _world.character(job.worker_id)
		if carrier == null or not carrier.alive or carrier.owner_id != job.owner_id:
			_release(job, &"worker_lost", false, &"cancelled")
	for job in _active.values():
		var unit := _world.character(job.worker_id)
		if unit == null or not unit.alive or unit.owner_id != job.owner_id:
			_release(job, &"worker_lost")
			continue
		if _world.tick % WORK_INTERVAL != 0:
			continue
		if job.kind == &"produce" and not production.valid(job, unit):
			cancel(job.id, &"invalid_target")
			continue
		if job.kind == &"delivery" and job.phase != &"returning":
			if not logistics.valid_target(job) or (not job.loaded and not logistics.can_serve(unit, job.destination_id)):
				cancel(job.id, &"invalid_target")
				continue
		elif job.phase != &"returning" and _station(job.kind, job.destination_id) != job.station:
			cancel(job.id, &"invalid_target")
			continue
		if job.phase != &"working":
			if job.kind in [&"delivery", &"construct", &"produce"] and not unit.order_queue.is_empty() \
					and unit.order_queue[0].job_id == job.id and _movement.shared_access(unit, _goal(job)):
				job.access_point = unit.position_xz
				_movement.cancel(unit.id)
				unit.order_queue.pop_front()
				unit.movement_status = &"arrived"
			if unit.position_xz != job.last_position:
				job.last_progress_tick = _world.tick
				job.last_position = unit.position_xz
			if _world.tick - job.last_progress_tick >= STALL_TICKS:
				_release(job, &"timeout", true)
			elif unit.order_queue.is_empty():
				if unit.movement_status != &"arrived" or not _at_station(job, unit):
					_release(job, unit.movement_status, true)
				elif job.kind == &"delivery":
					_transfer(job, unit)
				else:
					job.phase = &"working"
					job.failed_attempts = 0
					job.last_progress_tick = _world.tick
			continue
		if not _at_station(job, unit):
			_release(job, &"station_lost", true)
			continue
		if job.kind == &"produce" and _world.buildings[job.destination_id].production_paused:
			continue
		var elapsed := mini(job.duration_ticks - job.progress, _world.tick - job.last_progress_tick)
		if job.kind == &"construct" and not buildings.advance_work(job.destination_id, elapsed):
			cancel(job.id, &"invalid_materials")
			continue
		job.progress += elapsed
		job.last_progress_tick = _world.tick
		if job.progress == job.duration_ticks:
			if job.kind == &"produce" and not production.finish(job, unit):
				cancel(job.id, &"invalid_recipe")
				continue
			_release(job, &"", false, &"complete")
			if job.kind == &"construct":
				close_site(job.destination_id)
			elif job.requested_by == unit.id:
				_detach(unit)


func _transfer(job: State.JobState, unit: State.CharacterState) -> void:
	if job.phase == &"to_source":
		var pickup := logistics.pickup(job, unit)
		if pickup != &"accepted":
			if pickup == &"insufficient_carry_capacity":
				cancel(job.id, pickup)
			else:
				_release(job, pickup, true)
			return
		_start_leg(job, unit, &"to_destination")
		return
	var returning := job.phase == &"returning"
	var result := logistics.unload(job, unit, returning)
	if result != &"accepted":
		_release(job, result, true)
	elif returning and job.delivery_failure != &"" and logistics.valid_target(job):
		_release(job, job.delivery_failure, true)
	elif returning:
		_release(job, &"returned", false, &"cancelled")
	else:
		_release(job, &"", false, &"complete")
		logistics.delivered.emit(job.id, job.destination_id, job.item_id, job.amount)


func _at_station(job: State.JobState, unit: State.CharacterState) -> bool:
	var point := _goal(job)
	if job.access_point.is_finite():
		return unit.position_xz.is_equal_approx(job.access_point) and unit.position_xz.distance_to(point) <= 1.0 \
			and _nav.segment_clear(unit.position_xz, point, Motion.RADIUS)
	return unit.position_xz.distance_to(point) <= 0.001 and _nav.is_walkable(point, Motion.RADIUS)


func close_site(destination: int) -> void:
	var site := _world.buildings[destination]
	var exclusive: State.JobState = _world.jobs.get(_by_station.get(site.entrances[0], 0))
	if exclusive != null and exclusive.destination_id == destination:
		cancel(exclusive.id, &"site_closed")
	for trip: State.JobState in _deliveries.get(destination, {}).values():
		cancel(trip.id, &"site_closed")
	for id: int in _world.assigned_workers.get(destination, {}).keys():
		_detach(_world.character(id))


func _detach(unit: State.CharacterState) -> void:
	var members: Dictionary = _world.assigned_workers.get(unit.assignment, {})
	members.erase(unit.id)
	if members.is_empty():
		_world.assigned_workers.erase(unit.assignment)
	unit.assignment = 0


func _removing(id: int) -> void:
	_detach(_world.character(id))
	interrupt(_world.character(id), &"worker_lost")


func interrupt(unit: State.CharacterState, reason: StringName) -> void:
	if unit.active_job_id != 0:
		_release(_active[unit.active_job_id], reason)


func cancel(id: int, reason: StringName = &"cancelled") -> bool:
	var job: State.JobState = _world.jobs.get(id)
	if job == null or job.phase in [&"complete", &"cancelled", &"recovery", &"returning"]:
		return false
	_release(job, reason, false, &"cancelled")
	return true


func _release(job: State.JobState, reason: StringName, delay := false, terminal: StringName = &"") -> void:
	var unit := _world.character(job.worker_id)
	if unit != null:
		unit.active_job_id = 0
		unit.idle_reason = reason
		if not unit.order_queue.is_empty() and unit.order_queue[0].job_id == job.id:
			_movement.cancel(unit.id)
			unit.order_queue.pop_front()
			unit.movement_status = &"idle"
	_active.erase(job.id)
	_delayed.erase(job.id)
	if job.kind == &"produce":
		production.release(job)
		if terminal != &"complete":
			job.progress = 0
			if not delay:
				terminal = &"cancelled"
	if job.loaded and unit != null and unit.alive and unit.owner_id == job.owner_id:
		_inventory.release_inbound(job.id)
		if job.phase == &"to_destination" and delay:
			job.delivery_failure = reason
		if job.phase == &"returning" and delay:
			job.return_attempts += 1
		job.retry_tick = _world.tick + RETRY_TICKS if job.phase == &"returning" and delay else _world.tick
		job.blocked_revision = _nav.nav_revision
		job.phase = &"recovery"
		job.failure_reason = reason
		unit.recovery_job_id = job.id
		_recovering[job.id] = job
		return
	if _world.reservations.has(job.id):
		_inventory.release_reservations(job.id)
	if job.kind == &"delivery" and reason == &"worker_lost":
		_recovering.erase(job.id)
		if unit != null:
			unit.recovery_job_id = 0
			_inventory.drop_backpack(unit)
		job.loaded = false
		terminal = &"cancelled"
	if job.phase == &"pending":
		_pending[job.kind].erase(job)
	job.worker_id = 0
	job.failure_reason = reason
	if terminal != &"":
		job.phase = terminal
		if job.kind == &"delivery":
			var trips: Dictionary = _deliveries[job.destination_id]
			trips.erase(job.id)
			if trips.is_empty():
				_deliveries.erase(job.destination_id)
		else:
			_by_station.erase(job.station)
	elif delay:
		job.phase = &"blocked"
		job.failed_attempts += 1
		job.blocked_revision = _nav.nav_revision
		job.retry_tick = _world.tick + RETRY_TICKS
		_delayed[job.id] = job
	else:
		_enqueue(job)
