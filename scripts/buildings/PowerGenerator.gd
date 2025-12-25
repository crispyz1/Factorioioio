extends Building
class_name PowerGenerator

# Power generation buildings

enum GeneratorType {
	BURNER,          # Burns coal/fuel
	SOLAR,           # Solar panels
	STEAM_TURBINE,   # Steam from boilers
	NUCLEAR_REACTOR, # Nuclear fuel cells
}

var generator_type: GeneratorType
var power_output: float = 0.0  # kW
var fuel_consumption_rate: float = 0.0  # items per second
var fuel_type: int = -1  # ResourceType for fuel
var fuel_buffer: float = 0.0
var current_output: float = 0.0

func _init():
	super._init()

func setup_generator(type: GeneratorType):
	generator_type = type

	match generator_type:
		GeneratorType.BURNER:
			building_name = "Burner Generator"
			power_output = 500.0  # 500 kW
			fuel_type = ResourceDefinitions.ResourceType.COAL
			fuel_consumption_rate = 1.0  # 1 coal per second
		GeneratorType.SOLAR:
			building_name = "Solar Panel"
			power_output = 60.0  # 60 kW during day
			fuel_type = -1  # No fuel needed
		GeneratorType.STEAM_TURBINE:
			building_name = "Steam Turbine"
			power_output = 5000.0  # 5 MW
			fuel_type = -1  # Uses steam (simplified)
		GeneratorType.NUCLEAR_REACTOR:
			building_name = "Nuclear Reactor"
			power_output = 40000.0  # 40 MW
			fuel_type = ResourceDefinitions.ResourceType.URANIUM_FUEL_CELL
			fuel_consumption_rate = 0.001  # Very slow fuel consumption

func update(delta: float):
	super.update(delta)

	current_output = 0.0

	match generator_type:
		GeneratorType.BURNER:
			_update_burner(delta)
		GeneratorType.SOLAR:
			_update_solar(delta)
		GeneratorType.STEAM_TURBINE:
			_update_steam(delta)
		GeneratorType.NUCLEAR_REACTOR:
			_update_nuclear(delta)

	# Update power node
	if power_node:
		power_node.power_generated = current_output

func _update_burner(delta: float):
	# Consume fuel from inventory
	if fuel_buffer <= 0:
		if get_inventory_count(fuel_type) > 0:
			remove_from_inventory(fuel_type, 1)
			fuel_buffer = 1.0 / fuel_consumption_rate  # Time this fuel will last
		else:
			current_output = 0.0
			return

	fuel_buffer -= delta
	current_output = power_output

func _update_solar(delta: float):
	# Simplified: assume 50% average output (day/night cycle)
	var time_of_day = fmod(get_node("/root/Main/GameManager").game_time, 86400.0) if has_node("/root/Main/GameManager") else 0.0
	var hour = time_of_day / 3600.0

	# Peak output from 6am to 6pm
	if hour >= 6.0 and hour <= 18.0:
		var sun_intensity = sin((hour - 6.0) / 12.0 * PI)
		current_output = power_output * sun_intensity
	else:
		current_output = 0.0

func _update_steam(delta: float):
	# Simplified: always on if built (in real version, would need water + heat)
	current_output = power_output

func _update_nuclear(delta: float):
	# Consume fuel very slowly
	if fuel_buffer <= 0:
		if get_inventory_count(fuel_type) > 0:
			remove_from_inventory(fuel_type, 1)
			fuel_buffer = 200.0  # One fuel cell lasts 200 seconds
			# Produce spent fuel cell as waste
			add_to_inventory(ResourceDefinitions.ResourceType.SPENT_FUEL_CELL, 1)
		else:
			current_output = 0.0
			return

	fuel_buffer -= delta
	current_output = power_output

func get_info() -> String:
	var info = super.get_info()
	info += "Type: %s\n" % _get_type_name()
	info += "Output: %.1f kW (%.1f MW)\n" % [current_output, current_output / 1000.0]
	info += "Max Output: %.1f kW\n" % power_output

	if fuel_type >= 0:
		info += "Fuel: %s\n" % ResourceDefinitions.get_resource_name(fuel_type)
		info += "Fuel Buffer: %.1fs\n" % fuel_buffer

	return info

func _get_type_name() -> String:
	match generator_type:
		GeneratorType.BURNER: return "Burner"
		GeneratorType.SOLAR: return "Solar"
		GeneratorType.STEAM_TURBINE: return "Steam Turbine"
		GeneratorType.NUCLEAR_REACTOR: return "Nuclear"
	return "Unknown"
