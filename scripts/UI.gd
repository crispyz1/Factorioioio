extends CanvasLayer

# UI overlay showing inventory, stats, and building info

@onready var game_manager: Node
var update_timer: float = 0.0

func _ready():
	game_manager = get_node("/root/Main/GameManager")

func _process(delta):
	update_timer += delta

	# Update UI every 0.5 seconds
	if update_timer >= 0.5:
		_update_ui()
		update_timer = 0.0

func _update_ui():
	queue_redraw()

func _draw():
	if not game_manager:
		return

	var font = ThemeDB.fallback_font
	var font_size = 14
	var y_pos = 10

	# Draw title
	draw_string(font, Vector2(10, y_pos), "REALISTIC FACTORIO REMAKE", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
	y_pos += 30

	# Draw electrical grid stats
	var grid_stats = game_manager.electrical_grid.get_grid_statistics()
	draw_string(font, Vector2(10, y_pos), "=== POWER GRID ===", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.YELLOW)
	y_pos += 20

	draw_string(font, Vector2(10, y_pos), "Generation: %.1f kW" % grid_stats["total_generation_kw"], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.GREEN)
	y_pos += 18

	draw_string(font, Vector2(10, y_pos), "Consumption: %.1f kW" % grid_stats["total_consumption_kw"], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.ORANGE)
	y_pos += 18

	draw_string(font, Vector2(10, y_pos), "Losses: %.1f kW" % grid_stats["total_loss_kw"], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.RED)
	y_pos += 18

	var efficiency_color = Color.GREEN if grid_stats["efficiency"] > 0.9 else Color.ORANGE
	draw_string(font, Vector2(10, y_pos), "Efficiency: %.1f%%" % (grid_stats["efficiency"] * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, efficiency_color)
	y_pos += 18

	var stability_color = Color.GREEN if grid_stats["stability"] > 0.9 else (Color.ORANGE if grid_stats["stability"] > 0.7 else Color.RED)
	draw_string(font, Vector2(10, y_pos), "Stability: %.1f%%" % (grid_stats["stability"] * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, stability_color)
	y_pos += 18

	if grid_stats["brownout"]:
		draw_string(font, Vector2(10, y_pos), "⚠ BROWNOUT ACTIVE ⚠", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.RED)
		y_pos += 18

	y_pos += 10

	# Draw inventory
	draw_string(font, Vector2(10, y_pos), "=== INVENTORY ===", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.YELLOW)
	y_pos += 20

	var inventory_items = 0
	for resource_type in game_manager.player_inventory:
		var count = game_manager.player_inventory[resource_type]
		if count > 0:
			var resource_name = ResourceDefinitions.get_resource_name(resource_type)
			draw_string(font, Vector2(10, y_pos), "%s: %d" % [resource_name, count], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
			y_pos += 18
			inventory_items += 1

			if inventory_items >= 15:  # Limit display
				draw_string(font, Vector2(10, y_pos), "... and more", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.GRAY)
				break

	# Draw controls on the right side
	var screen_width = get_viewport().get_visible_rect().size.x
	var controls_x = screen_width - 300
	y_pos = 10

	draw_string(font, Vector2(controls_x, y_pos), "=== CONTROLS ===", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.YELLOW)
	y_pos += 20

	var controls = [
		"WASD - Move",
		"Mouse - Click to mine/place",
		"R - Rotate building",
		"1 - Mining Drill",
		"2 - Transport Belt",
		"3 - Crusher",
		"4 - Furnace",
		"5 - Burner Generator",
		"Backspace - Deselect",
		"Enter - Grid Debug",
		"PgUp/PgDn - Zoom",
	]

	for control in controls:
		draw_string(font, Vector2(controls_x, y_pos), control, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.LIGHT_GRAY)
		y_pos += 18

	# Draw building recipes at bottom
	y_pos = get_viewport().get_visible_rect().size.y - 200
	draw_string(font, Vector2(controls_x, y_pos), "=== KEY RECIPES ===", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.YELLOW)
	y_pos += 20

	var recipe_info = [
		"Iron: Ore → Crusher → Blast Furnace → Refinery",
		"⚠ Produces: Slag, CO2, Ash",
		"",
		"Copper: Ore + Water → Crusher → Furnace",
		"⚠ Produces: Waste Water, SO2",
		"",
		"Power: Coal → Burner Generator",
		"Tip: Manage waste or production stops!",
	]

	for info in recipe_info:
		var color = Color.RED if info.begins_with("⚠") else Color.LIGHT_GRAY
		draw_string(font, Vector2(controls_x, y_pos), info, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)
		y_pos += 16
