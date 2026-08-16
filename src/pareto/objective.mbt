///|
/// 3D Pareto objective vector for emergency dispatch solutions.
pub(all) struct ParetoObjective {
  arrival_time_cost : Double // Objective 1: Max arrival time / bottleneck makespan (minutes)
  safety_risk_cost : Double // Objective 2: Cumulative road network traversal risk
  energy_fuel_cost : Double // Objective 3: Total fleet fuel/energy consumption (liters/kWh)
} derive(Eq, Debug)

///|
/// Create a new 3D Pareto objective vector.
pub fn ParetoObjective::new(
  time_cost : Double,
  risk_cost : Double,
  energy_cost : Double,
) -> ParetoObjective {
  {
    arrival_time_cost: time_cost,
    safety_risk_cost: risk_cost,
    energy_fuel_cost: energy_cost,
  }
}

///|
/// Evaluate 3D Pareto objective vector from a dispatch plan and problem setup.
pub fn evaluate_plan_objective(
  plan : @dispatch.DispatchPlan,
  problem : @dispatch.VRPTWProblem,
) -> ParetoObjective {
  let time_cost = plan.max_makespan_minutes + plan.total_penalty_score

  let mut total_risk = 0.0
  let mut total_energy = 0.0

  let r_len = plan.routes.length()
  let mut i = 0
  while i < r_len {
    let route = plan.routes[i]
    let eq_opt = problem.fleet
      .iter()
      .find_first(fn(e) { e.id == route.equipment_id })
    let eq = match eq_opt {
      Some(e) => e
      None =>
        @core.Equipment::create_heavy_truck(
          route.equipment_id,
          "Unknown",
          route.depot_id,
          1000.0,
        )
    }

    let nodes = route.visit_sequence
    let n_len = nodes.length()
    let mut curr = route.depot_id
    let mut k = 0
    while k < n_len {
      let target = nodes[k]
      let p_res = problem.graph.dijkstra_shortest_path(
        curr,
        target,
        problem.weather,
        eq,
      )
      total_risk = total_risk + p_res.total_risk_cost
      total_energy = total_energy +
        eq.compute_energy_consumed(
          p_res.total_distance_km,
          route.total_payload_kg,
        )
      curr = target
      k = k + 1
    }

    if n_len > 0 {
      let ret_res = problem.graph.dijkstra_shortest_path(
        curr,
        route.depot_id,
        problem.weather,
        eq,
      )
      total_risk = total_risk + ret_res.total_risk_cost
      total_energy = total_energy +
        eq.compute_energy_consumed(ret_res.total_distance_km, 0.0)
    }

    i = i + 1
  }

  {
    arrival_time_cost: time_cost,
    safety_risk_cost: total_risk,
    energy_fuel_cost: total_energy,
  }
}

///|
/// Returns true if objective vector `a` dominates objective vector `b` (strictly better or equal in all, strictly better in at least one).
pub fn ParetoObjective::dominates(
  self : ParetoObjective,
  other : ParetoObjective,
) -> Bool {
  let time_le = self.arrival_time_cost <= other.arrival_time_cost
  let risk_le = self.safety_risk_cost <= other.safety_risk_cost
  let energy_le = self.energy_fuel_cost <= other.energy_fuel_cost

  let time_lt = self.arrival_time_cost < other.arrival_time_cost
  let risk_lt = self.safety_risk_cost < other.safety_risk_cost
  let energy_lt = self.energy_fuel_cost < other.energy_fuel_cost

  (time_le && risk_le && energy_le) && (time_lt || risk_lt || energy_lt)
}
