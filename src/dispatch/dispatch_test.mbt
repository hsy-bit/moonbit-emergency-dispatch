///|
test "Chromosome OX crossover preserves length and uniqueness" {
  let p1 : Chromosome = { genes: [1, 2, 3, 4, 5], fitness: 0.0 }
  let p2 : Chromosome = { genes: [5, 4, 3, 2, 1], fitness: 0.0 }
  let child = Chromosome::ox_crossover(p1, p2, 1, 3)

  inspect(child.genes.length(), content="5")
  let seen : Map[Int, Bool] = Map([])
  let mut all_unique = true
  let mut i = 0
  while i < child.genes.length() {
    let g = child.genes[i]
    let is_s = match seen.get(g) {
      Some(b) => b
      None => false
    }
    if is_s {
      all_unique = false
    }
    seen.set(g, true)
    i = i + 1
  }
  inspect(all_unique, content="true")
}

///|
test "Hybrid VRPTW solver produces valid dispatch routes" {
  let g = @graph.DynamicGraph::new()
  let tw = @core.TimeWindow::new(0.0, 300.0, 30.0)

  let depot = @core.Node::create_depot(1, "Central Depot", 30.0, 120.0, 0.0)
  let demand1 : @core.ResourceDemand = {
    medical_kits: 10,
    heavy_machinery: 0,
    life_boats: 0,
    drones: 0,
    food_water_tons: 0.5,
  }
  let demand2 : @core.ResourceDemand = {
    medical_kits: 20,
    heavy_machinery: 0,
    life_boats: 0,
    drones: 0,
    food_water_tons: 1.0,
  }

  let site1 = @core.Node::create_disaster_site(
    2,
    "Site A",
    30.05,
    120.05,
    0.0,
    tw,
    @core.UrgencyLevel::High,
    demand1,
    100,
  )
  let site2 = @core.Node::create_disaster_site(
    3,
    "Site B",
    30.10,
    120.10,
    0.0,
    tw,
    @core.UrgencyLevel::Medium,
    demand2,
    150,
  )

  g.add_node(depot)
  g.add_node(site1)
  g.add_node(site2)

  g.add_bidirectional_road(1, 2, 10.0, 60.0, 0.1)
  g.add_bidirectional_road(1, 3, 20.0, 60.0, 0.1)
  g.add_bidirectional_road(2, 3, 12.0, 60.0, 0.1)

  let truck1 = @core.Equipment::create_heavy_truck(101, "Truck-1", 1, 3000.0)
  let truck2 = @core.Equipment::create_heavy_truck(102, "Truck-2", 1, 3000.0)

  let problem = VRPTWProblem::new(
    g,
    [depot],
    [site1, site2],
    [truck1, truck2],
    @core.WeatherSeverity::Clear,
  )

  let config = HybridSolverConfig::default_config()
  let plan = problem.solve_hybrid(config)

  inspect(plan.routes.length() > 0, content="true")
  inspect(plan.is_feasible_solution, content="true")
}
