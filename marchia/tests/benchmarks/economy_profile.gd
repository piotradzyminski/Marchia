extends SceneTree

# M3-12: early CPU profile of the existing economy. No UI, no rendering.
const Session := preload("res://scripts/core/game_session.gd")
const StorageTests := preload("res://tests/storage_tests.gd")
const RESIDENTS_PER_DISTRICT := 10
const DISTRICTS_PER_ROW := 5
const DISTRICT_SIZE := 14
const WARMUP_TICKS := 900
const SAMPLE_TICKS := 3600
const SEED := 42

var _session: Session
var _delivered := 0
var _delivery_units := 0
var _assignments_rejected := 0


func _initialize() -> void:
	_run.call_deferred()


func _open_site(kind: StringName, cell: Vector2i) -> int:
	if _session.buildings.commit(kind, cell, 0) != &"accepted":
		push_error("Cannot create fixture building %s at %s" % [kind, cell])
		return 0
	var id: int = _session.world.buildings.keys().back()
	var site := _session.world.buildings[id]
	# Only the initial benchmark fixture bypasses construction, as in food_chain_tests.
	# All subsequent work, inputs, outputs and deliveries are normal simulation.
	site.stage = &"operational"
	_session.buildings.completed.emit(id)
	if kind != &"granary" and _session.production.recipe_for(id) == null:
		push_error("Fixture production configuration failed: %s" % kind)
		return 0
	return id


func _origin(index: int) -> Vector2i:
	return Vector2i(index % DISTRICTS_PER_ROW, floori(float(index) / DISTRICTS_PER_ROW)) * DISTRICT_SIZE


func _setup(count: int) -> bool:
	var districts := floori(float(count) / RESIDENTS_PER_DISTRICT)
	var rows := ceili(float(districts) / DISTRICTS_PER_ROW)
	_session = Session.new()
	_session.map_bounds = Rect2i(0, 0, DISTRICTS_PER_ROW * DISTRICT_SIZE, rows * DISTRICT_SIZE)
	_session.starting_depot = Vector2(0.5, 0.5)
	_session.starting_planks = 0
	_session.depot_capacity = 500
	var positions := PackedVector2Array()
	for district in districts:
		var origin := _origin(district)
		for worker in RESIDENTS_PER_DISTRICT:
			positions.append(Vector2(origin + Vector2i(2 + worker, 11)) + Vector2.ONE * 0.5)
	_session.initial_positions = positions
	_session.new_game()
	var world := _session.world
	var ids := world.character_ids()
	ids.sort()
	if ids.size() != count or not world.warehouse_id:
		return false
	_session.runner.command_processed.connect(_command_processed)
	_session.runner.jobs.logistics.delivered.connect(_on_delivery)
	for district in districts:
		var origin := _origin(district)
		var field_a := _open_site(&"field", origin + Vector2i(2, 2))
		var mill := _open_site(&"mill", origin + Vector2i(6, 2))
		var bakery := _open_site(&"bakery", origin + Vector2i(10, 2))
		var well := _open_site(&"well", origin + Vector2i(2, 6))
		var granary := _open_site(&"granary", origin + Vector2i(6, 6))
		var field_b := _open_site(&"field", origin + Vector2i(10, 6))
		var targets: Array[int] = [field_a, field_b, mill, bakery, well, mill, bakery, granary, granary, field_a]
		var roles: Array[StringName] = [&"farmer", &"farmer", &"miller", &"baker", &"carrier", &"carrier", &"carrier", &"carrier", &"carrier", &"carrier"]
		for worker in RESIDENTS_PER_DISTRICT:
			if not targets[worker] or _session.runner.submit_assignment(ids[district * RESIDENTS_PER_DISTRICT + worker], roles[worker], targets[worker]) != &"accepted":
				return false
	return true


func _command_processed(_sequence: int, result: StringName) -> void:
	if result != &"accepted":
		_assignments_rejected += 1


func _on_delivery(_job_id: int, _destination_id: int, _item_id: StringName, amount: int) -> void:
	_delivered += 1
	_delivery_units += amount


func _produced(item: StringName) -> int:
	var reasons: Dictionary = _session.world.stock_ledger.get(item, {})
	return reasons.get(&"production", 0)


func _quantile(values: PackedInt64Array, fraction: float) -> int:
	return values[clampi(ceili(values.size() * fraction) - 1, 0, values.size() - 1)]


func _finish(code: int) -> void:
	if is_instance_valid(_session):
		_session.free()
	quit(code)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or args[0] not in ["50", "200"]:
		push_error("Usage: --script res://tests/benchmarks/economy_profile.gd -- 50|200")
		_finish(2)
		return
	seed(SEED)
	var count := int(args[0])
	if not _setup(count):
		push_error("Economy fixture failed.")
		_finish(1)
		return
	var world := _session.world
	var runner := _session.runner
	var nav := _session.navigation
	var ids := world.character_ids()
	print("M3-12 economy profile | Godot=%s | OS=%s | CPU=%s | threads=%d | seed=%d" % [Engine.get_version_info().get("string", "unknown"), OS.get_name(), OS.get_processor_name(), OS.get_processor_count(), SEED])
	print("residents=%d buildings=%d warmup_ticks=%d sample_ticks=%d mode=headless_fixed_step" % [count, world.buildings.size(), WARMUP_TICKS, SAMPLE_TICKS])
	for tick in WARMUP_TICKS:
		runner.step()
		if tick == 0:
			for id in ids:
				if not world.character(id).assignment:
					push_error("Resident %d has no workplace." % id)
					_finish(1)
					return
		if tick % 120 == 0 and not StorageTests._balanced(_session):
			push_error("Inventory invariant violated during warmup at tick %d" % world.tick)
			_finish(1)
			return
	if _assignments_rejected or not StorageTests._balanced(_session):
		push_error("Assignment rejection or unbalanced initial measurement state.")
		_finish(1)
		return
	var start_grain := _produced(&"grain")
	var start_flour := _produced(&"flour")
	var start_bread := _produced(&"bread")
	_delivered = 0
	_delivery_units = 0
	var times := PackedInt64Array()
	var queues := PackedInt64Array()
	var moving_samples := 0
	var active_samples := 0
	var peak_moving := 0
	var blocked_samples := 0
	var sample_count := 0
	for tick in SAMPLE_TICKS:
		var started := Time.get_ticks_usec()
		runner.step()
		times.append(Time.get_ticks_usec() - started)
		queues.append(nav.pending_count())
		# Sample after work; metric collection and invariant checks are outside step timing.
		if tick % 6 == 0:
			var moving := 0
			for id in ids:
				var unit := world.character(id)
				if unit.position_xz != unit.previous_xz:
					moving += 1
				if unit.active_job_id:
					active_samples += 1
				if unit.movement_status == &"blocked" or unit.movement_status == &"no_path":
					blocked_samples += 1
			moving_samples += moving
			peak_moving = maxi(peak_moving, moving)
			sample_count += 1
		if tick % 120 == 0 and not StorageTests._balanced(_session):
			push_error("Inventory invariant violated at tick %d" % world.tick)
			_finish(1)
			return
	if not StorageTests._balanced(_session):
		push_error("Inventory invariant violated at measurement end.")
		_finish(1)
		return
	times.sort()
	queues.sort()
	for q: float in [0.50, 0.95, 0.99, 1.0]:
		print("q=%.2f step_us=%d pending_paths=%d" % [q, _quantile(times, q), _quantile(queues, q)])
	var observations := count * sample_count
	var grain := _produced(&"grain") - start_grain
	var flour := _produced(&"flour") - start_flour
	var bread := _produced(&"bread") - start_bread
	print("moving_avg_pct=%.2f moving_peak_pct=%.2f active_job_pct=%.2f blocked_sample_pct=%.2f" % [100.0 * moving_samples / observations, 100.0 * peak_moving / count, 100.0 * active_samples / observations, 100.0 * blocked_samples / observations])
	print("production_grain=%d production_flour=%d production_bread=%d deliveries=%d delivered_units=%d" % [grain, flour, bread, _delivered, _delivery_units])
	print("inventory_balance=PASS assignment_rejections=%d observed_ticks=%d" % [_assignments_rejected, times.size()])
	if moving_samples == 0 or active_samples == 0 or grain <= 0 or flour <= 0 or bread <= 0 or _delivered <= 0:
		push_error("Non-representative profile: no movement, work, full food chain or completed delivery in measurement window.")
		_finish(1)
		return
	print("M3-12 PROFILE: PASS (functional workload and balance only; not A13)")
	_finish(0)
