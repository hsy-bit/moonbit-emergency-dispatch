///|
/// Move operator specification for Tabu Search local neighborhood exploration.
pub(all) enum TabuMove {
  SwapNodes(Int, Int) // Swap two node visit locations
  RelocateNode(Int, Int) // Relocate node from index i to j
  TwoOptInvert(Int, Int) // Invert subarray segment from index i to j (2-opt)
} derive(Eq, Debug)

///|
/// Tabu Search local search optimizer operating on dispatch chromosome representation.
pub fn VRPTWProblem::tabu_search_refine(
  self : VRPTWProblem,
  initial_ch : Chromosome,
  max_iterations : Int,
  tabu_tenure : Int,
) -> Chromosome {
  let len = initial_ch.genes.length()
  if len <= 2 {
    return initial_ch
  }

  let mut current_ch = initial_ch
  let current_plan = self.decode_chromosome(current_ch)
  let mut current_fitness = current_plan.total_fleet_distance_km +
    current_plan.total_penalty_score +
    Double::from_int(current_plan.unserved_sites.length()) * 10000.0

  let mut best_ch = current_ch
  let mut best_fitness = current_fitness

  let tabu_matrix : Map[String, Int] = Map([])

  let mut iter = 0
  while iter < max_iterations {
    let mut best_neighbor_ch = current_ch
    let mut best_neighbor_fitness = 1000000000.0
    let mut selected_move_key = ""

    let mut i = 0
    while i < len - 1 {
      let mut j = i + 1
      while j < len {
        let neighbor_swap = current_ch.mutate_swap(i, j)
        let plan_swap = self.decode_chromosome(neighbor_swap)
        let fitness_swap = plan_swap.total_fleet_distance_km +
          plan_swap.total_penalty_score +
          Double::from_int(plan_swap.unserved_sites.length()) * 10000.0

        let move_key = "swap_" + i.to_string() + "_" + j.to_string()
        let tabu_until = match tabu_matrix.get(move_key) {
          Some(t) => t
          None => 0
        }

        let is_tabu = tabu_until > iter
        let aspiration = fitness_swap < best_fitness

        if (!is_tabu || aspiration) && fitness_swap < best_neighbor_fitness {
          best_neighbor_fitness = fitness_swap
          best_neighbor_ch = neighbor_swap
          selected_move_key = move_key
        }

        j = j + 1
      }
      i = i + 1
    }

    if selected_move_key != "" {
      current_ch = best_neighbor_ch
      current_fitness = best_neighbor_fitness
      tabu_matrix.set(selected_move_key, iter + tabu_tenure)

      if current_fitness < best_fitness {
        best_fitness = current_fitness
        best_ch = current_ch
      }
    }

    iter = iter + 1
  }

  { genes: best_ch.genes, fitness: best_fitness }
}
