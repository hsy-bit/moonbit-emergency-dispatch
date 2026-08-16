///|
/// Simulated Annealing (SA) optimizer configuration options.
pub(all) struct SAConfig {
  initial_temperature : Double // Initial starting temperature (e.g. 100.0)
  cooling_rate : Double // Temperature decay factor (e.g. 0.95)
  min_temperature : Double // Minimum stopping temperature threshold (e.g. 0.1)
  steps_per_temp : Int // Number of Metropolis steps at each temperature level
} derive(Eq, Debug)

///|
/// Default Simulated Annealing configuration.
pub fn SAConfig::default_config() -> SAConfig {
  {
    initial_temperature: 100.0,
    cooling_rate: 0.90,
    min_temperature: 0.5,
    steps_per_temp: 10,
  }
}

///|
/// Solve VRPTW dispatch problem using Simulated Annealing (SA) algorithm.
pub fn VRPTWProblem::solve_simulated_annealing(
  self : VRPTWProblem,
  config : SAConfig,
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

  let mut current_ch = Chromosome::random(site_ids, 8888)
  let current_plan = self.decode_chromosome(current_ch)
  let mut current_score = current_plan.total_fleet_distance_km +
    current_plan.total_penalty_score +
    Double::from_int(current_plan.unserved_sites.length()) * 10000.0

  let mut best_ch = current_ch
  let mut best_score = current_score

  let mut temp = config.initial_temperature
  let mut seed = 777

  while temp > config.min_temperature {
    let mut step = 0
    while step < config.steps_per_temp {
      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
      let idx1 = seed % site_ids.length()
      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
      let idx2 = seed % site_ids.length()

      let neighbor_ch = current_ch.mutate_swap(idx1, idx2)
      let neighbor_plan = self.decode_chromosome(neighbor_ch)
      let neighbor_score = neighbor_plan.total_fleet_distance_km +
        neighbor_plan.total_penalty_score +
        Double::from_int(neighbor_plan.unserved_sites.length()) * 10000.0

      let delta = neighbor_score - current_score

      let mut accept = false
      if delta < 0.0 {
        accept = true
      } else {
        let prob = @math.exp(-delta / temp)
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        let r_val = Double::from_int(seed % 1000) / 1000.0
        if r_val < prob {
          accept = true
        }
      }

      if accept {
        current_ch = neighbor_ch
        current_score = neighbor_score
        if current_score < best_score {
          best_ch = current_ch
          best_score = current_score
        }
      }

      step = step + 1
    }

    temp = temp * config.cooling_rate
  }

  self.decode_chromosome(best_ch)
}
