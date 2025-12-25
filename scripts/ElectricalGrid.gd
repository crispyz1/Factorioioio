extends Node
class_name ElectricalGrid

# Realistic electrical grid simulation with voltage, resistance, and power flow

enum VoltageLevel {
	LOW_VOLTAGE = 120,      # 120V - for small machines
	MEDIUM_VOLTAGE = 480,   # 480V - for industrial equipment
	HIGH_VOLTAGE = 11000,   # 11kV - for long-distance transmission
	ULTRA_HIGH = 220000,    # 220kV - for very long distance
}

class PowerNode:
	var position: Vector2i
	var voltage_level: VoltageLevel
	var power_generated: float = 0.0  # in kW
	var power_consumed: float = 0.0   # in kW
	var connected_nodes: Array[PowerNode] = []
	var resistance_to_nodes: Dictionary = {}  # PowerNode -> resistance in ohms
	var current_voltage: float = 0.0
	var is_generator: bool = false
	var is_consumer: bool = false
	var is_transformer: bool = false
	var building_reference: Node = null

	func _init(pos: Vector2i, voltage: VoltageLevel):
		position = pos
		voltage_level = voltage
		current_voltage = voltage

class PowerLine:
	var node_a: PowerNode
	var node_b: PowerNode
	var resistance: float  # in ohms
	var max_current: float  # in amperes
	var current_flow: float = 0.0
	var power_loss: float = 0.0  # wasted as heat

	func _init(a: PowerNode, b: PowerNode, max_amps: float = 100.0):
		node_a = a
		node_b = b
		max_current = max_amps
		# Calculate resistance based on distance
		var distance = a.position.distance_to(b.position)
		# Copper wire: ~0.02 ohms per meter for typical industrial cable
		resistance = distance * 0.02

class Transformer:
	var input_node: PowerNode
	var output_node: PowerNode
	var input_voltage: VoltageLevel
	var output_voltage: VoltageLevel
	var efficiency: float = 0.95  # 95% efficient
	var max_power: float  # in kW
	var current_power_throughput: float = 0.0

	func _init(in_node: PowerNode, out_node: PowerNode, max_kw: float = 1000.0):
		input_node = in_node
		output_node = out_node
		input_voltage = in_node.voltage_level
		output_voltage = out_node.voltage_level
		max_power = max_kw

var power_nodes: Array[PowerNode] = []
var power_lines: Array[PowerLine] = []
var transformers: Array[Transformer] = []
var total_generation: float = 0.0
var total_consumption: float = 0.0
var grid_efficiency: float = 1.0
var grid_stability: float = 1.0  # 0.0 to 1.0, affects machine operation

# Statistics
var total_power_loss: float = 0.0
var brownout_active: bool = false

func _ready():
	pass

func add_generator(pos: Vector2i, voltage: VoltageLevel, power_kw: float) -> PowerNode:
	var node = PowerNode.new(pos, voltage)
	node.is_generator = true
	node.power_generated = power_kw
	power_nodes.append(node)
	return node

func add_consumer(pos: Vector2i, voltage: VoltageLevel, power_kw: float) -> PowerNode:
	var node = PowerNode.new(pos, voltage)
	node.is_consumer = true
	node.power_consumed = power_kw
	power_nodes.append(node)
	return node

func add_power_line(node_a: PowerNode, node_b: PowerNode, max_amps: float = 100.0) -> PowerLine:
	var line = PowerLine.new(node_a, node_b, max_amps)
	power_lines.append(line)
	node_a.connected_nodes.append(node_b)
	node_b.connected_nodes.append(node_a)
	node_a.resistance_to_nodes[node_b] = line.resistance
	node_b.resistance_to_nodes[node_a] = line.resistance
	return line

func add_transformer(in_node: PowerNode, out_node: PowerNode, max_kw: float = 1000.0) -> Transformer:
	var transformer = Transformer.new(in_node, out_node, max_kw)
	transformers.append(transformer)
	in_node.is_transformer = true
	out_node.is_transformer = true
	# Connect the nodes through the transformer
	in_node.connected_nodes.append(out_node)
	out_node.connected_nodes.append(in_node)
	return transformer

func remove_node(node: PowerNode):
	# Remove all connections
	for line in power_lines:
		if line.node_a == node or line.node_b == node:
			power_lines.erase(line)

	for other_node in node.connected_nodes:
		other_node.connected_nodes.erase(node)
		other_node.resistance_to_nodes.erase(node)

	power_nodes.erase(node)

func simulate_power_flow(delta: float):
	# Reset statistics
	total_generation = 0.0
	total_consumption = 0.0
	total_power_loss = 0.0

	# Calculate total generation and consumption
	for node in power_nodes:
		if node.is_generator:
			total_generation += node.power_generated
		if node.is_consumer:
			total_consumption += node.power_consumed

	# Simulate power flow using simplified circuit analysis
	# This uses a basic power flow algorithm
	_calculate_voltage_drops()
	_calculate_power_losses()
	_update_grid_stability()

	# Apply brownout effects if generation < consumption
	if total_generation < total_consumption:
		brownout_active = true
		grid_stability = total_generation / total_consumption if total_consumption > 0 else 0.0
	else:
		brownout_active = false
		grid_stability = 1.0

	grid_efficiency = 1.0 - (total_power_loss / total_generation) if total_generation > 0 else 0.0

func _calculate_voltage_drops():
	# Simplified voltage drop calculation
	# In a real simulation, this would use Kirchhoff's laws and solve a matrix

	for line in power_lines:
		# Only calculate for same voltage level
		if line.node_a.voltage_level == line.node_b.voltage_level:
			# Estimate current based on power flow
			var power_flow = abs(line.node_a.power_generated - line.node_a.power_consumed)
			var voltage = float(line.node_a.voltage_level)

			if voltage > 0:
				var current = (power_flow * 1000.0) / voltage  # Convert kW to W, calculate amps
				line.current_flow = min(current, line.max_current)

				# Voltage drop: V = I * R
				var voltage_drop = line.current_flow * line.resistance

				# Update node voltages
				if line.node_a.is_generator:
					line.node_b.current_voltage = voltage - voltage_drop
				elif line.node_b.is_generator:
					line.node_a.current_voltage = voltage - voltage_drop

func _calculate_power_losses():
	# Power loss in transmission lines: P = I^2 * R
	for line in power_lines:
		var power_loss_watts = (line.current_flow * line.current_flow) * line.resistance
		line.power_loss = power_loss_watts / 1000.0  # Convert to kW
		total_power_loss += line.power_loss

	# Power loss in transformers
	for transformer in transformers:
		var loss = transformer.current_power_throughput * (1.0 - transformer.efficiency)
		total_power_loss += loss

func _update_grid_stability():
	# Grid stability based on voltage variations and load balance
	var voltage_variance = 0.0
	var nodes_checked = 0

	for node in power_nodes:
		if not node.is_generator:
			var nominal_voltage = float(node.voltage_level)
			var variance = abs(node.current_voltage - nominal_voltage) / nominal_voltage
			voltage_variance += variance
			nodes_checked += 1

	if nodes_checked > 0:
		voltage_variance /= nodes_checked
		# Grid is stable if voltage variance is low
		var voltage_stability = max(0.0, 1.0 - voltage_variance)
		grid_stability = min(grid_stability, voltage_stability)

func get_power_at_node(node: PowerNode) -> float:
	# Returns available power at this node considering voltage drop and grid stability
	var base_power = node.power_generated if node.is_generator else 0.0
	return base_power * grid_stability * (node.current_voltage / float(node.voltage_level))

func get_grid_statistics() -> Dictionary:
	return {
		"total_generation_kw": total_generation,
		"total_consumption_kw": total_consumption,
		"total_loss_kw": total_power_loss,
		"efficiency": grid_efficiency,
		"stability": grid_stability,
		"brownout": brownout_active,
		"node_count": power_nodes.size(),
		"line_count": power_lines.size(),
		"transformer_count": transformers.size()
	}

func is_node_powered(node: PowerNode, required_power: float) -> bool:
	# Check if a node has sufficient power and voltage
	if brownout_active and grid_stability < 0.8:
		return false

	var available_power = get_power_at_node(node)
	var voltage_ok = (node.current_voltage / float(node.voltage_level)) > 0.9

	return available_power >= required_power and voltage_ok

# Debug function to visualize the grid
func get_debug_info() -> String:
	var info = "=== ELECTRICAL GRID STATUS ===\n"
	info += "Generation: %.1f kW\n" % total_generation
	info += "Consumption: %.1f kW\n" % total_consumption
	info += "Losses: %.1f kW (%.1f%%)\n" % [total_power_loss, (1.0 - grid_efficiency) * 100.0]
	info += "Stability: %.1f%%\n" % (grid_stability * 100.0)
	info += "Brownout: %s\n" % ("YES" if brownout_active else "NO")
	info += "\nNodes: %d | Lines: %d | Transformers: %d\n" % [power_nodes.size(), power_lines.size(), transformers.size()]
	return info
