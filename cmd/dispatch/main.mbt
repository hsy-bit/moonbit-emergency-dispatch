///|
fn run_earthquake_scenario() -> Unit {
  println("===============================================================")
  println(" [SCENARIO 1] 7.2-Magnitude Mountain Earthquake Rescue Dispatch ")
  println("===============================================================")

  let graph = @graph.DynamicGraph::new()

  let d1 = @core.Node::create_depot(
    1, "Provincial Reserve Depot A", 30.00, 103.00, 550.0,
  )
  let d2 = @core.Node::create_depot(
    2, "Municipal Emergency Base B", 30.20, 103.50, 620.0,
  )

  let tw_critical = @core.TimeWindow::new(0.0, 120.0, 30.0)
  let tw_high = @core.TimeWindow::new(0.0, 240.0, 60.0)

  let s1 = @core.Node::create_disaster_site(
    101,
    "Wenchuan Valley Epicenter",
    30.40,
    103.20,
    1200.0,
    tw_critical,
    @core.UrgencyLevel::Critical,
    {
      medical_kits: 150,
      heavy_machinery: 4,
      life_boats: 0,
      drones: 2,
      food_water_tons: 5.0,
    },
    1200,
  )

  let s2 = @core.Node::create_disaster_site(
    102,
    "Yingxiu Town Landslide Zone",
    30.35,
    103.40,
    980.0,
    tw_high,
    @core.UrgencyLevel::High,
    {
      medical_kits: 80,
      heavy_machinery: 2,
      life_boats: 0,
      drones: 1,
      food_water_tons: 3.0,
    },
    650,
  )

  let sh1 = @core.Node::create_shelter(
    201, "Red Cross Field Hospital", 30.10, 103.10, 520.0, 2000,
  )

  graph.add_node(d1)
  graph.add_node(d2)
  graph.add_node(s1)
  graph.add_node(s2)
  graph.add_node(sh1)

  graph.add_bidirectional_road(1, 101, 45.0, 60.0, 0.4)
  graph.add_bidirectional_road(1, 102, 38.0, 70.0, 0.2)
  graph.add_bidirectional_road(2, 102, 25.0, 80.0, 0.1)
  graph.add_bidirectional_road(101, 102, 20.0, 40.0, 0.6)
  graph.add_bidirectional_road(101, 201, 35.0, 60.0, 0.3)

  graph.update_road_condition(1, 101, @core.RoadCondition::SevereDamage)

  let truck1 = @core.Equipment::create_heavy_truck(
    1, "Heavy Digger Transport #1", 1, 8000.0,
  )
  let truck2 = @core.Equipment::create_heavy_truck(
    2, "Medical Rescue Vehicle #2", 2, 5000.0,
  )

  let problem = @dsp.VRPTWProblem::new(
    graph,
    [d1, d2],
    [s1, s2],
    [truck1, truck2],
    @core.WeatherSeverity::Clear,
  )

  let config = @dsp.HybridSolverConfig::default_config()
  let plan = problem.solve_hybrid(config)

  println(
    " > Total Fleet Distance: " +
    plan.total_fleet_distance_km.to_string() +
    " km",
  )
  println(
    " > Max Makespan:         " + plan.max_makespan_minutes.to_string() + " min",
  )
  println(" > Feasible Solution:    " + plan.is_feasible_solution.to_string())

  let contract_check = @spec.verify_dispatch_contract(problem, plan)
  println(
    " > Contract Verified:    " +
    contract_check.is_reachable_verified.to_string(),
  )
}

///|
fn run_flood_scenario() -> Unit {
  println("===============================================================")
  println(" [SCENARIO 2] Flash Flood Multi-Modal Rescue & Evacuation     ")
  println("===============================================================")

  let graph = @graph.DynamicGraph::new()

  let d1 = @core.Node::create_depot(
    1, "Flood Response Dock", 29.80, 106.50, 200.0,
  )
  let tw = @core.TimeWindow::new(0.0, 180.0, 20.0)

  let s1 = @core.Node::create_disaster_site(
    101,
    "Submerged Island Village",
    29.90,
    106.60,
    190.0,
    tw,
    @core.UrgencyLevel::Critical,
    {
      medical_kits: 40,
      heavy_machinery: 0,
      life_boats: 5,
      drones: 2,
      food_water_tons: 2.0,
    },
    300,
  )

  graph.add_node(d1)
  graph.add_node(s1)

  graph.add_waterway(1, 101, 15.0)
  graph.add_air_corridor(1, 101, 12.0)

  let boat = @core.Equipment::create_amphibious_boat(
    10, "Amphibious Lifeboat #10", 1,
  )
  let drone = @core.Equipment::create_rescue_drone(
    11, "AeroDelivery Drone #11", 1,
  )

  let problem = @dsp.VRPTWProblem::new(
    graph,
    [d1],
    [s1],
    [boat, drone],
    @core.WeatherSeverity::RainHeavy,
  )

  let config = @dsp.HybridSolverConfig::default_config()
  let plan = problem.solve_hybrid(config)

  let obj = @pareto.evaluate_plan_objective(plan, problem)
  println(" > 3D Pareto Objectives evaluated:")
  println(
    "    - Arrival Time Cost: " + obj.arrival_time_cost.to_string() + " min",
  )
  println("    - Safety Risk Cost:   " + obj.safety_risk_cost.to_string())
  println("    - Fuel/Energy Cost:   " + obj.energy_fuel_cost.to_string())

  let geojson = @gis.export_graph_geojson(graph)
  println(
    " > GeoJSON Topology Export Length: " +
    geojson.length().to_string() +
    " bytes",
  )
}

///|
fn run_chemical_hazmat_scenario() -> Unit {
  println("===============================================================")
  println(" [SCENARIO 3] Chemical Plant Explosion & Toxic Gas Leak Crisis ")
  println("===============================================================")

  let graph = @graph.DynamicGraph::new()
  let d1 = @core.Node::create_depot(
    1, "Hazmat Response Base", 31.00, 121.00, 10.0,
  )
  let tw = @core.TimeWindow::new(0.0, 90.0, 15.0)

  let s1 = @core.Node::create_disaster_site(
    301,
    "Ethylene Plant Core Fire Zone",
    31.10,
    121.15,
    15.0,
    tw,
    @core.UrgencyLevel::Critical,
    {
      medical_kits: 100,
      heavy_machinery: 1,
      life_boats: 0,
      drones: 1,
      food_water_tons: 1.0,
    },
    500,
  )

  graph.add_node(d1)
  graph.add_node(s1)
  graph.add_bidirectional_road(1, 301, 18.0, 80.0, 0.5)

  let ex_veh = @core.Equipment::create_ex_proof_vehicle(
    99, "Ex-Proof Chemical Tanker #99", 1,
  )
  let problem = @dsp.VRPTWProblem::new(
    graph,
    [d1],
    [s1],
    [ex_veh],
    @core.WeatherSeverity::FogDense,
  )

  let plan = problem.solve_alns(@dsp.ALNSConfig::default_config())
  let safety_pass = @spec.verify_hazmat_safety_contract(problem, plan, [301])

  println(
    " > ALNS Solver Fleet Distance: " +
    plan.total_fleet_distance_km.to_string() +
    " km",
  )
  println(" > Explosion Proof Safety Verified: " + safety_pass.to_string())
}

///|
fn main {
  println("*****************************************************************")
  println(" MoonBit Emergency Equipment Dispatch & Safe Route Optimization  ")
  println("               Engine Version 0.1.0 (Hackathon Edition)          ")
  println("*****************************************************************")
  println("")
  run_earthquake_scenario()
  println("")
  run_flood_scenario()
  println("")
  run_chemical_hazmat_scenario()
  println("")
  println(">> All 3 emergency dispatch scenarios completed successfully!")
}
