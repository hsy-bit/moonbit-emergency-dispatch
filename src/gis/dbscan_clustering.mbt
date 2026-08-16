///|
/// A spatial cluster of disaster nodes aggregated for joint depot distribution.
pub(all) struct DisasterCluster {
  cluster_id : Int // Cluster ID (>=0 cluster, -1 noise)
  member_nodes : Array[@core.Node] // Array of disaster nodes in cluster
  centroid_latitude : Double // Geographic centroid latitude
  centroid_longitude : Double // Geographic centroid longitude
  total_population : Int // Total population in cluster
} derive(Eq, Debug)

///|
/// DBSCAN spatial clustering algorithm grouping geographically dense disaster sites within `eps_km` distance.
pub fn cluster_disaster_sites(
  nodes : Array[@core.Node],
  eps_km : Double,
  min_pts : Int,
) -> Array[DisasterCluster] {
  let len = nodes.length()
  if len == 0 {
    return []
  }

  let visited = Array::make(len, false)
  let cluster_assignment = Array::make(len, -1)
  let mut current_cluster_id = 0

  let mut i = 0
  while i < len {
    if !visited[i] {
      visited[i] = true

      let neighbors = Array::new()
      let mut j = 0
      while j < len {
        if nodes[i].distance_km(nodes[j]) <= eps_km {
          neighbors.push(j)
        }
        j = j + 1
      }

      if neighbors.length() >= min_pts {
        cluster_assignment[i] = current_cluster_id

        let seeds = Array::new()
        let n_len = neighbors.length()
        let mut k = 0
        while k < n_len {
          seeds.push(neighbors[k])
          k = k + 1
        }

        let mut s_idx = 0
        while s_idx < seeds.length() {
          let pt = seeds[s_idx]
          if !visited[pt] {
            visited[pt] = true
            let sub_neighbors = Array::new()
            let mut sub_j = 0
            while sub_j < len {
              if nodes[pt].distance_km(nodes[sub_j]) <= eps_km {
                sub_neighbors.push(sub_j)
              }
              sub_j = sub_j + 1
            }
            if sub_neighbors.length() >= min_pts {
              let sn_len = sub_neighbors.length()
              let mut m = 0
              while m < sn_len {
                seeds.push(sub_neighbors[m])
                m = m + 1
              }
            }
          }

          if cluster_assignment[pt] == -1 {
            cluster_assignment[pt] = current_cluster_id
          }

          s_idx = s_idx + 1
        }

        current_cluster_id = current_cluster_id + 1
      }
    }
    i = i + 1
  }

  let result = Array::new()
  let mut c = 0
  while c < current_cluster_id {
    let members = Array::new()
    let mut sum_lat = 0.0
    let mut sum_lon = 0.0
    let mut total_pop = 0

    let mut idx = 0
    while idx < len {
      if cluster_assignment[idx] == c {
        let node = nodes[idx]
        members.push(node)
        sum_lat = sum_lat + node.latitude
        sum_lon = sum_lon + node.longitude
        total_pop = total_pop + node.population_count
      }
      idx = idx + 1
    }

    let m_count = Double::from_int(members.length())
    if m_count > 0.0 {
      result.push({
        cluster_id: c,
        member_nodes: members,
        centroid_latitude: sum_lat / m_count,
        centroid_longitude: sum_lon / m_count,
        total_population: total_pop,
      })
    }

    c = c + 1
  }

  result
}
