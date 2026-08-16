///|
/// Heuristic travel time estimation (minutes) from node `u` to target `target_node`.
pub fn DynamicGraph::heuristic_time(
  self : DynamicGraph,
  u_id : Int,
  target_id : Int,
  max_speed_kph : Double,
) -> Double {
  let u_node = match self.nodes.get(u_id) {
    Some(n) => n
    None => return 0.0
  }
  let t_node = match self.nodes.get(target_id) {
    Some(n) => n
    None => return 0.0
  }
  let dist = u_node.distance_km(t_node)
  let speed = if max_speed_kph > 0.0 { max_speed_kph } else { 80.0 }
  dist / speed * 60.0
}

///|
/// Perform A* algorithm path search for fast goal-directed pathfinding.
pub fn DynamicGraph::astar_shortest_path(
  self : DynamicGraph,
  start_id : Int,
  target_id : Int,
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

  let g_score : Map[Int, Double] = Map([])
  let f_score : Map[Int, Double] = Map([])
  let dist_km : Map[Int, Double] = Map([])
  let dist_risk : Map[Int, Double] = Map([])
  let parent : Map[Int, Int] = Map([])
  let open_set : Map[Int, Bool] = Map([])

  g_score.set(start_id, 0.0)
  let h_start = self.heuristic_time(
    start_id,
    target_id,
    equipment.max_speed_kph,
  )
  f_score.set(start_id, h_start)
  open_set.set(start_id, true)
  dist_km.set(start_id, 0.0)
  dist_risk.set(start_id, 0.0)

  for ;; {
    let mut current = -1
    let mut min_f = 1000000000.0

    for node_id, _ in open_set {
      let f = match f_score.get(node_id) {
        Some(val) => val
        None => 1000000000.0
      }
      if f < min_f {
        min_f = f
        current = node_id
      }
    }

    if current == -1 {
      break
    }

    if current == target_id {
      break
    }

    open_set.remove(current)

    let current_g = match g_score.get(current) {
      Some(g) => g
      None => 1000000000.0
    }
    let current_k = match dist_km.get(current) {
      Some(k) => k
      None => 0.0
    }
    let current_r = match dist_risk.get(current) {
      Some(r) => r
      None => 0.0
    }

    let edges = match self.adj_list.get(current) {
      Some(e) => e
      None => []
    }

    for edge in edges {
      let edge_t = edge.travel_time_minutes(
        weather,
        equipment.is_amphibious,
        equipment.is_drone,
      )
      if edge_t >= 1000000000.0 {
        continue
      }

      let neighbor = edge.to_node
      let tentative_g = current_g + edge_t

      let old_g = match g_score.get(neighbor) {
        Some(g) => g
        None => 1000000000.0
      }

      if tentative_g < old_g {
        parent.set(neighbor, current)
        g_score.set(neighbor, tentative_g)
        let h = self.heuristic_time(
          neighbor,
          target_id,
          equipment.max_speed_kph,
        )
        f_score.set(neighbor, tentative_g + h)
        dist_km.set(neighbor, current_k + edge.base_distance_km)
        dist_risk.set(neighbor, current_r + edge.traversal_risk_cost(weather))
        open_set.set(neighbor, true)
      }
    }
  }

  let final_g = match g_score.get(target_id) {
    Some(g) => g
    None => 1000000000.0
  }

  if final_g >= 1000000000.0 {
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
    total_time_minutes: final_g,
    total_risk_cost: match dist_risk.get(target_id) {
      Some(r) => r
      None => 0.0
    },
    is_reachable: true,
  }
}
