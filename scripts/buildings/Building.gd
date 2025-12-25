extends Node2D
class_name Building

# Base class for all buildings

var grid_position: Vector2i
var direction: int = 0  # 0=North, 1=East, 2=South, 3=West
var building_name: String = "Building"
var is_powered: bool = false
var power_node: ElectricalGrid.PowerNode = null
var health: float = 100.0
var max_health: float = 100.0

# Inventory for storing inputs/outputs
var inventory: Dictionary = {}  # ResourceType -> amount

func _init():
	pass

func setup(pos: Vector2i, dir: int = 0):
	grid_position = pos
	direction = dir

func update(delta: float):
	# Override in subclasses
	pass

func add_to_inventory(resource_type: int, amount: int):
	if not inventory.has(resource_type):
		inventory[resource_type] = 0
	inventory[resource_type] += amount

func remove_from_inventory(resource_type: int, amount: int) -> bool:
	if not inventory.has(resource_type):
		return false
	if inventory[resource_type] < amount:
		return false
	inventory[resource_type] -= amount
	return true

func get_inventory_count(resource_type: int) -> int:
	if inventory.has(resource_type):
		return inventory[resource_type]
	return 0

func can_accept_resource(resource_type: int) -> bool:
	# Override in subclasses
	return true

func can_output_resource(resource_type: int) -> bool:
	# Override in subclasses
	return inventory.has(resource_type) and inventory[resource_type] > 0

func get_info() -> String:
	var info = building_name + "\n"
	info += "Position: %s\n" % str(grid_position)
	info += "Powered: %s\n" % ("Yes" if is_powered else "No")
	info += "Health: %.0f/%.0f\n" % [health, max_health]
	return info
