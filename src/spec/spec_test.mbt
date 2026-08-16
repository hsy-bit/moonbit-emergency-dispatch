///|
test "Contract verification for valid dispatch plan" {
  let g = @graph.DynamicGraph::new()
  let tw = @core.TimeWindow::new(0.0, 300.0, 30.0)

  let depot = @core.Node::create_depot(1, "Central Depot", 30.0, 120.0, 0.0)
  let demand : @core.ResourceDemand = {
    medical_kits: 10,
    heavy_machinery: 0,
    life_boats: 0,
    drones: 0,
    food_water_tons: 0.2,
  }
  let site = @core.Node::create_disaster_site(
    2,
    "Site A",
    30.05,
    120.05,
    0.0,
    tw,
    @core.UrgencyLevel::High,
    demand,
    50,
  )

  g.add_node(depot)
  g.add_node(site)
  g.add_bidirectional_road(1, 2, 10.0, 60.0, 0.1)

  let truck = @core.Equipment::create_heavy_truck(101, "Truck-1", 1, 3000.0)
  let problem = @dispatch.VRPTWProblem::new(
    g,
    [depot],
    [site],
    [truck],
    @core.WeatherSeverity::Clear,
  )

  let route = problem.evaluate_route(truck, [2])
  let plan : @dispatch.DispatchPlan = {
    routes: [route],
    total_fleet_distance_km: route.total_distance_km,
    max_makespan_minutes: route.total_travel_time,
    total_penalty_score: 0.0,
    unserved_sites: [],
    is_feasible_solution: true,
  }

  let contract_res = verify_dispatch_contract(problem, plan)
  inspect(contract_res.is_reachable_verified, content="true")
  inspect(contract_res.is_payload_bounded, content="true")
}
