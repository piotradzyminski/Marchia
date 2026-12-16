class_name WorldState
extends RefCounted

signal character_removing(id: int)

const Order := preload("res://scripts/core/command.gd")
const PLAYER_ID := 1
const RESIDENT := preload("res://resources/characters/resident.tres")
const Skills := preload("res://scripts/content/skill_catalog.gd")

class ResourceNodeState:
	var id: int
	var kind: StringName
	var remaining: int
	var reserved_by := 0
	# Fixed map sector occupied by this finite natural deposit.
	var min_cell := Vector2i(-1, -1)
	var max_cell := Vector2i(-1, -1)
	var center_cell := Vector2i(-1, -1)


class BuildingState:
	var recipe_id: StringName
	var pending_recipe_id: StringName
	var recipe_stock_targets: Dictionary[StringName, int] = {}
	var resource_id := 0
	var cycle_id := 0
	var id: int
	var owner_id: int
	var def_id: StringName
	var cell: Vector2i
	var rotation: int
	var cells: Array[Vector2i] = []
	var entrances: Array[Vector2i] = []

	func access_cell() -> Vector2i:
		return cells[0] if def_id == &"field" else entrances[0]

	var stage: StringName = &"waiting_materials"
	var level := 1
	var saved_input := 0
	var saved_output := 0
	var original_staff: Dictionary = {}
	var work_done := 0
	var input_inventory_id: int
	var output_inventory_id := 0
	var warehouse_id := 0
	var input_targets: Dictionary[StringName, int] = {}
	var priority := 0
	var production_paused := false
	var stock_target := 0 # Zero means continuous production.

class SquadState:
	var id: int
	var owner_id: int
	var leader_id: int
	var member_ids := PackedInt64Array()
	var formation_id: StringName
	var front_ids := PackedInt64Array()
	var stationary_ticks := 0
	var speed_factor := 1.0
	var anchor_xz := Vector2.ZERO
	var facing := Vector2.ZERO
	var slot_assignments: Dictionary[int, Vector2] = {}
	var cohesion := 0.0
	var formed := false
	var formation_state: StringName = &"forming"
	var march_sequence := 0
	var march_goal := Vector2.ZERO
	var revision := 0


class InventoryState:
	var id: int
	var owner_id: int
	var capacity: int
	var allowed_goods: Array[StringName] = []
	# A policy is per commodity and per real storage inventory.
	var good_policies: Dictionary[StringName, StringName] = {}
	var good_targets: Dictionary[StringName, int] = {}
	var item_limits: Dictionary[StringName, int] = {}
	var allowed_categories: Array[StringName] = []
	var used_capacity := 0
	var reserved_in_capacity := 0
	var reserved_in: Dictionary[StringName, int] = {}
	var reserved_out: Dictionary[StringName, int] = {}
	var stacks: Dictionary[StringName, int] = {}


class ReservationState:
	var id: int
	var job_id: int
	var inventory_id: int
	var inbound: bool
	var item_id: StringName
	var amount: int
	var capacity_units: int
	var created_tick: int


class ReservationBundle:
	var entries: Array[ReservationState] = []


class JobState:
	var recipe_id: StringName
	var resource_id := 0
	var id: int
	var pickup_cell: Vector2i
	var access_point := Vector2.INF
	var requested_by := 0
	var source_id: int
	var buffer_id: int
	var item_id: StringName
	var amount := 0
	var loaded := false
	var delivery_failure: StringName
	var return_attempts := 0
	var kind: StringName
	var owner_id: int
	var destination_id: int
	var assisted_job := 0
	var supply_site := 0
	var work_cell := Vector2i(-1, -1)
	var station: Vector2i
	var priority: int
	var created_tick: int
	var worker_id := 0
	var phase: StringName = &"pending"
	var failure_reason: StringName
	var duration_ticks: int
	var progress := 0
	# Actual effective work credited to each participant of an uncommitted recipe.
	var practice_work: Dictionary[int, int] = {}
	var last_progress_tick: int
	var last_position: Vector2
	var retry_tick := 0
	var failed_attempts := 0
	var blocked_revision := -1


class CharacterState:
	var id: int
	var character_name: String
	var age_years: int = RESIDENT.min_initial_age
	var position_xz: Vector2
	var previous_xz: Vector2
	var facing := Vector2.DOWN
	var movement_status: StringName = &"idle"
	var owner_id: int
	var alive := true
	var is_female := false
	var automatic_site := false
	var waiting_for_site := false
	var home_id := 0
	var food_minutes: int = RESIDENT.meal_minutes
	var thirst_minutes: int = RESIDENT.drink_minutes
	var drink_retry := 0
	var drink_issue: StringName
	var failed_drink_store := 0
	var awake_left: int = RESIDENT.awake_minutes
	var need_retry := 0
	var need_issue: StringName
	var failed_store := 0
	var effort_remainder := 0
	# One canonical field per attribute; strength remains the existing STR source.
	var strength: int = RESIDENT.strength
	var dexterity: int = RESIDENT.dexterity
	var constitution: int = RESIDENT.constitution
	var perception: int = RESIDENT.perception
	var intelligence: int = RESIDENT.intelligence
	var charisma: int = RESIDENT.charisma
	var willpower: int = RESIDENT.willpower
	var agility: int = RESIDENT.agility
	var health: int = RESIDENT.max_health_for(RESIDENT.constitution):
		get:
			return clampi(health, 0, max_health()) if alive else 0
		set(value):
			health = clampi(value, 0, max_health()) if alive else 0
			if health == 0:
				alive = false
	# Canonical, sparse earned XP in hundredths. Missing skill = level 0.
	var skill_xp: Dictionary[StringName, int] = {}
	var skill_xp_remainder: Dictionary[StringName, int] = {}
	var work_rate_remainders: Dictionary[StringName, int] = {}
	var general_xp := 0 # Separate RPG axis; no level/rewards yet.
	var profession_id: StringName
	var previous_profession_id: StringName
	var assignment := 0
	var active_job_id := 0
	var recovery_job_id := 0
	var resume_work_tick := 0
	var idle_reason: StringName = &"unassigned"
	var inventory_id := 0
	var squad_id := 0
	var equipment: Dictionary[StringName, StringName] = {}
	var order_queue: Array[Order] = []

	func display_name() -> String:
		return "%s, %d %s" % [character_name, age_years, "♀" if is_female else "♂"]

	func allows_role(role: StringName) -> bool:
		return not is_female or role in [&"", &"carrier", &"farmer", &"baker"]

	func supplies_home() -> bool:
		return is_female and not profession_id and not assignment and home_id != 0 and not squad_id

	func cargo_limit() -> int:
		@warning_ignore("integer_division")
		return maxi(0, strength / 4)

	func max_health() -> int:
		return RESIDENT.max_health_for(constitution)

	func movement_multiplier() -> float:
		return RESIDENT.movement_multiplier(agility)

	func manual_work_multiplier(weight: float) -> float:
		return RESIDENT.manual_work_multiplier(dexterity, weight)

	func skill_level(skill_id: StringName) -> int:
		return Skills.level(skill_id, skill_xp.get(skill_id, 0))

	func skill_experience(skill_id: StringName) -> int:
		return skill_xp.get(skill_id, 0) if Skills.definition(skill_id) != null else 0

	func attributes() -> Dictionary[StringName, int]:
		return {&"STR": strength, &"DEX": dexterity, &"CON": constitution, &"PER": perception,
			&"INT": intelligence, &"CHA": charisma, &"WIL": willpower, &"AGI": agility}

	func _init(entity_id: int, position: Vector2, owner: int, female := false, given_name := "") -> void:
		id = entity_id
		position_xz = position
		previous_xz = position
		owner_id = owner
		is_female = female
		age_years = RESIDENT.age_for(id)
		character_name = given_name if not given_name.is_empty() else RESIDENT.name_for(id, is_female)


var tick := 0
var next_sequence := 1
var pending_commands: Array[Order] = []
var resource_nodes: Dictionary[int, ResourceNodeState] = {}
var buildings: Dictionary[int, BuildingState] = {}
var salvage_sites: Dictionary[int, BuildingState] = {}
var jobs: Dictionary[int, JobState] = {}
var assigned_workers: Dictionary[int, Dictionary] = {}
var warehouse_id := 0
var forest_id := 0
var deposit_id := 0
var clay_deposit_id := 0
var stone_deposit_id := 0
# Lazy regional deposits keep old character/building ID allocation unchanged.
var local_deposit_quotas: Dictionary[StringName, Dictionary] = {}
var deposit_map_size := Vector2i.ZERO
var recovery_points: Dictionary[int, Vector2] = {}
var warehouse_access: Vector2i
var reservations: Dictionary[int, ReservationBundle] = {}
# Signed totals by item and reason, independent of the physical stacks.
var stock_ledger: Dictionary[StringName, Dictionary] = {}
var _next_id: int = 1
var _characters: Dictionary[int, CharacterState] = {}
var _inventories: Dictionary[int, InventoryState] = {}
var _squads: Dictionary[int, SquadState] = {}


func _allocate_id() -> int:
	if _next_id == 9223372036854775807:
		return 0
	var id := _next_id
	_next_id += 1
	return id


func attach_backpack(character_id: int, capacity: int) -> InventoryState:
	var unit := character(character_id)
	if unit == null or not unit.alive or unit.inventory_id != 0 or capacity <= 0:
		return null
	var pack := _create_inventory(capacity)
	if pack == null:
		return null
	pack.owner_id = character_id
	unit.inventory_id = pack.id
	return pack


func _create_inventory(capacity: int) -> InventoryState:
	var pack := InventoryState.new()
	pack.id = _allocate_id()
	if pack.id == 0:
		return null
	pack.owner_id = pack.id
	pack.capacity = capacity
	_inventories[pack.id] = pack
	return pack


func discard_empty_buffer(id: int, owner: int) -> void:
	var buffer := inventory(id)
	if buffer != null and buffer.owner_id == owner and buffer.stacks.is_empty() and buffer.reserved_in.is_empty() and buffer.reserved_out.is_empty():
		_inventories.erase(id)


func inventory_ids() -> Array[int]:
	return _inventories.keys()


func inventory(id: int) -> InventoryState:
	return _inventories.get(id)


func squad(id: int) -> SquadState:
	return _squads.get(id)


func squad_ids() -> Array[int]:
	return _squads.keys()


func _register_squad(owner_id: int) -> SquadState:
	var group := SquadState.new()
	group.id = _allocate_id()
	if group.id == 0:
		return null
	group.owner_id = owner_id
	_squads[group.id] = group
	return group


func _detach_member(id: int) -> void:
	var unit := character(id)
	var group := squad(unit.squad_id)
	if group == null:
		return
	group.member_ids.remove_at(group.member_ids.find(id))
	group.slot_assignments.erase(id)
	group.front_ids.clear()
	group.stationary_ticks = 0
	group.march_sequence = 0
	unit.squad_id = 0
	group.revision += 1
	if group.member_ids.is_empty():
		_squads.erase(group.id)
	elif group.leader_id == id:
		group.leader_id = group.member_ids[0]


func create_character(position_xz: Vector2, owner_id: int = PLAYER_ID, female := false, given_name := "") -> int:
	if owner_id <= 0 or not position_xz.is_finite():
		return 0
	var clean_name := given_name.strip_edges()
	if not given_name.is_empty() and not RESIDENT.valid_name(clean_name):
		return 0
	var id := _allocate_id()
	if id == 0:
		return 0
	_characters[id] = CharacterState.new(id, position_xz, owner_id, female, clean_name)
	return id


func remove_character(id: int) -> bool:
	var unit := character(id)
	if unit == null or not unit.equipment.is_empty():
		return false
	# Until recovery is implemented, removal must never discard physical stock.
	if unit.inventory_id != 0:
		var pack := inventory(unit.inventory_id)
		if not pack.stacks.is_empty() or pack.reserved_in_capacity != 0:
			return false
		_inventories.erase(unit.inventory_id)
	character_removing.emit(id)
	_detach_member(id)
	return _characters.erase(id)


func character(id: int) -> CharacterState:
	return _characters.get(id)


func character_ids() -> Array[int]:
	return _characters.keys()
