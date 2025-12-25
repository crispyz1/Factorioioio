extends Node
class_name ResourceDefinitions

# Comprehensive resource system with realistic processing chains and byproducts

enum ResourceType {
	# Raw ores
	IRON_ORE,
	COPPER_ORE,
	COAL,
	STONE,
	URANIUM_ORE,
	BAUXITE_ORE,

	# Intermediate raw materials
	IRON_OXIDE,
	COPPER_OXIDE,
	SLAG,
	TAILINGS,

	# Refined metals
	PIG_IRON,
	IRON_PLATE,
	STEEL_PLATE,
	COPPER_PLATE,
	ALUMINUM_PLATE,

	# Byproducts and waste
	SULFUR_DIOXIDE,
	CARBON_DIOXIDE,
	WASTE_WATER,
	TOXIC_SLUDGE,
	RADIOACTIVE_WASTE,
	ASH,

	# Fluids
	WATER,
	CRUDE_OIL,
	HEAVY_OIL,
	LIGHT_OIL,
	PETROLEUM_GAS,
	SULFURIC_ACID,
	LUBRICANT,

	# Chemicals
	PLASTIC,
	SULFUR,
	BATTERY,
	EXPLOSIVES,

	# Advanced materials
	ELECTRONIC_CIRCUIT,
	ADVANCED_CIRCUIT,
	PROCESSING_UNIT,
	ENGINE_UNIT,
	ELECTRIC_ENGINE,

	# Power related
	URANIUM_235,
	URANIUM_238,
	URANIUM_FUEL_CELL,
	SPENT_FUEL_CELL,
}

class Recipe:
	var name: String
	var inputs: Dictionary  # ResourceType -> amount
	var outputs: Dictionary  # ResourceType -> amount
	var byproducts: Dictionary  # ResourceType -> amount (unwanted outputs)
	var processing_time: float  # in seconds
	var energy_required: float  # in kW
	var pollution_generated: float
	var building_type: String

	func _init(p_name: String):
		name = p_name
		inputs = {}
		outputs = {}
		byproducts = {}
		processing_time = 1.0
		energy_required = 100.0
		pollution_generated = 0.0
		building_type = "assembler"

static var recipes: Dictionary = {}

static func initialize():
	recipes.clear()

	# ===== BASIC ORE PROCESSING =====

	# Iron ore crushing - produces iron oxide and stone waste
	var iron_crushing = Recipe.new("Iron Ore Crushing")
	iron_crushing.inputs[ResourceType.IRON_ORE] = 2
	iron_crushing.outputs[ResourceType.IRON_OXIDE] = 3
	iron_crushing.byproducts[ResourceType.TAILINGS] = 1
	iron_crushing.processing_time = 3.0
	iron_crushing.energy_required = 150.0
	iron_crushing.pollution_generated = 2.0
	iron_crushing.building_type = "crusher"
	recipes["iron_crushing"] = iron_crushing

	# Iron smelting - produces pig iron, slag, and CO2
	var iron_smelting = Recipe.new("Iron Smelting")
	iron_smelting.inputs[ResourceType.IRON_OXIDE] = 2
	iron_smelting.inputs[ResourceType.COAL] = 1
	iron_smelting.outputs[ResourceType.PIG_IRON] = 1
	iron_smelting.byproducts[ResourceType.SLAG] = 1
	iron_smelting.byproducts[ResourceType.CARBON_DIOXIDE] = 2
	iron_smelting.processing_time = 8.0
	iron_smelting.energy_required = 500.0
	iron_smelting.pollution_generated = 10.0
	iron_smelting.building_type = "blast_furnace"
	recipes["iron_smelting"] = iron_smelting

	# Iron refining - convert pig iron to iron plates
	var iron_refining = Recipe.new("Iron Refining")
	iron_refining.inputs[ResourceType.PIG_IRON] = 1
	iron_refining.outputs[ResourceType.IRON_PLATE] = 2
	iron_refining.byproducts[ResourceType.ASH] = 1
	iron_refining.processing_time = 5.0
	iron_refining.energy_required = 300.0
	iron_refining.pollution_generated = 3.0
	iron_refining.building_type = "refinery"
	recipes["iron_refining"] = iron_refining

	# Copper ore processing
	var copper_crushing = Recipe.new("Copper Ore Crushing")
	copper_crushing.inputs[ResourceType.COPPER_ORE] = 2
	copper_crushing.inputs[ResourceType.WATER] = 1
	copper_crushing.outputs[ResourceType.COPPER_OXIDE] = 3
	copper_crushing.byproducts[ResourceType.WASTE_WATER] = 2
	copper_crushing.processing_time = 3.0
	copper_crushing.energy_required = 150.0
	copper_crushing.pollution_generated = 1.5
	copper_crushing.building_type = "crusher"
	recipes["copper_crushing"] = copper_crushing

	# Copper smelting
	var copper_smelting = Recipe.new("Copper Smelting")
	copper_smelting.inputs[ResourceType.COPPER_OXIDE] = 2
	copper_smelting.inputs[ResourceType.COAL] = 1
	copper_smelting.outputs[ResourceType.COPPER_PLATE] = 2
	copper_smelting.byproducts[ResourceType.SULFUR_DIOXIDE] = 1
	copper_smelting.processing_time = 6.0
	copper_smelting.energy_required = 400.0
	copper_smelting.pollution_generated = 8.0
	copper_smelting.building_type = "furnace"
	recipes["copper_smelting"] = copper_smelting

	# ===== STEEL PRODUCTION =====

	# Steel production - requires careful carbon control
	var steel_production = Recipe.new("Steel Production")
	steel_production.inputs[ResourceType.IRON_PLATE] = 5
	steel_production.inputs[ResourceType.COAL] = 2
	steel_production.outputs[ResourceType.STEEL_PLATE] = 1
	steel_production.byproducts[ResourceType.CARBON_DIOXIDE] = 3
	steel_production.byproducts[ResourceType.SLAG] = 1
	steel_production.processing_time = 16.0
	steel_production.energy_required = 800.0
	steel_production.pollution_generated = 15.0
	steel_production.building_type = "steel_furnace"
	recipes["steel_production"] = steel_production

	# ===== ALUMINUM PRODUCTION =====

	# Aluminum from bauxite - very energy intensive
	var aluminum_refining = Recipe.new("Aluminum Refining")
	aluminum_refining.inputs[ResourceType.BAUXITE_ORE] = 4
	aluminum_refining.inputs[ResourceType.WATER] = 3
	aluminum_refining.outputs[ResourceType.ALUMINUM_PLATE] = 1
	aluminum_refining.byproducts[ResourceType.TOXIC_SLUDGE] = 2
	aluminum_refining.processing_time = 12.0
	aluminum_refining.energy_required = 1200.0  # Very high energy
	aluminum_refining.pollution_generated = 12.0
	aluminum_refining.building_type = "electrolysis_plant"
	recipes["aluminum_refining"] = aluminum_refining

	# ===== OIL PROCESSING =====

	# Basic oil refining
	var oil_refining = Recipe.new("Basic Oil Refining")
	oil_refining.inputs[ResourceType.CRUDE_OIL] = 10
	oil_refining.outputs[ResourceType.HEAVY_OIL] = 3
	oil_refining.outputs[ResourceType.LIGHT_OIL] = 3
	oil_refining.outputs[ResourceType.PETROLEUM_GAS] = 4
	oil_refining.byproducts[ResourceType.SULFUR_DIOXIDE] = 1
	oil_refining.processing_time = 5.0
	oil_refining.energy_required = 400.0
	oil_refining.pollution_generated = 6.0
	oil_refining.building_type = "oil_refinery"
	recipes["oil_refining"] = oil_refining

	# Plastic production
	var plastic_production = Recipe.new("Plastic Production")
	plastic_production.inputs[ResourceType.PETROLEUM_GAS] = 3
	plastic_production.inputs[ResourceType.COAL] = 1
	plastic_production.outputs[ResourceType.PLASTIC] = 2
	plastic_production.byproducts[ResourceType.CARBON_DIOXIDE] = 2
	plastic_production.processing_time = 3.0
	plastic_production.energy_required = 250.0
	plastic_production.pollution_generated = 5.0
	plastic_production.building_type = "chemical_plant"
	recipes["plastic_production"] = plastic_production

	# ===== ELECTRONICS =====

	# Basic circuits
	var circuit_production = Recipe.new("Electronic Circuit")
	circuit_production.inputs[ResourceType.IRON_PLATE] = 1
	circuit_production.inputs[ResourceType.COPPER_PLATE] = 3
	circuit_production.outputs[ResourceType.ELECTRONIC_CIRCUIT] = 1
	circuit_production.processing_time = 0.5
	circuit_production.energy_required = 100.0
	circuit_production.pollution_generated = 1.0
	circuit_production.building_type = "assembler"
	recipes["circuit_production"] = circuit_production

	# Advanced circuits
	var advanced_circuit = Recipe.new("Advanced Circuit")
	advanced_circuit.inputs[ResourceType.ELECTRONIC_CIRCUIT] = 2
	advanced_circuit.inputs[ResourceType.PLASTIC] = 2
	advanced_circuit.inputs[ResourceType.COPPER_PLATE] = 4
	advanced_circuit.outputs[ResourceType.ADVANCED_CIRCUIT] = 1
	advanced_circuit.byproducts[ResourceType.WASTE_WATER] = 1
	advanced_circuit.processing_time = 6.0
	advanced_circuit.energy_required = 300.0
	advanced_circuit.pollution_generated = 2.0
	advanced_circuit.building_type = "assembler"
	recipes["advanced_circuit"] = advanced_circuit

	# ===== NUCLEAR FUEL PROCESSING =====

	# Uranium processing - produces U-235 and U-238
	var uranium_processing = Recipe.new("Uranium Processing")
	uranium_processing.inputs[ResourceType.URANIUM_ORE] = 10
	uranium_processing.inputs[ResourceType.SULFURIC_ACID] = 5
	uranium_processing.outputs[ResourceType.URANIUM_235] = 1  # Rare
	uranium_processing.outputs[ResourceType.URANIUM_238] = 9  # Common
	uranium_processing.byproducts[ResourceType.RADIOACTIVE_WASTE] = 2
	uranium_processing.processing_time = 20.0
	uranium_processing.energy_required = 600.0
	uranium_processing.pollution_generated = 20.0
	uranium_processing.building_type = "centrifuge"
	recipes["uranium_processing"] = uranium_processing

	# Nuclear fuel cell production
	var fuel_cell = Recipe.new("Uranium Fuel Cell")
	fuel_cell.inputs[ResourceType.URANIUM_235] = 1
	fuel_cell.inputs[ResourceType.URANIUM_238] = 19
	fuel_cell.inputs[ResourceType.IRON_PLATE] = 10
	fuel_cell.outputs[ResourceType.URANIUM_FUEL_CELL] = 10
	fuel_cell.processing_time = 15.0
	fuel_cell.energy_required = 500.0
	fuel_cell.pollution_generated = 5.0
	fuel_cell.building_type = "assembler"
	recipes["fuel_cell"] = fuel_cell

static func get_recipe(recipe_name: String) -> Recipe:
	if recipes.has(recipe_name):
		return recipes[recipe_name]
	return null

static func get_all_recipes() -> Dictionary:
	return recipes

static func get_resource_name(type: ResourceType) -> String:
	match type:
		ResourceType.IRON_ORE: return "Iron Ore"
		ResourceType.COPPER_ORE: return "Copper Ore"
		ResourceType.COAL: return "Coal"
		ResourceType.STONE: return "Stone"
		ResourceType.URANIUM_ORE: return "Uranium Ore"
		ResourceType.BAUXITE_ORE: return "Bauxite Ore"
		ResourceType.IRON_OXIDE: return "Iron Oxide"
		ResourceType.COPPER_OXIDE: return "Copper Oxide"
		ResourceType.SLAG: return "Slag"
		ResourceType.TAILINGS: return "Tailings"
		ResourceType.PIG_IRON: return "Pig Iron"
		ResourceType.IRON_PLATE: return "Iron Plate"
		ResourceType.STEEL_PLATE: return "Steel Plate"
		ResourceType.COPPER_PLATE: return "Copper Plate"
		ResourceType.ALUMINUM_PLATE: return "Aluminum Plate"
		ResourceType.SULFUR_DIOXIDE: return "Sulfur Dioxide"
		ResourceType.CARBON_DIOXIDE: return "Carbon Dioxide"
		ResourceType.WASTE_WATER: return "Waste Water"
		ResourceType.TOXIC_SLUDGE: return "Toxic Sludge"
		ResourceType.RADIOACTIVE_WASTE: return "Radioactive Waste"
		ResourceType.ASH: return "Ash"
		ResourceType.WATER: return "Water"
		ResourceType.CRUDE_OIL: return "Crude Oil"
		ResourceType.HEAVY_OIL: return "Heavy Oil"
		ResourceType.LIGHT_OIL: return "Light Oil"
		ResourceType.PETROLEUM_GAS: return "Petroleum Gas"
		ResourceType.PLASTIC: return "Plastic"
		ResourceType.ELECTRONIC_CIRCUIT: return "Electronic Circuit"
		ResourceType.ADVANCED_CIRCUIT: return "Advanced Circuit"
		ResourceType.URANIUM_235: return "Uranium-235"
		ResourceType.URANIUM_238: return "Uranium-238"
		ResourceType.URANIUM_FUEL_CELL: return "Uranium Fuel Cell"
		ResourceType.SPENT_FUEL_CELL: return "Spent Fuel Cell"
		_: return "Unknown"
