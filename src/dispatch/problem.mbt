///|
/// A single vehicle dispatch route starting from a depot, visiting a sequence of disaster nodes, and returning.
pub(all) struct VehicleRoute {
  equipment_id : Int // Assigned equipment vehicle unit ID
  depot_id : Int // Origin and return depot node ID
  visit_sequence : Array[Int] // Sequence of visited disaster node IDs
  arrival_times : Array[Double] // Calculated arrival time (mins) at each node
  total_distance_km : Double // Total route physical distance
  total_travel_time : Double // Cumulative travel time (minutes)
  total_payload_kg : Double // Loaded cargo payload
  time_window_penalty : Double // Penalty score for delayed arrival
  is_valid : Bool // True if route satisfies hard capacity and reachability constraints
} derive(Eq, Debug)

///|
/// Multi-Depot Vehicle Routing Problem with Time Windows (MD-VRPTW) problem instance.
pub(all) struct VRPTWProblem {
  graph : @graph.DynamicGraph // Topological network graph
  depots : Array[@core.Node] // Array of depot nodes
  disaster_sites : Array[@core.Node] // Array of demand disaster sites
  fleet : Array[@core.Equipment] // Available equipment fleet
  weather : @core.WeatherSeverity // Environmental weather condition
} derive(Debug)

///|
/// Construct a new MD-VRPTW problem instance.
pub fn VRPTWProblem::new(
  graph : @graph.DynamicGraph,
  depots : Array[@core.Node],
  disaster_sites : Array[@core.Node],
  fleet : Array[@core.Equipment],
  weather : @core.WeatherSeverity,
) -> VRPTWProblem {
  { graph, depots, disaster_sites, fleet, weather }
}

///|
/// Evaluate schedule feasibility and compute arrival times and penalties for a vehicle route.
pub fn VRPTWProblem::evaluate_route(
  self : VRPTWProblem,
  equipment : @core.Equipment,
  visit_nodes : Array[Int],
) -> VehicleRoute {
  let depot_id = equipment.home_depot_id
  if visit_nodes.length() == 0 {
    return {
      equipment_id: equipment.id,
      depot_id,
      visit_sequence: [],
      arrival_times: [],
      total_distance_km: 0.0,
      total_travel_time: 0.0,
      total_payload_kg: 0.0,
      time_window_penalty: 0.0,
      is_valid: true,
    }
  }

  let mut current_node = depot_id
  let mut current_time = equipment.available_time
  let mut total_dist = 0.0
  let mut total_penalty = 0.0
  let arrival_times = Array::new()
  let mut total_payload = 0.0
  let mut valid = true

  let len = visit_nodes.length()
  let mut i = 0

  while i < len {
    let target = visit_nodes[i]
    let target_node = match self.graph.nodes.get(target) {
      Some(n) => n
      None => {
        valid = false
        break
      }
    }

    let path_res = self.graph.dijkstra_shortest_path(
      current_node,
      target,
      self.weather,
      equipment,
    )
    if !path_res.is_reachable {
      valid = false
      break
    }

    total_dist = total_dist + path_res.total_distance_km
    current_time = current_time + path_res.total_time_minutes

    if current_time < target_node.time_window.earliest {
      current_time = target_node.time_window.earliest
    }

    arrival_times.push(current_time)

    let p = target_node.time_window.penalty(current_time)
    total_penalty = total_penalty + p

    let site_demand_kg = Double::from_int(target_node.demand.medical_kits) *
      10.0 +
      Double::from_int(target_node.demand.heavy_machinery) * 1500.0 +
      Double::from_int(target_node.demand.life_boats) * 400.0 +
      target_node.demand.food_water_tons * 1000.0
    total_payload = total_payload + site_demand_kg

    current_node = target
    i = i + 1
  }

  if total_payload > equipment.max_payload_kg && equipment.max_payload_kg > 0.0 {
    valid = false
  }

  if valid {
    let return_res = self.graph.dijkstra_shortest_path(
      current_node,
      depot_id,
      self.weather,
      equipment,
    )
    if !return_res.is_reachable {
      valid = false
    } else {
      total_dist = total_dist + return_res.total_distance_km
      current_time = current_time + return_res.total_time_minutes
    }
  }

  {
    equipment_id: equipment.id,
    depot_id,
    visit_sequence: visit_nodes,
    arrival_times,
    total_distance_km: total_dist,
    total_travel_time: current_time - equipment.available_time,
    total_payload_kg: total_payload,
    time_window_penalty: total_penalty,
    is_valid: valid,
  }
}
