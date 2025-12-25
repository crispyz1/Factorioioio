extends Node
class_name GridManager

# Manages the tile-based grid world

const TILE_SIZE = 32

var buildings: Dictionary = {}  # Vector2i -> Building
var resources: Dictionary = {}  # Vector2i -> ResourceDeposit
var terrain: Dictionary = {}    # Vector2i -> TerrainType

enum TerrainType {
	GRASS,
	WATER,
	STONE,
	DIRT,
}

class ResourceDeposit:
	var resource_type: int  # ResourceDefinitions.ResourceType
	var amount: int
	var position: Vector2i
	var depletion_rate: float = 0.0

	func _init(pos: Vector2i, type: int, amt: int):
		position = pos
		resource_type = type
		amount = amt

func _ready():
	# Generate starting terrain and resources
	_generate_world()

func _generate_world():
	# Generate a simple world with resource deposits
	var rng = RandomNumberGenerator.new()
	rng.randomize()

	# Generate terrain
	for x in range(-50, 50):
		for y in range(-50, 50):
			var pos = Vector2i(x, y)
			terrain[pos] = TerrainType.GRASS

	# Generate iron ore deposits
	for i in range(10):
		var x = rng.randi_range(-40, 40)
		var y = rng.randi_range(-40, 40)
		var pos = Vector2i(x, y)
		var amount = rng.randi_range(500, 2000)
		resources[pos] = ResourceDeposit.new(pos, ResourceDefinitions.ResourceType.IRON_ORE, amount)

	# Generate copper ore deposits
	for i in range(10):
		var x = rng.randi_range(-40, 40)
		var y = rng.randi_range(-40, 40)
		var pos = Vector2i(x, y)
		var amount = rng.randi_range(500, 2000)
		resources[pos] = ResourceDeposit.new(pos, ResourceDefinitions.ResourceType.COPPER_ORE, amount)

	# Generate coal deposits
	for i in range(8):
		var x = rng.randi_range(-40, 40)
		var y = rng.randi_range(-40, 40)
		var pos = Vector2i(x, y)
		var amount = rng.randi_range(300, 1500)
		resources[pos] = ResourceDeposit.new(pos, ResourceDefinitions.ResourceType.COAL, amount)

	# Generate stone
	for i in range(15):
		var x = rng.randi_range(-40, 40)
		var y = rng.randi_range(-40, 40)
		var pos = Vector2i(x, y)
		var amount = rng.randi_range(400, 1800)
		resources[pos] = ResourceDeposit.new(pos, ResourceDefinitions.ResourceType.STONE, amount)

	print("World generated with %d resource deposits" % resources.size())

func place_building(building: Node, position: Vector2i) -> bool:
	if buildings.has(position):
		return false

	buildings[position] = building
	return true

func remove_building(position: Vector2i):
	if buildings.has(position):
		buildings.erase(position)

func get_building_at(position: Vector2i):
	if buildings.has(position):
		return buildings[position]
	return null

func get_resource_at(position: Vector2i) -> ResourceDeposit:
	if resources.has(position):
		return resources[position]
	return null

func mine_resource(position: Vector2i, amount: int) -> Dictionary:
	# Returns {resource_type: int, amount: int}
	var deposit = get_resource_at(position)
	if deposit == null:
		return {}

	var mined = min(amount, deposit.amount)
	deposit.amount -= mined

	if deposit.amount <= 0:
		resources.erase(position)

	return {
		"resource_type": deposit.resource_type,
		"amount": mined
	}

func world_to_grid(world_pos: Vector2) -> Vector2i:
	return Vector2i(
		int(floor(world_pos.x / TILE_SIZE)),
		int(floor(world_pos.y / TILE_SIZE))
	)

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(
		grid_pos.x * TILE_SIZE + TILE_SIZE / 2,
		grid_pos.y * TILE_SIZE + TILE_SIZE / 2
	)

func update_buildings(delta: float):
	for building in buildings.values():
		if building.has_method("update"):
			building.update(delta)
