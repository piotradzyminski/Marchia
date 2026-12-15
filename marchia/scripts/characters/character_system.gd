class_name CharacterSystem
extends RefCounted
## Domain operations. Call from authoritative simulation/scenario code, not directly from UI.

signal character_died(id: int)

const State := preload("res://scripts/core/world_state.gd")
const Runner := preload("res://scripts/core/simulation_runner.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Skills := State.Skills

var _world: State
var _runner: Runner
var _inventory: Inventory


func _init(world: State, runner: Runner, inventory: Inventory) -> void:
	_world = world
	_runner = runner
	_inventory = inventory


func rename(id: int, given_name: String) -> bool:
	var unit := _world.character(id)
	var clean_name := given_name.strip_edges()
	if unit == null or not unit.alive or not State.RESIDENT.valid_name(clean_name):
		return false
	unit.character_name = clean_name
	return true


func set_attribute(id: int, attribute: StringName, value: int) -> bool:
	var unit := _world.character(id)
	if unit == null or not unit.alive or value < 1 or value > 20:
		return false
	match attribute:
		&"STR": unit.strength = value
		&"DEX": unit.dexterity = value
		&"CON":
			# Preserve absolute missing HP. Reducing the maximum never kills by itself.
			var missing := unit.max_health() - unit.health
			unit.constitution = value
			unit.health = maxi(1, unit.max_health() - missing)
		&"PER": unit.perception = value
		&"INT": unit.intelligence = value
		&"CHA": unit.charisma = value
		&"WIL": unit.willpower = value
		&"AGI": unit.agility = value
		_: return false
	return true


# Domain primitive for already-earned XP (hundredths); not a player command.
# Job events and the diminishing practice multiplier will be connected in M4-01D.
func add_skill_xp(id: int, skill_id: StringName, earned: int) -> int:
	var unit := _world.character(id)
	var definition := Skills.definition(skill_id)
	if unit == null or not unit.alive or definition == null or earned <= 0:
		return 0
	var current := unit.skill_experience(skill_id)
	var applied := mini(earned, maxi(0, definition.max_xp() - current))
	if applied > 0:
		unit.skill_xp[skill_id] = current + applied
	return applied


# Return the actual HP removed. Never permit negative damage or resurrect a dead unit.
func damage(id: int, amount: int) -> int:
	var unit := _world.character(id)
	if unit == null or not unit.alive or amount <= 0:
		return 0
	var applied := mini(amount, unit.health)
	unit.health -= applied
	if not unit.alive:
		_on_death(unit)
	return applied


# Domain primitive only: no automatic regeneration, free medical UI or resurrection.
func heal(id: int, amount: int) -> int:
	var unit := _world.character(id)
	if unit == null or not unit.alive or amount <= 0:
		return 0
	var applied := mini(amount, unit.max_health() - unit.health)
	unit.health += applied
	return applied


func _on_death(unit: State.CharacterState) -> void:
	# Reuse M3 cleanup and inventory recovery, without deleting the character's ID.
	# A delivery in recovery is finalized by the existing JobSystem on its next step.
	if _runner.jobs != null:
		_runner.jobs.interrupt(unit, &"worker_lost")
		if unit.assignment:
			_runner.jobs.assign(unit, unit.profession_id, 0)
	_runner.cancel_path(unit.id)
	unit.order_queue.clear()
	unit.movement_status = &"not_alive"
	unit.idle_reason = &"worker_lost"
	unit.waiting_for_site = false
	unit.home_id = 0
	_world._detach_member(unit.id)
	var pack := _world.inventory(unit.inventory_id)
	if unit.recovery_job_id == 0 and pack != null and pack.reserved_in.is_empty() and pack.reserved_out.is_empty():
		_inventory.drop_backpack(unit)
	character_died.emit(unit.id)
