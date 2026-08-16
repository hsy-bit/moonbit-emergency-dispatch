# MoonBit Emergency Equipment Dispatch & Safe Route Optimization Engine

![MoonBit Version](https://img.shields.io/badge/MoonBit-0.10.3%2B-blue)
![License](https://img.shields.io/badge/License-Apache_2.0-green)
![CI](https://github.com/hsy-bit/moonbit-emergency-dispatch/actions/workflows/ci.yml/badge.svg)

> **MoonBit Hackathon 2026 Submission Project**  
> **Project Identifier**: `moonbit-emergency-dispatch`  
> **Project Name**: `MoonBit应急救援装备调度与避险路径优化引擎`

---

## 📌 Project Overview (项目简介)

**MoonBit Emergency Dispatch (`moonbit-emergency-dispatch`)** is an industrial-grade, pure MoonBit algorithmic engine engineered for high-concurrency, multi-objective emergency resource dispatching and evacuation route planning in severe disaster scenarios (earthquakes, flash floods, chemical fires).

Built ground-up in idiomatic MoonBit, the system addresses three core operational research challenges:
1. **Multi-Depot Vehicle Routing with Dynamic Time Windows (MD-VRPTW)**: Solving multi-warehouse, capacity-bounded resource allocation under strict and soft time window penalties.
2. **Multi-Modal Dynamic Road Network Search**: Evaluating dynamic edge impedance, road destruction decay, flood submergence, air corridors, and weather severity (heavy rain, dense fog, typhoons) using A* and Dijkstra algorithms.
3. **3D Pareto Frontier Decision Engine**: Jointly optimizing **Rescue Arrival Time**, **Transportation Route Safety Risk**, and **Equipment Energy/Fuel Consumption** via fast non-dominated sorting (NSGA-II) and TOPSIS multi-criteria decision making.

---

## 🏗 System Architecture & Package Layout

```
moonbit-emergency-dispatch/
├── moon.mod                          # MoonBit module manifest
├── LICENSE                           # Apache-2.0 License
├── .github/workflows/ci.yml          # Automated CI pipeline
├── cmd/
│   └── dispatch/                     # Simulation CLI application
│       ├── main.mbt
│       ├── moon.pkg
│       └── pkg.generated.mbti
├── src/
│   ├── core/                         # Domain primitives & dynamic impedance models
│   │   ├── types.mbt                 # Nodes, demands, time windows
│   │   ├── impedance.mbt             # Dynamic road state, weather factors
│   │   ├── equipment.mbt             # Vehicle specs, explosion-proof levels
│   │   ├── core_test.mbt
│   │   └── pkg.generated.mbti
│   ├── graph/                        # Graph search & multi-modal transport
│   │   ├── dijkstra.mbt              # Dynamic impedance Dijkstra shortest path
│   │   ├── astar.mbt                 # Goal-directed A* with heuristic
│   │   ├── multimodal.mbt            # Air corridor & waterway matrix filter
│   │   ├── graph_test.mbt
│   │   └── pkg.generated.mbti
│   ├── dispatch/                     # MD-VRPTW optimization engine
│   │   ├── problem.mbt               # Route feasibility & constraint checking
│   │   ├── genetic.mbt               # Chromosome representation & OX crossover
│   │   ├── tabu.mbt                  # Tabu Search neighborhood refinement
│   │   ├── hybrid_solver.mbt         # GA-TS Hybrid Metaheuristic Solver
│   │   ├── dispatch_test.mbt
│   │   └── pkg.generated.mbti
│   ├── pareto/                       # 3D Pareto multi-objective engine
│   │   ├── objective.mbt             # 3D objective evaluation & dominance
│   │   ├── nsga2.mbt                 # Fast non-dominated sorting & crowding
│   │   ├── archive.mbt               # Bounded Pareto archive maintenance
│   │   ├── decision.mbt              # TOPSIS multi-criteria decision selector
│   │   ├── pareto_test.mbt
│   │   └── pkg.generated.mbti
│   ├── gis/                          # GIS Spatial Grid & Export Adapter
│   │   ├── h3_grid.mbt               # H3 Spatial Index & bounding box
│   │   ├── geojson.mbt               # GeoJSON topology & route exporter
│   │   ├── gis_test.mbt
│   │   └── pkg.generated.mbti
│   └── spec/                         # Formal Contract Invariants & Specification
│       ├── spec.mbt                  # Invariant assertions & reachability checks
│       ├── spec_test.mbt
│       └── pkg.generated.mbti
└── README.md                         # Technical documentation
```

---

## 🔬 Mathematical Formulation

### 1. Dynamic Edge Impedance & Travel Time
Travel time $T_{ij}(w, e)$ over road segment $(i, j)$ given weather $w$ and equipment profile $e$ is:
$$T_{ij}(w, e) = \frac{d_{ij}}{V_{limit} \cdot \alpha_{damage} \cdot \beta_{weather} \cdot \gamma_{slope}} \times 60 \text{ (mins)}$$

Where:
- $\alpha_{damage} \in \{1.0, 0.75, 0.40, 0.60, 0.0\}$ reflects intact, minor, severe, submerged, or blocked road conditions.
- $\beta_{weather} \in \{1.0, 0.80, 0.65, 0.35\}$ reflects clear, heavy rain, dense fog, or typhoon conditions.

### 2. 3D Pareto Objectives
1. **Rescue Arrival Time Cost ($f_1$)**:
   $$f_1 = \max_{k} \{ \text{Makespan}_k \} + \sum_{i} \text{Penalty}(t_i)$$
2. **Transportation Safety Risk ($f_2$)**:
   $$f_2 = \sum_{(i,j) \in \text{Routes}} d_{ij} \cdot R_{ij} \cdot \mu_{weather} \cdot \nu_{damage}$$
3. **Energy/Fuel Consumption ($f_3$)**:
   $$f_3 = \sum_{k} \sum_{(i,j)} c_{k} \cdot d_{ij} \cdot \left( 1.0 + 0.4 \frac{W_{payload}}{W_{max}} \right)$$

---

## 🚀 Quickstart & Usage

### 1. Prerequisites
Ensure MoonBit toolchain (`0.10.3` / `2026`) is installed.

### 2. Check and Run Tests
```bash
# Type check all targets without warnings
moon check --deny-warn --target all

# Run full automated test suite
moon test

# Format code cleanly
moon fmt --check
```

### 3. Run Simulation Scenarios
```bash
moon run cmd/dispatch
```

**Example Output**:
```text
*****************************************************************
 MoonBit Emergency Equipment Dispatch & Safe Route Optimization  
               Engine Version 0.1.0 (Hackathon Edition)          
*****************************************************************

===============================================================
 [SCENARIO 1] 7.2-Magnitude Mountain Earthquake Rescue Dispatch 
===============================================================
 > Total Fleet Distance: 76 km
 > Max Makespan:         65.14 min
 > Feasible Solution:    true
 > Contract Verified:    true

===============================================================
 [SCENARIO 2] Flash Flood Multi-Modal Rescue & Evacuation     
===============================================================
 > 3D Pareto Objectives evaluated:
    - Arrival Time Cost: 0 min
    - Safety Risk Cost:   35.28
    - Fuel/Energy Cost:   21.60
 > GeoJSON Topology Export Length: 545 bytes
```

---

## 📜 License

Licensed under the [Apache License, Version 2.0](LICENSE).
