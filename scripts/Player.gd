extends CharacterBody2D

# Player controller

const SPEED = 300.0

var selected_building_type: String = ""
var selected_building_rotation: int = 0
var mining_target: Vector2i = Vector2i.ZERO
var mining_progress: float = 0.0
var mining_speed: float = 1.0  # seconds to mine

@onready var camera: Camera2D = $Camera2D
@onready var game_manager: Node

func _ready():
	camera.make_current()
	game_manager = get_node("/root/Main/GameManager")

func _process(delta):
	_handle_movement(delta)
	_handle_building()
	_handle_mining(delta)
	_handle_input()

func _handle_movement(delta):
	var input_dir = Vector2.ZERO

	if Input.is_action_pressed("move_up"):
		input_dir.y -= 1
	if Input.is_action_pressed("move_down"):
		input_dir.y += 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1

	input_dir = input_dir.normalized()
	velocity = input_dir * SPEED
	move_and_slide()

	# Zoom with mouse wheel
	if Input.is_action_just_released("ui_page_up"):
		camera.zoom *= 1.1
	if Input.is_action_just_released("ui_page_down"):
		camera.zoom *= 0.9

func _handle_building():
	if Input.is_action_just_pressed("rotate_building"):
		selected_building_rotation = (selected_building_rotation + 1) % 4

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and selected_building_type != "":
		var mouse_pos = get_global_mouse_position()
		var grid_pos = game_manager.grid_manager.world_to_grid(mouse_pos)

		# Try to place building
		_place_building(selected_building_type, grid_pos, selected_building_rotation)

func _place_building(building_type: String, grid_pos: Vector2i, rotation: int):
	var building = null

	match building_type:
		"mining_drill":
			building = MiningDrill.new()
		"burner_generator":
			var gen = PowerGenerator.new()
			gen.setup_generator(PowerGenerator.GeneratorType.BURNER)
			building = gen
		"transport_belt":
			building = TransportBelt.new()
		"furnace":
			building = ProductionBuilding.new()
			building.building_name = "Furnace"
			building.set_recipe("iron_smelting")
		"crusher":
			building = ProductionBuilding.new()
			building.building_name = "Crusher"
			building.set_recipe("iron_crushing")

	if building:
		building.setup(grid_pos, rotation)
		if game_manager.grid_manager.place_building(building, grid_pos):
			# Add to scene
			get_parent().add_child(building)
			var world_pos = game_manager.grid_manager.grid_to_world(grid_pos)
			building.global_position = world_pos

			# Create power node if it's a power-using or power-generating building
			if building is PowerGenerator:
				var power_node = game_manager.electrical_grid.add_generator(
					grid_pos,
					ElectricalGrid.VoltageLevel.MEDIUM_VOLTAGE,
					building.power_output
				)
				building.power_node = power_node
			elif building is ProductionBuilding or building is MiningDrill:
				var power_node = game_manager.electrical_grid.add_consumer(
					grid_pos,
					ElectricalGrid.VoltageLevel.MEDIUM_VOLTAGE,
					building.power_consumption
				)
				building.power_node = power_node

			print("Placed %s at %s" % [building.building_name, str(grid_pos)])

func _handle_mining(delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and selected_building_type == "":
		var mouse_pos = get_global_mouse_position()
		var grid_pos = game_manager.grid_manager.world_to_grid(mouse_pos)

		if grid_pos != mining_target:
			mining_target = grid_pos
			mining_progress = 0.0

		var resource = game_manager.grid_manager.get_resource_at(grid_pos)
		if resource:
			mining_progress += delta

			if mining_progress >= mining_speed:
				var mined = game_manager.grid_manager.mine_resource(grid_pos, 1)
				if mined.has("resource_type"):
					game_manager.add_to_inventory(mined["resource_type"], mined["amount"])
					print("Mined: %s" % ResourceDefinitions.get_resource_name(mined["resource_type"]))
				mining_progress = 0.0
	else:
		mining_progress = 0.0

func _handle_input():
	# Number keys to select buildings
	if Input.is_action_just_pressed("ui_text_backspace"):
		selected_building_type = ""
	if Input.is_key_pressed(KEY_1):
		selected_building_type = "mining_drill"
		print("Selected: Mining Drill")
	if Input.is_key_pressed(KEY_2):
		selected_building_type = "transport_belt"
		print("Selected: Transport Belt")
	if Input.is_key_pressed(KEY_3):
		selected_building_type = "crusher"
		print("Selected: Crusher")
	if Input.is_key_pressed(KEY_4):
		selected_building_type = "furnace"
		print("Selected: Furnace")
	if Input.is_key_pressed(KEY_5):
		selected_building_type = "burner_generator"
		print("Selected: Burner Generator")

	# Debug: Show grid stats
	if Input.is_action_just_pressed("ui_accept"):
		print(game_manager.electrical_grid.get_debug_info())
