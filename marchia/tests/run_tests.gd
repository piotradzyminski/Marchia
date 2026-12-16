extends SceneTree

const MainTests = preload("res://tests/main_tests.gd")
const CameraTests = preload("res://tests/camera_tests.gd")
const SessionTests = preload("res://tests/session_tests.gd")
const SimTests = preload("res://tests/simulation_tests.gd")
const SelectionTests = preload("res://tests/selection_tests.gd")
const NavTests = preload("res://tests/navigation_tests.gd")
const MovementTests = preload("res://tests/movement_tests.gd")
const OrderTests = preload("res://tests/order_tests.gd")
const ScenarioTests = preload("res://tests/rts_twenty_tests.gd")
const InventoryTests = preload("res://tests/inventory_tests.gd")
const StorageTests = preload("res://tests/storage_tests.gd")
const BuildingTests = preload("res://tests/building_tests.gd")
const JobTests = preload("res://tests/job_tests.gd")
const FoodChainTests = preload("res://tests/food_chain_tests.gd")
const WoodChainTests = preload("res://tests/wood_chain_tests.gd")
const Management = preload("res://tests/management_tests.gd")
const WorkPanelTests = preload("res://tests/work_panel_tests.gd")
const ProductionTests = preload("res://tests/production_tests.gd")
const Construction = preload("res://tests/construction_tests.gd")
const Economy = preload("res://tests/economy_tests.gd")
const LogisticsTests = preload("res://tests/logistics_tests.gd")
const SquadTests = preload("res://tests/squad_tests.gd")
const FormationTests = preload("res://tests/formation_tests.gd")
const StanceTests = preload("res://tests/stance_tests.gd")
const PanelTests = preload("res://tests/squad_panel_tests.gd")
const CityTests = preload("res://tests/city_management_tests.gd")
const CharacterTests = preload("res://tests/character_tests.gd")
const SkillTests = preload("res://tests/skill_tests.gd")
const HudFixTests = preload("res://tests/hud_fix_tests.gd")
const ProgressionTests = preload("res://tests/progression_tests.gd")
const HomeTests = preload("res://tests/home_upgrade_tests.gd")
const NavigationDebugTests = preload("res://tests/navigation_debug_tests.gd")
const PartyTests = preload("res://tests/party_tests.gd")
const E2Tests = preload("res://tests/e2_tests.gd")
const ResourceChainTests = preload("res://tests/resource_chain_tests.gd")
const MechanicTests = preload("res://tests/resource_mechanics_tests.gd")
const TEST_SEED := 42


func _initialize() -> void:
	_run.call_deferred()


func _main_tests() -> Array[Callable]:
	return [MainTests.camera, MainTests.ground, MainTests.sun]


func _tests() -> Array[Callable]:
	var tests := _main_tests()
	tests.append(MainTests.sandbox)
	tests.append_array([CityTests.views, CityTests.projections])
	tests.append_array([PartyTests.membership, PartyTests.panel])
	tests.append_array([E2Tests.age_and_categories, E2Tests.multi_placement])
	tests.append_array([ResourceChainTests.producer_transport, ResourceChainTests.resource_catalog, ResourceChainTests.separation])
	tests.append_array([MechanicTests.qualifications, MechanicTests.storage_policies, MechanicTests.local_deposits, MechanicTests.deferred_recipe, MechanicTests.logistics_policies])
	tests.append_array([CharacterTests.identity, CharacterTests.health, CharacterTests.agility, CharacterTests.death_delivery, CharacterTests.hud])
	tests.append_array([SkillTests.definitions, SkillTests.experience, SkillTests.persistence, SkillTests.filters, SkillTests.hud])
	tests.append_array([HudFixTests.inventory_grid, HudFixTests.personal_drink, HudFixTests.last_water, HudFixTests.drink_from_well])
	tests.append_array([ProgressionTests.practice_balance, ProgressionTests.recipe_awards,
		ProgressionTests.shared_recipe, ProgressionTests.construction_practice,
		ProgressionTests.delivery_practice, ProgressionTests.skilled_effort])
	tests.append_array([CameraTests.movement, CameraTests.zoom, CameraTests.picking])
	tests.append_array([SessionTests.registry, SessionTests.invalid_data,
		SessionTests.reconstruction, SessionTests.reset_session])
	tests.append_array([SimTests.clock_rates, SimTests.overload, SimTests.paused_fifo,
		SimTests.rejections, SimTests.revalidation, SimTests.session_reset])
	tests.append_array([SelectionTests.gestures, SelectionTests.groups,
		SelectionTests.restrictions, SelectionTests.panel])
	tests.append_array([NavTests.coordinates, NavTests.detour, NavTests.corners,
		NavTests.footprints, NavTests.scheduler, NavTests.integration])
	tests.append_array([MovementTests.passage, MovementTests.avoidance, MovementTests.opposing,
		MovementTests.failures, MovementTests.replanning, MovementTests.group])
	tests.append_array([OrderTests.march, OrderTests.controls, OrderTests.input_guards])
	tests.append_array([ScenarioTests.building, ScenarioTests.twenty])
	tests.append_array([InventoryTests.balance, InventoryTests.hands,
		InventoryTests.validation, InventoryTests.lifecycle])
	tests.append_array([StorageTests.catalog_balance, StorageTests.last_item, StorageTests.atomic_bundle,
		StorageTests.backpack_reservations, StorageTests.storage_validation])
	tests.append_array([SquadTests.membership, SquadTests.orders, SquadTests.control_group])
	tests.append_array([FormationTests.geometry, FormationTests.assignment])
	tests.append_array([FormationTests.cohesion, FormationTests.squad_passage, FormationTests.open_march])
	tests.append_array([StanceTests.missing_equipment, StanceTests.shield_wall, StanceTests.brace])
	tests.append_array([PanelTests.panel_creation, PanelTests.panel_eight])
	tests.append_array([BuildingTests.plan_preview, BuildingTests.plan_commit,
		BuildingTests.plan_access, BuildingTests.plan_shortcuts, BuildingTests.plan_controls])
	tests.append_array([JobTests.workstation, JobTests.direct_priority, JobTests.job_board,
		JobTests.job_cleanup, JobTests.claim_timeout, JobTests.job_shortcut])
	tests.append_array([Management.delivery_panel, Management.recipe_shortage, Management.women_group, Management.profession_group, Management.group_details, Management.building_management, Management.home_management, Management.cargo_details])
	tests.append_array([WoodChainTests.wood_chain, WoodChainTests.wood_chain_staggered, WorkPanelTests.mouse_build, WorkPanelTests.mouse_sawmill])
	var needs := preload("res://tests/needs_tests.gd")
	tests.append_array([needs.last_loaf, needs.break_and_resume, needs.personal_food, needs.shortage, needs.housing, needs.needs_demo, needs.home_supply, needs.private_meals])
	tests.append_array([HomeTests.upgrade_capacity, HomeTests.combined_rest, HomeTests.personal_and_reserved, HomeTests.empty_home_rest, HomeTests.public_water_priority])
	tests.append_array([NavigationDebugTests.resident_navigation, NavigationDebugTests.worker_navigation, NavigationDebugTests.debug_toggle])
	var metals := preload("res://tests/metallurgy_tests.gd")
	tests.append_array([metals.metallurgy, metals.shared_deposit, metals.forge_pickup])
	tests.append_array([FoodChainTests.nearby_suppliers, FoodChainTests.granary, FoodChainTests.build_well, FoodChainTests.food_chain, FoodChainTests.mill_carrier,
		FoodChainTests.busy_doors, FoodChainTests.distant_bakery])
	tests.append_array([ProductionTests.stock_target, ProductionTests.shared_target,
		ProductionTests.eco_t08, ProductionTests.eco_t09, ProductionTests.eco_t10,
		ProductionTests.full_store_chain, ProductionTests.output_priority, ProductionTests.output_fallback, ProductionTests.production_interruption, ProductionTests.extraction, ProductionTests.production_reconfigure, ProductionTests.production_lab])
	tests.append_array([Management.upgrade_button, Construction.warehouse_upgrade, Construction.mill_upgrade,
		Construction.parallel_sites, Construction.shared_work, Construction.farmers, Construction.partial_build, Construction.eco_t06, Construction.eco_t07, Construction.cancel_work,
		Construction.cancel_trips, Construction.warehouse_crews, Construction.build_shortcuts])
	tests.append_array([Economy.eco_t01, Economy.eco_t02, Economy.eco_t03, Economy.eco_t04, Economy.eco_t05])
	tests.append_array([LogisticsTests.bounded_history, LogisticsTests.physical_delivery, LogisticsTests.delivery_interrupt,
		LogisticsTests.delivery_loss, LogisticsTests.delivery_death, LogisticsTests.delivery_blocked,
		LogisticsTests.delivery_competition, LogisticsTests.delivery_capacity, LogisticsTests.delivery_shortcut])
	return tests


func _run() -> void:
	var tests := _tests()
	var failed := 0
	for test in tests:
		seed(TEST_SEED)
		var main_path: String = ProjectSettings.get_setting("application/run/main_scene", "")
		# Existing component tests use the three-resident fixture. Smoke and sandbox
		# tests exercise the actual F5 scene configured in project.godot.
		if test not in _main_tests() and test != MainTests.sandbox and test != CityTests.views and test != NavigationDebugTests.debug_toggle and test != PartyTests.panel and test != E2Tests.multi_placement:
			main_path = "res://scenes/main/main.tscn"
		if main_path.is_empty() or change_scene_to_file(main_path) != OK:
			push_error("Cannot load scene: " + main_path)
			quit(1)
			return
		await scene_changed
		var result: Variant = await test.call(current_scene)
		unload_current_scene()
		if result is String and result.is_empty():
			print("PASS: ", test.get_method())
		else:
			push_error("FAIL: %s — %s" % [test.get_method(), result])
			failed += 1

	print("Tests: %d, failed: %d" % [tests.size(), failed])
	quit(1 if failed > 0 or tests.is_empty() else 0)
