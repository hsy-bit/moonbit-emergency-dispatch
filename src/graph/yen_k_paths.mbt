///|
/// Find K shortest alternative detour routes from start to target using Yen's algorithm.
pub fn DynamicGraph::yen_k_shortest_paths(
  self : DynamicGraph,
  start_id : Int,
  target_id : Int,
  k_paths : Int,
  weather : @core.WeatherSeverity,
  equipment : @core.Equipment,
) -> Array[PathResult] {
  let k_results : Array[PathResult] = Array::new()
  if k_paths <= 0 {
    return k_results
  }

  let p0 = self.dijkstra_shortest_path(start_id, target_id, weather, equipment)
  if !p0.is_reachable {
    return k_results
  }
  k_results.push(p0)

  let candidates : Array[PathResult] = Array::new()

  let mut k_count = 1
  while k_count < k_paths {
    let prev_path = k_results[k_count - 1]
    let path_nodes = prev_path.path_nodes
    let node_count = path_nodes.length()

    let mut i = 0
    while i < node_count - 1 {
      let spur_node = path_nodes[i]
      let root_path_nodes = Array::new()
      let mut r_idx = 0
      while r_idx <= i {
        root_path_nodes.push(path_nodes[r_idx])
        r_idx = r_idx + 1
      }

      let temp_graph = self.filter_passable_subgraph(equipment, weather)

      let kr_len = k_results.length()
      let mut p_idx = 0
      while p_idx < kr_len {
        let p_nodes = k_results[p_idx].path_nodes
        if p_nodes.length() > i {
          let mut same_root = true
          let mut check_idx = 0
          while check_idx <= i {
            if p_nodes[check_idx] != root_path_nodes[check_idx] {
              same_root = false
              break
            }
            check_idx = check_idx + 1
          }

          if same_root && p_nodes.length() > i + 1 {
            let u = p_nodes[i]
            let v = p_nodes[i + 1]
            temp_graph.update_road_condition(u, v, @core.RoadCondition::Blocked)
          }
        }
        p_idx = p_idx + 1
      }

      let spur_res = temp_graph.dijkstra_shortest_path(
        spur_node, target_id, weather, equipment,
      )

      if spur_res.is_reachable {
        let total_nodes = Array::new()
        let r_len = root_path_nodes.length()
        let mut r = 0
        while r < r_len - 1 {
          total_nodes.push(root_path_nodes[r])
          r = r + 1
        }
        let s_len = spur_res.path_nodes.length()
        let mut s = 0
        while s < s_len {
          total_nodes.push(spur_res.path_nodes[s])
          s = s + 1
        }

        let mut total_km = 0.0
        let mut total_t = 0.0
        let mut total_r = 0.0
        let tn_len = total_nodes.length()
        let mut idx = 0
        while idx < tn_len - 1 {
          let u = total_nodes[idx]
          let v = total_nodes[idx + 1]
          match self.adj_list.get(u) {
            Some(edges) =>
              for edge in edges {
                if edge.to_node == v {
                  total_km = total_km + edge.base_distance_km
                  total_t = total_t +
                    edge.travel_time_minutes(
                      weather,
                      equipment.is_amphibious,
                      equipment.is_drone,
                    )
                  total_r = total_r + edge.traversal_risk_cost(weather)
                  break
                }
              }
            None => ()
          }
          idx = idx + 1
        }

        let candidate_path : PathResult = {
          path_nodes: total_nodes,
          total_distance_km: total_km,
          total_time_minutes: total_t,
          total_risk_cost: total_r,
          is_reachable: true,
        }

        let mut already_exists = false
        let c_len = candidates.length()
        let mut c = 0
        while c < c_len {
          let cand_item = candidates[c]
          if cand_item.total_time_minutes == candidate_path.total_time_minutes {
            already_exists = true
            break
          }
          c = c + 1
        }

        if !already_exists {
          candidates.push(candidate_path)
        }
      }

      i = i + 1
    }

    if candidates.length() == 0 {
      break
    }

    let mut min_cand_idx = 0
    let mut min_t = candidates[0].total_time_minutes
    let cand_len = candidates.length()
    let mut c = 1
    while c < cand_len {
      if candidates[c].total_time_minutes < min_t {
        min_t = candidates[c].total_time_minutes
        min_cand_idx = c
      }
      c = c + 1
    }

    let best_cand = candidates[min_cand_idx]
    let _ = candidates.remove(min_cand_idx)
    k_results.push(best_cand)
    k_count = k_count + 1
  }

  k_results
}
