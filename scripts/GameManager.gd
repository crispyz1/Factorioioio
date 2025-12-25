extends Node

# Central game manager that coordinates all systems

@onready var grid_manager: GridManager
@onready var electrical_grid: ElectricalGrid
@onready var resource_defs: ResourceDefinitions

var player_inventory: Dictionary = {}  # ResourceType -> count
var game_time: float = 0.0
var game_speed: float = 1.0

func _ready():
	# Initialize resource definitions
	ResourceDefinitions.initialize()

	# Create managers
	grid_manager = GridManager.new()
	add_child(grid_manager)

	electrical_grid = ElectricalGrid.new()
	add_child(electrical_grid)

	# Initialize player inventory with some starting resources
	_initialize_starting_inventory()

	print("Game Manager initialized")
	print("Resource recipes loaded: ", ResourceDefinitions.recipes.size())

func _process(delta):
	game_time += delta * game_speed

	# Update electrical grid every frame
	electrical_grid.simulate_power_flow(delta)

	# Update buildings every frame
	grid_manager.update_buildings(delta)

func _initialize_starting_inventory():
	# Give player some starting resources
	player_inventory[ResourceDefinitions.ResourceType.IRON_ORE] = 50
	player_inventory[ResourceDefinitions.ResourceType.COPPER_ORE] = 50
	player_inventory[ResourceDefinitions.ResourceType.COAL] = 20
	player_inventory[ResourceDefinitions.ResourceType.STONE] = 50

func add_to_inventory(resource_type: int, amount: int):
	if not player_inventory.has(resource_type):
		player_inventory[resource_type] = 0
	player_inventory[resource_type] += amount

func remove_from_inventory(resource_type: int, amount: int) -> bool:
	if not player_inventory.has(resource_type):
		return false
	if player_inventory[resource_type] < amount:
		return false
	player_inventory[resource_type] -= amount
	return true

func get_inventory_count(resource_type: int) -> int:
	if player_inventory.has(resource_type):
		return player_inventory[resource_type]
	return 0

func can_afford(costs: Dictionary) -> bool:
	for resource_type in costs:
		if get_inventory_count(resource_type) < costs[resource_type]:
			return false
	return true

func pay_costs(costs: Dictionary) -> bool:
	if not can_afford(costs):
		return false
	for resource_type in costs:
		remove_from_inventory(resource_type, costs[resource_type])
	return true
