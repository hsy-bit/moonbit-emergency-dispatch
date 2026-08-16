///|
/// Bidirectional A* pathfinder for accelerated dual-frontier shortest path search.
pub fn DynamicGraph::bidirectional_astar_path(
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

  let g_forward : Map[Int, Double] = Map([])
  let g_backward : Map[Int, Double] = Map([])
  let parent_forward : Map[Int, Int] = Map([])
  let parent_backward : Map[Int, Int] = Map([])
  let open_forward : Map[Int, Bool] = Map([])
  let open_backward : Map[Int, Bool] = Map([])

  g_forward.set(start_id, 0.0)
  open_forward.set(start_id, true)

  g_backward.set(target_id, 0.0)
  open_backward.set(target_id, true)

  let mut meeting_node = -1
  let mut best_total_time = 1000000000.0

  for ;; {
    if open_forward.is_empty() || open_backward.is_empty() {
      break
    }

    let mut curr_f = -1
    let mut min_f = 1000000000.0
    for node_id, _ in open_forward {
      let gf = match g_forward.get(node_id) {
        Some(g) => g
        None => 1000000000.0
      }
      let hf = self.heuristic_time(node_id, target_id, equipment.max_speed_kph)
      if gf + hf < min_f {
        min_f = gf + hf
        curr_f = node_id
      }
    }

    if curr_f == -1 {
      break
    }

    open_forward.remove(curr_f)

    let curr_g_f = match g_forward.get(curr_f) {
      Some(g) => g
      None => 1000000000.0
    }
    let gb_at_f = match g_backward.get(curr_f) {
      Some(g) => g
      None => -1.0
    }
    if gb_at_f >= 0.0 {
      let candidate_total = curr_g_f + gb_at_f
      if candidate_total < best_total_time {
        best_total_time = candidate_total
        meeting_node = curr_f
        break
      }
    }

    let edges_f = match self.adj_list.get(curr_f) {
      Some(e) => e
      None => []
    }
    for edge in edges_f {
      let t = edge.travel_time_minutes(
        weather,
        equipment.is_amphibious,
        equipment.is_drone,
      )
      if t >= 1000000000.0 {
        continue
      }
      let neighbor = edge.to_node
      let new_g = curr_g_f + t
      let old_g = match g_forward.get(neighbor) {
        Some(g) => g
        None => 1000000000.0
      }
      if new_g < old_g {
        g_forward.set(neighbor, new_g)
        parent_forward.set(neighbor, curr_f)
        open_forward.set(neighbor, true)
      }
    }

    let mut curr_b = -1
    let mut min_b = 1000000000.0
    for node_id, _ in open_backward {
      let gb = match g_backward.get(node_id) {
        Some(g) => g
        None => 1000000000.0
      }
      let hb = self.heuristic_time(node_id, start_id, equipment.max_speed_kph)
      if gb + hb < min_b {
        min_b = gb + hb
        curr_b = node_id
      }
    }

    if curr_b == -1 {
      break
    }

    open_backward.remove(curr_b)

    let curr_g_b = match g_backward.get(curr_b) {
      Some(g) => g
      None => 1000000000.0
    }
    let gf_at_b = match g_forward.get(curr_b) {
      Some(g) => g
      None => -1.0
    }
    if gf_at_b >= 0.0 {
      let candidate_total = curr_g_b + gf_at_b
      if candidate_total < best_total_time {
        best_total_time = candidate_total
        meeting_node = curr_b
        break
      }
    }

    for _, edges in self.adj_list {
      for edge in edges {
        if edge.to_node == curr_b {
          let t = edge.travel_time_minutes(
            weather,
            equipment.is_amphibious,
            equipment.is_drone,
          )
          if t >= 1000000000.0 {
            continue
          }
          let prev_node = edge.from_node
          let new_g = curr_g_b + t
          let old_g = match g_backward.get(prev_node) {
            Some(g) => g
            None => 1000000000.0
          }
          if new_g < old_g {
            g_backward.set(prev_node, new_g)
            parent_backward.set(prev_node, curr_b)
            open_backward.set(prev_node, true)
          }
        }
      }
    }
  }

  if meeting_node == -1 {
    return self.dijkstra_shortest_path(start_id, target_id, weather, equipment)
  }

  let forward_path = Array::new()
  let mut curr = meeting_node
  while curr != start_id {
    forward_path.push(curr)
    match parent_forward.get(curr) {
      Some(p) => curr = p
      None => break
    }
  }
  forward_path.push(start_id)

  let full_path = Array::new()
  let mut idx = forward_path.length() - 1
  while idx >= 0 {
    full_path.push(forward_path[idx])
    idx = idx - 1
  }

  curr = meeting_node
  while curr != target_id {
    match parent_backward.get(curr) {
      Some(next_n) => {
        full_path.push(next_n)
        curr = next_n
      }
      None => break
    }
  }

  let mut total_km = 0.0
  let mut total_risk = 0.0
  let plen = full_path.length()
  let mut i = 0
  while i < plen - 1 {
    let u = full_path[i]
    let v = full_path[i + 1]
    match self.adj_list.get(u) {
      Some(edges) =>
        for edge in edges {
          if edge.to_node == v {
            total_km = total_km + edge.base_distance_km
            total_risk = total_risk + edge.traversal_risk_cost(weather)
            break
          }
        }
      None => ()
    }
    i = i + 1
  }

  {
    path_nodes: full_path,
    total_distance_km: total_km,
    total_time_minutes: best_total_time,
    total_risk_cost: total_risk,
    is_reachable: true,
  }
}
