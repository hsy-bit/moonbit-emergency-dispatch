///|
/// Formal invariant specification for emergency equipment energy conservation and fuel budget compliance.
pub fn verify_energy_budget_contract(
  problem : @dispatch.VRPTWProblem,
  plan : @dispatch.DispatchPlan,
  max_fuel_budget_per_vehicle : Double,
) -> Bool {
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

    let energy = eq.compute_energy_consumed(
      route.total_distance_km,
      route.total_payload_kg,
    )
    if energy > max_fuel_budget_per_vehicle && max_fuel_budget_per_vehicle > 0.0 {
      return false
    }

    i = i + 1
  }

  true
}

///|
/// Formal invariant contract for shelter capacity bounds during evacuation.
pub fn verify_shelter_capacity_contract(
  shelters : Array[@core.Node],
  evacuated_populations : Map[Int, Int],
) -> Bool {
  let len = shelters.length()
  let mut i = 0
  while i < len {
    let shelter = shelters[i]
    let evac_count = match evacuated_populations.get(shelter.id) {
      Some(cnt) => cnt
      None => 0
    }
    if evac_count > shelter.population_count {
      return false
    }
    i = i + 1
  }

  true
}

///|
/// Formal invariant contract verifying explosion proof certification for chemical disaster zones.
pub fn verify_hazmat_safety_contract(
  problem : @dispatch.VRPTWProblem,
  plan : @dispatch.DispatchPlan,
  hazmat_nodes : Array[Int],
) -> Bool {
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

    let seq = route.visit_sequence
    let s_len = seq.length()
    let mut k = 0
    while k < s_len {
      let visited_node = seq[k]
      let is_hazmat = hazmat_nodes.contains(visited_node)
      if is_hazmat {
        if eq.explosion_proof == @core.ExplosionProofLevel::None {
          return false
        }
      }
      k = k + 1
    }

    i = i + 1
  }

  true
}
