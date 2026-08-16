///|
/// Contract validator result for path reachability and time window non-conflict verification.
pub(all) struct ContractValidationResult {
  is_reachable_verified : Bool // True if all routes maintain physical path reachability
  is_time_window_conflict_free : Bool // True if no hard time window boundaries are violated
  is_payload_bounded : Bool // True if no vehicle payload capacity is exceeded
  violation_messages : Array[String] // Descriptive list of contract invariant violations
} derive(Eq, Debug)

///|
/// Perform strict contract verification over a dispatch plan.
pub fn verify_dispatch_contract(
  problem : @dispatch.VRPTWProblem,
  plan : @dispatch.DispatchPlan,
) -> ContractValidationResult {
  let violations = Array::new()
  let mut reachable = true
  let mut tw_ok = true
  let mut payload_ok = true

  let r_len = plan.routes.length()
  let mut i = 0
  while i < r_len {
    let route = plan.routes[i]
    let eq_opt = problem.fleet
      .iter()
      .find_first(fn(e) { e.id == route.equipment_id })
    let eq = match eq_opt {
      Some(e) => e
      None => {
        violations.push(
          "Equipment ID " +
          route.equipment_id.to_string() +
          " not found in fleet",
        )
        @core.Equipment::create_heavy_truck(
          route.equipment_id,
          "Unknown",
          route.depot_id,
          1000.0,
        )
      }
    }

    if !route.is_valid {
      reachable = false
      violations.push(
        "Route for equipment " +
        route.equipment_id.to_string() +
        " marked invalid",
      )
    }

    if route.total_payload_kg > eq.max_payload_kg && eq.max_payload_kg > 0.0 {
      payload_ok = false
      violations.push(
        "Equipment " + route.equipment_id.to_string() + " payload exceeded",
      )
    }

    let nodes = route.visit_sequence
    let arr_times = route.arrival_times
    let n_len = nodes.length()
    let mut k = 0
    while k < n_len {
      let node_id = nodes[k]
      let arr_t = arr_times[k]
      let node_opt = problem.graph.nodes.get(node_id)
      match node_opt {
        Some(node) =>
          if !node.time_window.is_feasible(arr_t) {
            tw_ok = false
            violations.push(
              "Node " + node_id.to_string() + " hard time window violated",
            )
          }
        None => ()
      }
      k = k + 1
    }

    i = i + 1
  }

  {
    is_reachable_verified: reachable,
    is_time_window_conflict_free: tw_ok,
    is_payload_bounded: payload_ok,
    violation_messages: violations,
  }
}
