extends Building
class_name TransportBelt

# Conveyor belt for transporting items

var belt_speed: float = 2.0  # tiles per second
var items_on_belt: Array = []  # Array of {resource_type, progress (0-1)}
var max_items: int = 4
var output_direction: Vector2i

func _init():
	super._init()
	building_name = "Transport Belt"

func setup(pos: Vector2i, dir: int = 0):
	super.setup(pos, dir)
	_update_output_direction()

func _update_output_direction():
	match direction:
		0: output_direction = Vector2i(0, -1)  # North
		1: output_direction = Vector2i(1, 0)   # East
		2: output_direction = Vector2i(0, 1)   # South
		3: output_direction = Vector2i(-1, 0)  # West

func update(delta: float):
	super.update(delta)

	# Move items along the belt
	var movement = delta * belt_speed
	var items_to_remove = []

	for i in range(items_on_belt.size()):
		var item = items_on_belt[i]
		item["progress"] += movement

		if item["progress"] >= 1.0:
			# Try to output to next belt or building
			if _try_output_item(item):
				items_to_remove.append(i)

	# Remove outputted items (reverse order to maintain indices)
	for i in range(items_to_remove.size() - 1, -1, -1):
		items_on_belt.remove_at(items_to_remove[i])

	# Try to pull items from inventory onto belt
	_pull_from_inventory()

func _try_output_item(item: Dictionary) -> bool:
	var grid_manager = get_node("/root/Main/GameManager/GridManager") if has_node("/root/Main/GameManager/GridManager") else null
	if not grid_manager:
		return false

	var output_pos = grid_position + output_direction
	var output_building = grid_manager.get_building_at(output_pos)

	if output_building == null:
		return false

	# If it's another belt, add to it
	if output_building is TransportBelt:
		if output_building.items_on_belt.size() < output_building.max_items:
			output_building.items_on_belt.append({"resource_type": item["resource_type"], "progress": 0.0})
			return true

	# If it's another building, add to its inventory
	elif output_building.can_accept_resource(item["resource_type"]):
		output_building.add_to_inventory(item["resource_type"], 1)
		return true

	return false

func _pull_from_inventory():
	if items_on_belt.size() >= max_items:
		return

	# Move items from our internal inventory onto the belt
	for resource_type in inventory:
		if inventory[resource_type] > 0:
			items_on_belt.append({"resource_type": resource_type, "progress": 0.0})
			remove_from_inventory(resource_type, 1)
			break

func can_accept_resource(resource_type: int) -> bool:
	return items_on_belt.size() < max_items

func get_info() -> String:
	var info = super.get_info()
	info += "Speed: %.1f tiles/s\n" % belt_speed
	info += "Items on belt: %d/%d\n" % [items_on_belt.size(), max_items]
	info += "Direction: %s\n" % _get_direction_name()
	return info

func _get_direction_name() -> String:
	match direction:
		0: return "North"
		1: return "East"
		2: return "South"
		3: return "West"
	return "Unknown"
