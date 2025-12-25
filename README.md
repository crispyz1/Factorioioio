# Realistic Factorio Remake

A realistic factory-building game inspired by Factorio, with emphasis on **complex resource chains** and **realistic electrical grid simulation**.

## 🎮 Game Features

### Realistic Resource Processing Chains

Unlike traditional factory games, this remake features **multi-stage processing** with **mandatory byproduct management**:

#### Iron Production Chain
```
Iron Ore → Crusher → Iron Oxide + Tailings (waste)
Iron Oxide + Coal → Blast Furnace → Pig Iron + Slag + CO2
Pig Iron → Refinery → Iron Plates + Ash
```

#### Copper Production Chain
```
Copper Ore + Water → Crusher → Copper Oxide + Waste Water
Copper Oxide + Coal → Furnace → Copper Plates + SO2
```

#### Steel Production
```
Iron Plates + Coal → Steel Furnace → Steel Plates + CO2 + Slag
```

#### Advanced Chains
- **Aluminum**: Bauxite → Electrolysis Plant → Aluminum + Toxic Sludge (very energy intensive!)
- **Oil Refining**: Crude Oil → Heavy/Light Oil + Petroleum + SO2
- **Plastics**: Petroleum + Coal → Plastic + CO2
- **Nuclear**: Uranium Ore + Acid → U-235 + U-238 + Radioactive Waste

### Realistic Electrical Grid System

The game features a **fully simulated electrical grid** with:

- **Voltage Levels**:
  - 120V (Low) - Small machines
  - 480V (Medium) - Industrial equipment
  - 11kV (High) - Long-distance transmission
  - 220kV (Ultra High) - Very long distance

- **Power Loss**: Transmission lines have resistance, causing I²R losses
- **Voltage Drops**: Distance affects voltage, reducing machine efficiency
- **Transformers**: Step up voltage for efficient long-distance transmission, step down for use (5% efficiency loss)
- **Grid Stability**: Brownouts occur when generation < consumption
- **Power Balance**: Machines stop working during power shortages

### Building Types

#### Mining & Extraction
- **Mining Drill**: Extracts ore from deposits (requires power)

#### Processing Buildings
- **Crusher**: First stage ore processing (produces tailings)
- **Blast Furnace**: High-temperature smelting (produces slag and emissions)
- **Furnace**: Standard smelting
- **Refinery**: Final metal purification
- **Steel Furnace**: Steel production
- **Electrolysis Plant**: Aluminum production (high power consumption!)
- **Chemical Plant**: Oil and chemical processing
- **Centrifuge**: Uranium enrichment

#### Power Generation
- **Burner Generator**: 500 kW, burns coal
- **Solar Panel**: 60 kW peak (day/night cycle)
- **Steam Turbine**: 5 MW (requires steam)
- **Nuclear Reactor**: 40 MW (uses uranium fuel cells, produces radioactive waste)

#### Transportation
- **Transport Belt**: Moves items between buildings
- **Inserter**: (planned) Transfers items between buildings

## 🎯 Core Gameplay Mechanics

### Waste Management
**Critical Feature**: Production buildings will **stop working** if waste storage is full!

You must:
- Build waste processing facilities
- Recycle byproducts into useful materials
- Manage pollution and emissions
- Store or dispose of toxic waste safely

### Power Grid Management
- Connect generators to consumers with power lines
- Monitor voltage drops over long distances
- Use transformers to step up voltage for efficient transmission
- Balance power generation with consumption
- Prevent brownouts that halt production

### Resource Logistics
- Mine raw ores from deposits
- Transport via conveyor belts
- Process through multiple stages
- Handle both outputs AND byproducts
- Optimize factory layouts for efficiency

## 🕹️ Controls

| Key | Action |
|-----|--------|
| `W` `A` `S` `D` | Move player |
| `Mouse Click` | Mine resources (empty hand) or Place building (when selected) |
| `R` | Rotate selected building |
| `1` | Select Mining Drill |
| `2` | Select Transport Belt |
| `3` | Select Crusher |
| `4` | Select Furnace |
| `5` | Select Burner Generator |
| `Backspace` | Deselect building |
| `Enter` | Show electrical grid debug info |
| `Page Up/Down` | Zoom camera |

## 🚀 Getting Started

### Requirements
- **Godot Engine 4.3+** (download from [godotengine.org](https://godotengine.org/))

### How to Run
1. Install Godot 4.3 or later
2. Clone this repository
3. Open the project in Godot
4. Press `F5` or click "Run Project"

### First Steps
1. **Mine basic resources**: Click on ore deposits (iron, copper, coal, stone)
2. **Place a Burner Generator** (key `5`) and add coal to power your factory
3. **Build a Mining Drill** (key `1`) on an ore deposit
4. **Connect with Transport Belts** (key `2`) to move resources
5. **Process ores** through Crushers (key `3`) and Furnaces (key `4`)
6. **⚠️ Warning**: Monitor your power grid and waste storage!

## 📊 Resource Types

### Raw Ores
- Iron Ore
- Copper Ore
- Coal
- Stone
- Uranium Ore
- Bauxite Ore

### Intermediate Materials
- Iron Oxide, Copper Oxide
- Pig Iron
- Iron/Copper/Steel/Aluminum Plates

### Byproducts & Waste ⚠️
- **Slag** (from smelting)
- **Tailings** (from crushing)
- **Ash** (from refining)
- **CO2** (from burning/smelting)
- **SO2** (sulfur dioxide from copper)
- **Waste Water** (from ore processing)
- **Toxic Sludge** (from aluminum)
- **Radioactive Waste** (from nuclear)

### Advanced Materials
- Electronic Circuits
- Advanced Circuits
- Processing Units
- Plastic
- Batteries
- Uranium Fuel Cells

## 🔬 Technical Details

### Electrical Grid Simulation
The game uses a simplified circuit simulation model:
- **Power flow**: Calculated using voltage and current
- **Resistance**: ~0.02Ω per meter for copper cables
- **Losses**: P = I²R for transmission lines
- **Voltage drop**: V = IR across distance
- **Stability**: Affected by load balance and voltage variance

### Production System
- Recipes define inputs, outputs, and byproducts
- Processing time varies by complexity (3-20 seconds)
- Energy requirements range from 100kW to 1200kW
- Pollution generation affects environment (future feature)

## 🎯 Design Goals

This remake aims to:
1. **Realistic complexity**: Multi-stage processing with unavoidable byproducts
2. **Engineering challenges**: Power grid management with real physics
3. **Strategic planning**: Balance efficiency, logistics, and waste management
4. **Educational value**: Learn about real industrial processes
5. **Problem solving**: Optimize complex production chains

## 🔮 Future Enhancements

Planned features:
- [ ] Inserters and smart logistics
- [ ] Fluid pipes and pressure systems
- [ ] Water management and cooling systems
- [ ] Pollution and environmental impact
- [ ] Research and technology tree
- [ ] Waste recycling facilities
- [ ] Advanced power management (capacitors, accumulators)
- [ ] Rail transport system
- [ ] Multiplayer support
- [ ] Save/load system
- [ ] Building blueprints
- [ ] Enemies and combat (optional)

## 📝 License

This project is a fan remake created for educational purposes. Factorio is a trademark of Wube Software.

## 🤝 Contributing

This is an open-source educational project. Contributions are welcome!

## 💡 Tips for New Players

1. **Start small**: Build one production chain at a time
2. **Power first**: Always ensure sufficient power generation
3. **Watch the waste**: Check waste storage regularly
4. **Short distances**: Keep generators close to consumers initially
5. **Plan ahead**: Leave room for expansion
6. **Transformers later**: Once you understand basics, use transformers for long-distance power
7. **Monitor the grid**: Press Enter to see detailed electrical statistics

---

**Enjoy building your realistic factory! ⚙️🔌**
