///|
test "TimeWindow feasible and penalty" {
  let tw = TimeWindow::new(10.0, 60.0, 30.0)
  inspect(tw.is_feasible(30.0), content="true")
  inspect(tw.is_feasible(5.0), content="false")
  inspect(tw.is_feasible(70.0), content="false")

  inspect(tw.penalty(50.0), content="0")
  let p1 = tw.penalty(70.0)
  inspect(p1 > 0.0, content="true")
}

///|
test "Node distance computation" {
  let n1 = Node::create_depot(1, "Main Depot", 30.000, 120.000, 50.0)
  let n2 = Node::create_shelter(2, "North Shelter", 30.050, 120.050, 100.0, 500)
  let dist = n1.distance_km(n2)
  inspect(dist > 5.0 && dist < 10.0, content="true")
}

///|
test "EdgeImpedance effective speed under weather and damage" {
  let edge = EdgeImpedance::new_road(1, 2, 10.0, 60.0, 0.2)
  let speed_clear = edge.effective_speed(WeatherSeverity::Clear, false, false)
  inspect(speed_clear, content="60")

  let speed_rain = edge.effective_speed(
    WeatherSeverity::RainHeavy,
    false,
    false,
  )
  inspect(speed_rain < speed_clear, content="true")
}

///|
test "Equipment energy consumption" {
  let truck = Equipment::create_heavy_truck(101, "Truck-1", 1, 5000.0)
  let energy_empty = truck.compute_energy_consumed(100.0, 0.0)
  let energy_full = truck.compute_energy_consumed(100.0, 5000.0)
  inspect(energy_full > energy_empty, content="true")
}
