///|
test "Pareto dominance relation" {
  let o1 = ParetoObjective::new(10.0, 5.0, 100.0)
  let o2 = ParetoObjective::new(20.0, 10.0, 200.0)
  let o3 = ParetoObjective::new(15.0, 3.0, 250.0)

  inspect(o1.dominates(o2), content="true")
  inspect(o2.dominates(o1), content="false")
  inspect(o1.dominates(o3), content="false")
}

///|
test "Pareto archive and TOPSIS selection" {
  let archive = ParetoArchive::new(10)

  let dummy_plan : @dispatch.DispatchPlan = {
    routes: [],
    total_fleet_distance_km: 100.0,
    max_makespan_minutes: 30.0,
    total_penalty_score: 0.0,
    unserved_sites: [],
    is_feasible_solution: true,
  }

  let c1 : ParetoCandidate = {
    id: 1,
    plan: dummy_plan,
    objective: ParetoObjective::new(20.0, 10.0, 500.0),
    rank: 0,
    crowding_distance: 0.0,
  }

  let c2 : ParetoCandidate = {
    id: 2,
    plan: dummy_plan,
    objective: ParetoObjective::new(50.0, 2.0, 200.0),
    rank: 0,
    crowding_distance: 0.0,
  }

  let _ = archive.add_solution(c1)
  let _ = archive.add_solution(c2)

  inspect(archive.solutions.length(), content="2")

  let weights = DecisionWeights::balanced()
  let selected = select_best_topsis(archive, weights)

  let is_none = selected is None
  inspect(is_none, content="false")
}
