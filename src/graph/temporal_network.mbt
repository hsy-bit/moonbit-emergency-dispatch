///|
/// Dynamic time window during which a road segment is temporarily closed due to active debris or flash flooding.
pub(all) struct TemporalRoadClosure {
  from_node : Int // Origin node ID
  to_node : Int // Destination node ID
  start_time_min : Double // Start time of closure in minutes from disaster onset
  end_time_min : Double // End time of closure in minutes
} derive(Eq, Debug)

///|
/// Time-expanded graph network model maintaining dynamic schedule dependent road closures.
pub(all) struct TemporalNetwork {
  graph : DynamicGraph // Base graph topology
  closures : Array[TemporalRoadClosure] // Schedule of active road closures
} derive(Debug)

///|
/// Construct a new temporal network wrapper.
pub fn TemporalNetwork::new(graph : DynamicGraph) -> TemporalNetwork {
  { graph, closures: [] }
}

///|
/// Register a dynamic temporal road closure.
pub fn TemporalNetwork::add_closure(
  self : TemporalNetwork,
  closure : TemporalRoadClosure,
) -> Unit {
  self.closures.push(closure)
}

///|
/// Check whether a road segment is passable at a specific departure timestamp.
pub fn TemporalNetwork::is_edge_open_at(
  self : TemporalNetwork,
  u : Int,
  v : Int,
  departure_time : Double,
) -> Bool {
  let len = self.closures.length()
  let mut i = 0
  while i < len {
    let c = self.closures[i]
    if c.from_node == u && c.to_node == v {
      if departure_time >= c.start_time_min && departure_time <= c.end_time_min {
        return false
      }
    }
    i = i + 1
  }
  true
}

///|
/// Compute time-dependent shortest path considering dynamic closure schedule windows.
pub fn TemporalNetwork::time_dependent_shortest_path(
  self : TemporalNetwork,
  start_id : Int,
  target_id : Int,
  departure_time : Double,
  weather : @core.WeatherSeverity,
  equipment : @core.Equipment,
) -> PathResult {
  if start_id == target_id {
    return {
      path_nodes: [start_id],
      total_distance_km: 0.0,
      total_time_minutes: 0.0,
      total_risk_cost: 0.0,
      is_reachable: true,
    }
  }

  let dist_time : Map[Int, Double] = Map([])
  let dist_km : Map[Int, Double] = Map([])
  let dist_risk : Map[Int, Double] = Map([])
  let parent : Map[Int, Int] = Map([])
  let visited : Map[Int, Bool] = Map([])

  dist_time.set(start_id, departure_time)
  dist_km.set(start_id, 0.0)
  dist_risk.set(start_id, 0.0)

  for ;; {
    let mut min_node = -1
    let mut min_val = 1000000000.0

    for node_id, t in dist_time {
      let is_v = match visited.get(node_id) {
        Some(b) => b
        None => false
      }
      if !is_v && t < min_val {
        min_val = t
        min_node = node_id
      }
    }

    if min_node == -1 || min_node == target_id {
      break
    }

    visited.set(min_node, true)

    let current_t = min_val
    let current_k = match dist_km.get(min_node) {
      Some(k) => k
      None => 0.0
    }
    let current_r = match dist_risk.get(min_node) {
      Some(r) => r
      None => 0.0
    }

    let edges = match self.graph.adj_list.get(min_node) {
      Some(e) => e
      None => []
    }
    for edge in edges {
      let is_open = self.is_edge_open_at(
        edge.from_node,
        edge.to_node,
        current_t,
      )
      if !is_open {
        continue
      }

      let edge_t = edge.travel_time_minutes(
        weather,
        equipment.is_amphibious,
        equipment.is_drone,
      )
      if edge_t >= 1000000000.0 {
        continue
      }

      let next_node = edge.to_node
      let new_t = current_t + edge_t
      let old_t = match dist_time.get(next_node) {
        Some(t) => t
        None => 1000000000.0
      }

      if new_t < old_t {
        dist_time.set(next_node, new_t)
        dist_km.set(next_node, current_k + edge.base_distance_km)
        dist_risk.set(next_node, current_r + edge.traversal_risk_cost(weather))
        parent.set(next_node, min_node)
      }
    }
  }

  let final_t = match dist_time.get(target_id) {
    Some(t) => t
    None => 1000000000.0
  }
  if final_t >= 1000000000.0 {
    return PathResult::none_path()
  }

  let path = Array::new()
  let mut curr = target_id
  path.push(curr)
  while curr != start_id {
    match parent.get(curr) {
      Some(p) => {
        path.push(p)
        curr = p
      }
      None => break
    }
  }

  let rev_path = Array::new()
  let len = path.length()
  let mut idx = len - 1
  while idx >= 0 {
    rev_path.push(path[idx])
    idx = idx - 1
  }

  {
    path_nodes: rev_path,
    total_distance_km: match dist_km.get(target_id) {
      Some(k) => k
      None => 0.0
    },
    total_time_minutes: final_t - departure_time,
    total_risk_cost: match dist_risk.get(target_id) {
      Some(r) => r
      None => 0.0
    },
    is_reachable: true,
  }
}
