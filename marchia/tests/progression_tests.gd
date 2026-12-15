extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Factory := preload("res://tests/production_tests.gd")
const LogisticsTests := preload("res://tests/logistics_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")
const Session := Jobs.Session
const State := Session.State
const Order := Jobs.Order
const Progression := preload("res://scripts/characters/progression_system.gd")
const Balance := Progression.Balance
const WorkPanel := preload("res://scripts/presentation/character_work_panel.gd")
const CityModel := preload("res://scripts/presentation/city_management_model.gd")


static func _precise_xp(unit: State.CharacterState, skill: StringName) -> int:
	return unit.skill_experience(skill) * Progression.XP_SUBUNITS + unit.skill_xp_remainder.get(skill, 0)


static func practice_balance(_scene: Node) -> String:
	for id: StringName in Session.Production.RECIPES:
		if Progression.skill_for(&"produce", id) == &"" or Balance.recipe_xp.get(id, 0) <= 0:
			return "Missing practice balance for recipe %s." % id
	var levels := [0, 9, 10, 24, 25, 49, 50, 74, 75, 94, 95, 99, 100]
	var rates := [200, 200, 150, 150, 100, 100, 65, 65, 30, 30, 10, 10, 0]
	for index in levels.size():
		if Balance.xp_rate(levels[index]) != rates[index]:
			return "Wrong diminishing XP curve at level %d." % levels[index]
	var world := State.new()
	var unit := world.character(world.create_character(Vector2.ZERO))
	if Progression.award(unit, &"hauling", Balance.delivery_xp) != 50 \
			or Progression.award(unit, &"blacksmithing", Balance.recipe_xp[&"forge_spear"]) != 800:
		return "Hauling/forging awards do not reflect training weights."
	# Repeated tiny portions must not disappear due to per-tick rounding.
	for tick in 30:
		Progression.award(unit, &"construction", Balance.construction_xp_per_minute, 1, 30)
	if unit.skill_experience(&"construction") != 20 or unit.skill_xp_remainder.has(&"construction"):
		return "Fractional construction XP was lost."
	var definition := State.Skills.definition(&"hauling")
	var master_xp := definition.xp_for_level(95)
	Progression.add_raw(unit, &"hauling", master_xp - unit.skill_experience(&"hauling"))
	for i in 200:
		Progression.award(unit, &"hauling", Balance.delivery_xp)
	if unit.skill_experience(&"hauling") != master_xp + 500:
		return "Master-level hauling XP or fractional carry incorrect."
	Progression.add_raw(unit, &"hauling", definition.max_xp())
	if Progression.award(unit, &"hauling", 100) or unit.skill_level(&"hauling") != 100 \
			or unit.skill_xp_remainder.has(&"hauling"):
		return "XP exceeded cap."
	unit.dexterity = 20
	if Progression.work_rate(unit, &"hauling", 1.0) != Progression.RATE_SCALE \
			or Progression.work_rate(unit, &"mining", Balance.dex_weight(&"produce", &"mine_ore")) != Progression.RATE_SCALE:
		return "DEX or hauling proficiency changed an unrelated rate."
	var contributions: Dictionary[int, int] = {1: 6, 2: 3, 3: 3}
	var shares := Progression.committed_shares(contributions, 8, 12)
	if shares != {1: 4, 2: 2, 3: 2}:
		return "Clamped shared work duplicated or lost effort."
	return ""


static func _cycle(s: Session, site: State.BuildingState, min_progress: int) -> State.JobState:
	for tick in 800:
		s.runner.step()
		var task: State.JobState = s.world.jobs.get(site.cycle_id)
		if task != null and task.phase == &"working" and task.progress >= min_progress:
			return task
	return null


static func recipe_awards(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var site := Factory._factory(s, &"sawmill", 9)
	if site == null or s.inventory.add_stock(site.input_inventory_id, &"wood", 2, &"import") != &"accepted":
		return "Cannot create practice production fixture."
	var unit := s.world.character(1)
	s.runner.submit_assignment(1, &"craftsman", site.id)
	var first := _cycle(s, site, 15)
	if first == null or unit.skill_experience(&"carpentry") != 0:
		return "Practice awarded before recipe commit or no work."
	if not s.runner.jobs.cancel(first.id) or not first.practice_work.is_empty() \
			or not s.world.reservations.is_empty() or unit.skill_experience(&"carpentry") != 0:
		return "Canceled recipe paid XP or retained provisional progress."
	var second := _cycle(s, site, 3)
	if second == null or second.id == first.id:
		return "Recipe did not restart after cancellation."
	for tick in 600:
		s.runner.step()
		if second.phase == &"complete":
			break
	if second.phase != &"complete" or unit.skill_experience(&"carpentry") != 600 or unit.skill_level(&"carpentry") != 1 \
			or unit.skill_experience(&"woodcutting") or not second.practice_work.is_empty():
		return "Committed sawmill recipe gave wrong or duplicate XP."
	Jobs._advance(s, 90)
	if unit.skill_experience(&"carpentry") != 600 or not Storage._balanced(s):
		return "Idle work granted XP or stock ledger changed incorrectly."
	return ""


static func shared_recipe(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	if s.buildings.commit(&"field", Vector2i(8, 4), 0) != &"accepted":
		return "Cannot create field."
	var site: State.BuildingState = s.world.buildings.values()[0]
	site.stage = &"operational"
	if not s.production.configure(site.id, &"harvest_grain"):
		return "Cannot configure field."
	for id in [1, 2]:
		if s.runner.submit_assignment(id, &"farmer", site.id) != &"accepted":
			return "Cannot assign farmer."
	var cycle := _cycle(s, site, 0)
	if cycle == null:
		return "No harvest cycle."
	for tick in 800:
		s.runner.step()
		if cycle.phase == &"complete":
			break
	var a := _precise_xp(s.world.character(1), &"farming")
	var b := _precise_xp(s.world.character(2), &"farming")
	if cycle.phase != &"complete" or a <= 0 or b <= 0 or a + b != 200 * Progression.XP_SUBUNITS:
		return "A single harvest did not share exactly one beginner XP budget: %d / %d." % [a, b]
	if not Storage._balanced(s):
		return "Shared recipe altered physical balance."
	return ""


static func construction_practice(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var id := Jobs._site(s, 9)
	var site: State.BuildingState = s.world.buildings.get(id)
	if site == null or s.inventory.add_stock(site.input_inventory_id, &"plank", 4, &"import") != &"accepted":
		return "Cannot supply test site."
	var a := s.world.character(1)
	var b := s.world.character(2)
	s.runner.submit_assignment(1, &"builder", id)
	for tick in 600:
		s.runner.step()
		if site.work_done >= 15:
			break
	var before := site.work_done
	var earned := _precise_xp(a, &"construction")
	if before < 15 or site.stage != &"constructing" or earned != before * 20000:
		return "Committed partial construction work did not grant proportional XP."
	s.runner.submit_assignment(1, &"")
	Jobs._advance(s, 60)
	if site.work_done != before or _precise_xp(a, &"construction") != earned:
		return "Interrupting construction repeated progress or experience."
	s.runner.submit_assignment(2, &"builder", id)
	for tick in 600:
		s.runner.step()
		if site.stage == &"operational":
			break
	if site.stage != &"operational" or _precise_xp(b, &"construction") <= 0 \
			or _precise_xp(a, &"construction") + _precise_xp(b, &"construction") != site.work_done * 20000 \
			or not Storage._balanced(s):
		return "Resumed construction lost or counted previous work twice."
	return ""


static func delivery_practice(scene: Node) -> String:
	var s := LogisticsTests._setup(scene, &"warehouse")
	s.set_physics_process(false)
	var worker := s.world.character(1)
	var trip := LogisticsTests._loaded(s)
	if trip == null or worker.skill_experience(&"hauling") != 0:
		return "Claim or pickup trained hauling before delivery."
	for tick in 600:
		s.runner.step()
		if trip.phase == &"complete":
			break
	if trip.phase != &"complete" or worker.skill_experience(&"hauling") != 50 or not Storage._balanced(s):
		return "Successful physical delivery did not award exactly 0.50 XP."
	var panel: WorkPanel = scene.get_node("HUD/WorkPanel")
	var model := CityModel.new(s)
	if worker.skill_level(&"hauling") != 0 or not panel._skill_text(worker).is_empty() \
			or not model.residents(&"all", &"all", &"hauling", 1).is_empty():
		return "A single delivery incorrectly unlocked level 1."
	# A warehouse plan takes two four-plank deliveries in this fixture.
	for tick in 1000:
		s.runner.step()
		if worker.skill_experience(&"hauling") >= 100:
			break
	var rows := model.residents(&"all", &"all", &"hauling", 1)
	if worker.skill_experience(&"hauling") != 100 or worker.skill_level(&"hauling") != 1 \
			or panel._skill_text(worker) != "1 - Transport" or rows.size() != 1 \
			or rows[0].id != worker.id or rows[0].skills.get(&"hauling", 0) != 1 \
			or not Storage._balanced(s):
		return "Two real deliveries did not unlock and display level 1 hauling."
	s = LogisticsTests._setup(scene, &"warehouse")
	s.set_physics_process(false)
	worker = s.world.character(1)
	trip = LogisticsTests._loaded(s)
	if trip == null:
		return "Cannot load interrupted delivery fixture."
	s.runner.submit(Order.new(1, &"hold", [1], Vector2.ZERO))
	s.runner.step()
	if trip.phase != &"recovery":
		return "Interrupted cargo did not enter recovery."
	s.runner.submit_assignment(1, &"")
	s.runner.submit(Order.new(1, &"stop", [1], Vector2.ZERO))
	for tick in 600:
		s.runner.step()
		if trip.phase == &"cancelled":
			break
	if trip.phase != &"cancelled" or worker.skill_experience(&"hauling") or worker.recovery_job_id \
			or not s.world.reservations.is_empty() or not Storage._balanced(s):
		return "Returned cargo granted XP or failed to resolve."
	return ""


static func skilled_effort(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var site := Factory._factory(s, &"sawmill", 9)
	if site == null or s.inventory.add_stock(site.input_inventory_id, &"wood", 2, &"import") != &"accepted":
		return "Cannot set up skilled work."
	var unit := s.world.character(1)
	if not s.characters.set_attribute(1, &"DEX", 20):
		return "Cannot set DEX."
	var trained_xp := State.Skills.definition(&"carpentry").xp_for_level(50)
	s.characters.add_skill_xp(1, &"carpentry", trained_xp)
	s.runner.submit_assignment(1, &"craftsman", site.id)
	var cycle := _cycle(s, site, 0)
	if cycle == null or cycle.progress != 0 or cycle.duration_ticks != 300:
		return "Wrong skilled cycle baseline."
	Jobs._advance(s, 30)
	if cycle.progress != 54 or cycle.practice_work.get(unit.id, 0) != 54:
		return "DEX and skill rate did not combine to 180%%: %d." % cycle.progress
	s.runner.set_speed(0)
	Jobs._advance(s, 60)
	if cycle.progress != 54 or unit.skill_experience(&"carpentry") != trained_xp:
		return "Paused or unfinished work advanced progression."
	s.runner.set_speed(1)
	for tick in 600:
		s.runner.step()
		if cycle.phase == &"complete":
			break
	if cycle.phase != &"complete" or unit.skill_experience(&"carpentry") != trained_xp + 195 or not Storage._balanced(s):
		return "Skilled recipe did not grant the diminished 1.95 XP exactly once."
	return ""
