///|
/// Result of a single-source shortest path calculation on the dynamic road network.
pub(all) struct PathResult {
  path_nodes : Array[Int] // Sequence of node IDs from start to target
  total_distance_km : Double // Total physical length in kilometers
  total_time_minutes : Double // Cumulative dynamic travel time in minutes
  total_risk_cost : Double // Cumulative traversal risk score
  is_reachable : Bool // True if a valid path exists
} derive(Eq, Debug)

///|
/// Create an empty/unreachable path result.
pub fn PathResult::none_path() -> PathResult {
  {
    path_nodes: [],
    total_distance_km: 0.0,
    total_time_minutes: 1000000000.0,
    total_risk_cost: 1000000000.0,
    is_reachable: false,
  }
}

///|
/// Dynamic topology graph structure managing nodes and directional dynamic edges.
pub(all) struct DynamicGraph {
  nodes : Map[Int, @core.Node] // Node registry by ID
  adj_list : Map[Int, Array[@core.EdgeImpedance]] // Outgoing edges from each node
} derive(Debug)

///|
/// Create a new empty dynamic topology graph.
pub fn DynamicGraph::new() -> DynamicGraph {
  { nodes: Map([]), adj_list: Map([]) }
}

///|
/// Add or update a node in the graph topology.
pub fn DynamicGraph::add_node(self : DynamicGraph, node : @core.Node) -> Unit {
  self.nodes.set(node.id, node)
  if !self.adj_list.contains(node.id) {
    self.adj_list.set(node.id, [])
  }
}

///|
/// Add a directed edge segment to the graph topology.
pub fn DynamicGraph::add_edge(
  self : DynamicGraph,
  edge : @core.EdgeImpedance,
) -> Unit {
  if !self.adj_list.contains(edge.from_node) {
    self.adj_list.set(edge.from_node, [])
  }
  match self.adj_list.get(edge.from_node) {
    Some(edges) => edges.push(edge)
    None => ()
  }
}

///|
/// Add a bidirectional road segment to the graph topology.
pub fn DynamicGraph::add_bidirectional_road(
  self : DynamicGraph,
  u : Int,
  v : Int,
  dist : Double,
  speed : Double,
  risk : Double,
) -> Unit {
  let e1 = @core.EdgeImpedance::new_road(u, v, dist, speed, risk)
  let e2 = @core.EdgeImpedance::new_road(v, u, dist, speed, risk)
  self.add_edge(e1)
  self.add_edge(e2)
}

///|
/// Perform Dijkstra shortest path search optimizing travel time under current weather and equipment profile.
pub fn DynamicGraph::dijkstra_shortest_path(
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

  let dist_time : Map[Int, Double] = Map([])
  let dist_km : Map[Int, Double] = Map([])
  let dist_risk : Map[Int, Double] = Map([])
  let parent : Map[Int, Int] = Map([])
  let visited : Map[Int, Bool] = Map([])

  dist_time.set(start_id, 0.0)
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

    let current_edges = match self.adj_list.get(min_node) {
      Some(e) => e
      None => []
    }

    let current_t = min_val
    let current_k = match dist_km.get(min_node) {
      Some(k) => k
      None => 0.0
    }
    let current_r = match dist_risk.get(min_node) {
      Some(r) => r
      None => 0.0
    }

    for edge in current_edges {
      let edge_t = edge.travel_time_minutes(
        weather,
        equipment.is_amphibious,
        equipment.is_drone,
      )
      if edge_t >= 1000000000.0 {
        continue
      }
      let edge_r = edge.traversal_risk_cost(weather)
      let new_t = current_t + edge_t
      let next_node = edge.to_node

      let old_t = match dist_time.get(next_node) {
        Some(t) => t
        None => 1000000000.0
      }

      if new_t < old_t {
        dist_time.set(next_node, new_t)
        dist_km.set(next_node, current_k + edge.base_distance_km)
        dist_risk.set(next_node, current_r + edge_r)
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
    total_time_minutes: final_t,
    total_risk_cost: match dist_risk.get(target_id) {
      Some(r) => r
      None => 0.0
    },
    is_reachable: true,
  }
}
