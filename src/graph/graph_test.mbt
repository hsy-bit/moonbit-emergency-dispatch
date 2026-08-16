///|
test "Dijkstra and AStar pathfinding parity" {
  let g = DynamicGraph::new()
  let tw = @core.TimeWindow::new(0.0, 100.0, 10.0)

  let n1 = @core.Node::create_depot(1, "Depot 1", 30.0, 120.0, 0.0)
  let n2 = @core.Node::create_disaster_site(
    2,
    "Site A",
    30.1,
    120.0,
    0.0,
    tw,
    @core.UrgencyLevel::High,
    @core.ResourceDemand::empty(),
    100,
  )
  let n3 = @core.Node::create_disaster_site(
    3,
    "Site B",
    30.1,
    120.1,
    0.0,
    tw,
    @core.UrgencyLevel::Medium,
    @core.ResourceDemand::empty(),
    50,
  )

  g.add_node(n1)
  g.add_node(n2)
  g.add_node(n3)

  g.add_bidirectional_road(1, 2, 10.0, 60.0, 0.1)
  g.add_bidirectional_road(2, 3, 10.0, 60.0, 0.1)
  g.add_bidirectional_road(1, 3, 25.0, 80.0, 0.05)

  let truck = @core.Equipment::create_heavy_truck(101, "Truck-1", 1, 5000.0)
  let res_dijkstra = g.dijkstra_shortest_path(
    1,
    3,
    @core.WeatherSeverity::Clear,
    truck,
  )
  let res_astar = g.astar_shortest_path(
    1,
    3,
    @core.WeatherSeverity::Clear,
    truck,
  )

  inspect(res_dijkstra.is_reachable, content="true")
  inspect(res_astar.is_reachable, content="true")
  inspect(
    res_dijkstra.total_time_minutes == res_astar.total_time_minutes,
    content="true",
  )
}

///|
test "Air corridor and drone traversal" {
  let g = DynamicGraph::new()
  let tw = @core.TimeWindow::new(0.0, 100.0, 10.0)
  let n1 = @core.Node::create_depot(1, "Depot 1", 30.0, 120.0, 0.0)
  let n2 = @core.Node::create_disaster_site(
    2,
    "Isolated Peak",
    30.2,
    120.2,
    500.0,
    tw,
    @core.UrgencyLevel::Critical,
    @core.ResourceDemand::empty(),
    20,
  )
  g.add_node(n1)
  g.add_node(n2)

  g.add_air_corridor(1, 2, 20.0)

  let truck = @core.Equipment::create_heavy_truck(101, "Truck-1", 1, 5000.0)
  let drone = @core.Equipment::create_rescue_drone(102, "Drone-1", 1)

  let truck_res = g.dijkstra_shortest_path(
    1,
    2,
    @core.WeatherSeverity::Clear,
    truck,
  )
  let drone_res = g.dijkstra_shortest_path(
    1,
    2,
    @core.WeatherSeverity::Clear,
    drone,
  )

  inspect(truck_res.is_reachable, content="false")
  inspect(drone_res.is_reachable, content="true")
}
