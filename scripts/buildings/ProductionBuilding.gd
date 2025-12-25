extends Building
class_name ProductionBuilding

# Buildings that process resources using recipes

var current_recipe: ResourceDefinitions.Recipe = null
var production_progress: float = 0.0
var is_active: bool = false
var power_consumption: float = 0.0  # kW

# Storage for byproducts and waste
var waste_storage: Dictionary = {}
var max_waste_storage: int = 100

func _init():
	super._init()

func set_recipe(recipe_name: String):
	current_recipe = ResourceDefinitions.get_recipe(recipe_name)
	if current_recipe:
		power_consumption = current_recipe.energy_required / 1000.0  # Convert to kW

func update(delta: float):
	super.update(delta)

	if current_recipe == null:
		is_active = false
		return

	# Check if we have power
	if power_node and not power_node.building_reference:
		power_node.building_reference = self

	var has_power = false
	if power_node:
		var grid = get_node("/root/Main/GameManager/ElectricalGrid") if has_node("/root/Main/GameManager/ElectricalGrid") else null
		if grid:
			has_power = grid.is_node_powered(power_node, power_consumption)

	if not has_power:
		is_active = false
		return

	# Check if we have inputs
	if not _has_required_inputs():
		is_active = false
		return

	# Check if we have space for outputs and byproducts
	if not _has_space_for_outputs():
		is_active = false
		return

	# Production is active
	is_active = true
	is_powered = true

	# Progress production
	production_progress += delta

	if production_progress >= current_recipe.processing_time:
		_complete_production()
		production_progress = 0.0

func _has_required_inputs() -> bool:
	for resource_type in current_recipe.inputs:
		var required = current_recipe.inputs[resource_type]
		if get_inventory_count(resource_type) < required:
			return false
	return true

func _has_space_for_outputs() -> bool:
	# Simple check - in a full game, you'd check actual storage limits
	return true

func _complete_production():
	# Consume inputs
	for resource_type in current_recipe.inputs:
		var required = current_recipe.inputs[resource_type]
		remove_from_inventory(resource_type, required)

	# Produce outputs
	for resource_type in current_recipe.outputs:
		var produced = current_recipe.outputs[resource_type]
		add_to_inventory(resource_type, produced)

	# Generate byproducts (these need to be managed!)
	for resource_type in current_recipe.byproducts:
		var produced = current_recipe.byproducts[resource_type]
		if not waste_storage.has(resource_type):
			waste_storage[resource_type] = 0
		waste_storage[resource_type] += produced

		# If waste storage is full, production stops!
		if waste_storage[resource_type] > max_waste_storage:
			is_active = false
			print("WARNING: %s waste storage full at %s!" % [building_name, str(grid_position)])

func get_info() -> String:
	var info = super.get_info()
	if current_recipe:
		info += "Recipe: %s\n" % current_recipe.name
		info += "Progress: %.1f%%\n" % ((production_progress / current_recipe.processing_time) * 100.0)
		info += "Active: %s\n" % ("Yes" if is_active else "No")
		info += "Power: %.1f kW\n" % power_consumption

		if waste_storage.size() > 0:
			info += "\nWaste Storage:\n"
			for resource_type in waste_storage:
				var name = ResourceDefinitions.get_resource_name(resource_type)
				info += "  %s: %d/%d\n" % [name, waste_storage[resource_type], max_waste_storage]

	return info
