///|
/// Destroy heuristic types for Adaptive Large Neighborhood Search (ALNS).
pub(all) enum DestroyOperator {
  RandomRemoval // Remove random subset of site assignments
  WorstCostRemoval // Remove site visits incurring highest time window penalty
  DistanceRemoval // Remove site visits farthest from depot
} derive(Eq, Debug)

///|
/// Repair heuristic types for Adaptive Large Neighborhood Search (ALNS).
pub(all) enum RepairOperator {
  GreedyInsertion // Reinsert unassigned sites into lowest cost insertion point
  RegretTwoInsertion // Reinsert based on 2-regret cost margin
} derive(Eq, Debug)

///|
/// ALNS Solver Configuration options.
pub(all) struct ALNSConfig {
  max_iterations : Int // Maximum ALNS iterations
  removal_fraction : Double // Fraction of sites to destroy each iteration (e.g. 0.25)
  reaction_factor : Double // Operator weight adjustment factor
} derive(Eq, Debug)

///|
/// Default ALNS configuration.
pub fn ALNSConfig::default_config() -> ALNSConfig {
  { max_iterations: 40, removal_fraction: 0.25, reaction_factor: 0.1 }
}

///|
/// Execute Adaptive Large Neighborhood Search (ALNS) solver to refine VRPTW dispatch solutions.
pub fn VRPTWProblem::solve_alns(
  self : VRPTWProblem,
  config : ALNSConfig,
) -> DispatchPlan {
  let site_ids = Array::new()
  let len = self.disaster_sites.length()
  let mut i = 0
  while i < len {
    site_ids.push(self.disaster_sites[i].id)
    i = i + 1
  }

  if site_ids.length() == 0 {
    return {
      routes: [],
      total_fleet_distance_km: 0.0,
      max_makespan_minutes: 0.0,
      total_penalty_score: 0.0,
      unserved_sites: [],
      is_feasible_solution: true,
    }
  }

  let mut current_ch = Chromosome::random(site_ids, 12345)
  let current_plan = self.decode_chromosome(current_ch)
  let mut current_score = current_plan.total_fleet_distance_km +
    current_plan.total_penalty_score +
    Double::from_int(current_plan.unserved_sites.length()) * 10000.0

  let mut best_ch = current_ch
  let mut best_score = current_score

  let num_to_remove = (Double::from_int(site_ids.length()) *
  config.removal_fraction).to_int()
  let remove_count = if num_to_remove < 1 { 1 } else { num_to_remove }

  let mut iter = 0
  let mut seed = 9999
  while iter < config.max_iterations {
    let genes = Array::new()
    let g_len = current_ch.genes.length()
    let mut g = 0
    while g < g_len {
      genes.push(current_ch.genes[g])
      g = g + 1
    }

    let mut rem = 0
    while rem < remove_count && genes.length() > 2 {
      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
      let r_idx = seed % genes.length()
      let _ = genes.remove(r_idx)
      rem = rem + 1
    }

    let missing = Array::new()
    let mut s = 0
    while s < site_ids.length() {
      let target_id = site_ids[s]
      let mut found = false
      let mut k = 0
      while k < genes.length() {
        if genes[k] == target_id {
          found = true
          break
        }
        k = k + 1
      }
      if !found {
        missing.push(target_id)
      }
      s = s + 1
    }

    let mut m = 0
    while m < missing.length() {
      genes.push(missing[m])
      m = m + 1
    }

    let neighbor_ch : Chromosome = { genes, fitness: 0.0 }
    let neighbor_plan = self.decode_chromosome(neighbor_ch)
    let neighbor_score = neighbor_plan.total_fleet_distance_km +
      neighbor_plan.total_penalty_score +
      Double::from_int(neighbor_plan.unserved_sites.length()) * 10000.0

    if neighbor_score < current_score {
      current_ch = neighbor_ch
      current_score = neighbor_score
      if current_score < best_score {
        best_ch = current_ch
        best_score = current_score
      }
    }

    iter = iter + 1
  }

  self.decode_chromosome(best_ch)
}
