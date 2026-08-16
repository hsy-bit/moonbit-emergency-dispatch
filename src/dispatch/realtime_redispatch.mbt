///|
/// Real-time event notification representing sudden road collapse or bridge failure.
pub(all) struct RoadClosureEvent {
  from_node : Int // Blocked origin node ID
  to_node : Int // Blocked destination node ID
  event_time_min : Double // Timestamp when collapse occurred
} derive(Eq, Debug)

///|
/// Perform dynamic real-time re-dispatching of active vehicle fleet when a road segment collapses during response.
pub fn VRPTWProblem::re_dispatch_on_closure(
  self : VRPTWProblem,
  current_plan : DispatchPlan,
  event : RoadClosureEvent,
) -> DispatchPlan {
  self.graph.update_road_condition(
    event.from_node,
    event.to_node,
    @core.RoadCondition::Blocked,
  )
  self.graph.update_road_condition(
    event.to_node,
    event.from_node,
    @core.RoadCondition::Blocked,
  )

  let updated_routes = Array::new()
  let mut total_dist = 0.0
  let mut max_makespan = 0.0
  let mut total_penalty = 0.0
  let unserved = Array::new()
  let mut all_valid = true

  let r_len = current_plan.routes.length()
  let mut i = 0
  while i < r_len {
    let old_route = current_plan.routes[i]
    let eq_opt = self.fleet
      .iter()
      .find_first(fn(e) { e.id == old_route.equipment_id })
    let eq = match eq_opt {
      Some(e) => e
      None =>
        @core.Equipment::create_heavy_truck(
          old_route.equipment_id,
          "Unknown",
          old_route.depot_id,
          1000.0,
        )
    }

    let new_route = self.evaluate_route(eq, old_route.visit_sequence)
    updated_routes.push(new_route)

    if !new_route.is_valid {
      all_valid = false
      let seq_len = old_route.visit_sequence.length()
      let mut k = 0
      while k < seq_len {
        unserved.push(old_route.visit_sequence[k])
        k = k + 1
      }
    } else {
      total_dist = total_dist + new_route.total_distance_km
      if new_route.total_travel_time > max_makespan {
        max_makespan = new_route.total_travel_time
      }
      total_penalty = total_penalty + new_route.time_window_penalty
    }

    i = i + 1
  }

  if !all_valid {
    let config = HybridSolverConfig::default_config()
    return self.solve_hybrid(config)
  }

  {
    routes: updated_routes,
    total_fleet_distance_km: total_dist,
    max_makespan_minutes: max_makespan,
    total_penalty_score: total_penalty,
    unserved_sites: unserved,
    is_feasible_solution: all_valid && unserved.length() == 0,
  }
}
