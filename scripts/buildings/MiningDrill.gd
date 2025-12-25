extends Building
class_name MiningDrill

# Mining drill for extracting resources

var mining_speed: float = 1.0  # items per second
var power_consumption: float = 100.0  # kW
var mining_progress: float = 0.0
var target_resource: GridManager.ResourceDeposit = null

func _init():
	super._init()
	building_name = "Mining Drill"

func update(delta: float):
	super.update(delta)

	# Check power
	if power_node:
		var grid = get_node("/root/Main/GameManager/ElectricalGrid") if has_node("/root/Main/GameManager/ElectricalGrid") else null
		if grid:
			is_powered = grid.is_node_powered(power_node, power_consumption)
		else:
			is_powered = false
	else:
		is_powered = false

	if not is_powered:
		return

	# Check for resource deposit
	if target_resource == null:
		var grid_manager = get_node("/root/Main/GameManager/GridManager") if has_node("/root/Main/GameManager/GridManager") else null
		if grid_manager:
			target_resource = grid_manager.get_resource_at(grid_position)

	if target_resource == null or target_resource.amount <= 0:
		return

	# Mine resource
	mining_progress += delta * mining_speed

	if mining_progress >= 1.0:
		var grid_manager = get_node("/root/Main/GameManager/GridManager") if has_node("/root/Main/GameManager/GridManager") else null
		if grid_manager:
			var mined = grid_manager.mine_resource(grid_position, 1)
			if mined.has("resource_type"):
				add_to_inventory(mined["resource_type"], mined["amount"])

		mining_progress = 0.0

func get_info() -> String:
	var info = super.get_info()
	info += "Mining Speed: %.1f/s\n" % mining_speed
	info += "Power Usage: %.1f kW\n" % power_consumption

	if target_resource:
		var resource_name = ResourceDefinitions.get_resource_name(target_resource.resource_type)
		info += "Mining: %s (%d left)\n" % [resource_name, target_resource.amount]
		info += "Progress: %.0f%%\n" % (mining_progress * 100.0)
	else:
		info += "No resource deposit\n"

	return info
