///|
/// Filter dynamic graph topology according to equipment capability constraints.
pub fn DynamicGraph::filter_passable_subgraph(
  self : DynamicGraph,
  equipment : @core.Equipment,
  weather : @core.WeatherSeverity,
) -> DynamicGraph {
  let sub_graph = DynamicGraph::new()

  for _, node in self.nodes {
    sub_graph.add_node(node)
  }

  for _, edges in self.adj_list {
    for edge in edges {
      let speed = edge.effective_speed(
        weather,
        equipment.is_amphibious,
        equipment.is_drone,
      )
      if speed > 0.0 {
        sub_graph.add_edge(edge)
      }
    }
  }

  sub_graph
}

///|
/// Add an air corridor connection between two geographic locations for emergency drone delivery.
pub fn DynamicGraph::add_air_corridor(
  self : DynamicGraph,
  u : Int,
  v : Int,
  distance_km : Double,
) -> Unit {
  let e1 : @core.EdgeImpedance = {
    from_node: u,
    to_node: v,
    base_distance_km: distance_km,
    road_condition: @core.RoadCondition::Intact,
    speed_limit_kph: 100.0,
    risk_factor: 0.05,
    gradient_slope: 0.0,
    is_air_corridor: true,
    is_waterway: false,
  }
  let e2 : @core.EdgeImpedance = {
    from_node: v,
    to_node: u,
    base_distance_km: distance_km,
    road_condition: @core.RoadCondition::Intact,
    speed_limit_kph: 100.0,
    risk_factor: 0.05,
    gradient_slope: 0.0,
    is_air_corridor: true,
    is_waterway: false,
  }
  self.add_edge(e1)
  self.add_edge(e2)
}

///|
/// Add a river or flooded navigation channel for amphibious rescue boats.
pub fn DynamicGraph::add_waterway(
  self : DynamicGraph,
  u : Int,
  v : Int,
  distance_km : Double,
) -> Unit {
  let e1 : @core.EdgeImpedance = {
    from_node: u,
    to_node: v,
    base_distance_km: distance_km,
    road_condition: @core.RoadCondition::Submerged,
    speed_limit_kph: 40.0,
    risk_factor: 0.3,
    gradient_slope: 0.0,
    is_air_corridor: false,
    is_waterway: true,
  }
  let e2 : @core.EdgeImpedance = {
    from_node: v,
    to_node: u,
    base_distance_km: distance_km,
    road_condition: @core.RoadCondition::Submerged,
    speed_limit_kph: 40.0,
    risk_factor: 0.3,
    gradient_slope: 0.0,
    is_air_corridor: false,
    is_waterway: true,
  }
  self.add_edge(e1)
  self.add_edge(e2)
}

///|
/// Update road damage state dynamically (e.g., after secondary earthquake aftershock).
pub fn DynamicGraph::update_road_condition(
  self : DynamicGraph,
  u : Int,
  v : Int,
  new_condition : @core.RoadCondition,
) -> Unit {
  match self.adj_list.get(u) {
    Some(edges) => {
      let len = edges.length()
      let mut i = 0
      while i < len {
        if edges[i].to_node == v {
          let old = edges[i]
          let updated : @core.EdgeImpedance = {
            from_node: old.from_node,
            to_node: old.to_node,
            base_distance_km: old.base_distance_km,
            road_condition: new_condition,
            speed_limit_kph: old.speed_limit_kph,
            risk_factor: old.risk_factor,
            gradient_slope: old.gradient_slope,
            is_air_corridor: old.is_air_corridor,
            is_waterway: old.is_waterway,
          }
          edges[i] = updated
        }
        i = i + 1
      }
    }
    None => ()
  }
}
