///|
/// Hybrid Metaheuristic Dispatch Solver configuration options.
pub(all) struct HybridSolverConfig {
  population_size : Int // Number of chromosomes in GA population
  max_generations : Int // Maximum number of GA generations
  crossover_rate : Double // Probability of crossover operator
  mutation_rate : Double // Probability of mutation operator
  tabu_iterations : Int // Number of Tabu Search iterations on elite individuals
  tabu_tenure : Int // Tabu memory duration in iterations
} derive(Eq, Debug)

///|
/// Default solver configuration suitable for rapid emergency response computation.
pub fn HybridSolverConfig::default_config() -> HybridSolverConfig {
  {
    population_size: 20,
    max_generations: 30,
    crossover_rate: 0.85,
    mutation_rate: 0.15,
    tabu_iterations: 15,
    tabu_tenure: 5,
  }
}

///|
/// Execute hybrid GA-TS algorithm to solve the emergency equipment MD-VRPTW problem.
pub fn VRPTWProblem::solve_hybrid(
  self : VRPTWProblem,
  config : HybridSolverConfig,
) -> DispatchPlan {
  let site_ids = Array::new()
  let site_len = self.disaster_sites.length()
  let mut i = 0
  while i < site_len {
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

  let population = Array::new()
  let mut seed = 42
  let mut pop_idx = 0
  while pop_idx < config.population_size {
    seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
    let ch = Chromosome::random(site_ids, seed)
    let plan = self.decode_chromosome(ch)
    let fit = plan.total_fleet_distance_km +
      plan.total_penalty_score +
      Double::from_int(plan.unserved_sites.length()) * 10000.0
    population.push({ genes: ch.genes, fitness: fit })
    pop_idx = pop_idx + 1
  }

  let mut gen = 0
  while gen < config.max_generations {
    let pop_len = population.length()
    let mut a = 0
    while a < pop_len - 1 {
      let mut b = a + 1
      while b < pop_len {
        if population[b].fitness < population[a].fitness {
          let tmp = population[a]
          population[a] = population[b]
          population[b] = tmp
        }
        b = b + 1
      }
      a = a + 1
    }

    let new_population = Array::new()
    let elite_count = pop_len / 4
    let mut e = 0
    while e < elite_count {
      let refined = self.tabu_search_refine(
        population[e],
        config.tabu_iterations,
        config.tabu_tenure,
      )
      new_population.push(refined)
      e = e + 1
    }

    let gene_len = site_ids.length()
    while new_population.length() < config.population_size {
      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
      let p1_idx = seed % elite_count
      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
      let p2_idx = seed % pop_len

      let p1 = population[p1_idx]
      let p2 = population[p2_idx]

      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
      let cut1 = seed % gene_len
      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
      let cut2 = seed % gene_len

      let mut child = Chromosome::ox_crossover(p1, p2, cut1, cut2)

      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
      let mut mut_check = Double::from_int(seed % 100) / 100.0
      if mut_check < 0.0 {
        mut_check = -mut_check
      }
      if mut_check < config.mutation_rate {
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        let m1 = seed % gene_len
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        let m2 = seed % gene_len
        child = child.mutate_swap(m1, m2)
      }

      let child_plan = self.decode_chromosome(child)
      let child_fit = child_plan.total_fleet_distance_km +
        child_plan.total_penalty_score +
        Double::from_int(child_plan.unserved_sites.length()) * 10000.0

      new_population.push({ genes: child.genes, fitness: child_fit })
    }

    let mut idx = 0
    while idx < config.population_size {
      population[idx] = new_population[idx]
      idx = idx + 1
    }

    gen = gen + 1
  }

  let mut best_idx = 0
  let mut best_fit = population[0].fitness
  let pop_len = population.length()
  let mut idx = 1
  while idx < pop_len {
    if population[idx].fitness < best_fit {
      best_fit = population[idx].fitness
      best_idx = idx
    }
    idx = idx + 1
  }

  self.decode_chromosome(population[best_idx])
}
