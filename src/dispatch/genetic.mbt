///|
/// A complete dispatch solution plan consisting of routes for each available equipment vehicle.
pub(all) struct DispatchPlan {
  routes : Array[VehicleRoute] // Individual vehicle routes
  total_fleet_distance_km : Double // Aggregate physical distance
  max_makespan_minutes : Double // Bottleneck maximum completion time across all vehicles
  total_penalty_score : Double // Total time window penalty score
  unserved_sites : Array[Int] // List of unassigned disaster node IDs
  is_feasible_solution : Bool // True if all sites served without hard constraints violation
} derive(Eq, Debug)

///|
/// Chromosome representation for multi-depot vehicle allocation & order permutation.
pub(all) struct Chromosome {
  genes : Array[Int] // Permutation of disaster site IDs
  fitness : Double // Evaluated fitness score (lower is better)
} derive(Eq, Debug)

///|
/// Initialize a random chromosome permutation of site IDs.
pub fn Chromosome::random(site_ids : Array[Int], seed : Int) -> Chromosome {
  let genes = Array::new()
  let len = site_ids.length()
  let mut i = 0
  while i < len {
    genes.push(site_ids[i])
    i = i + 1
  }

  let mut current_seed = seed
  let mut idx = len - 1
  while idx > 0 {
    current_seed = (current_seed * 1103515245 + 12345) & 0x7FFFFFFF
    let r = current_seed % (idx + 1)
    let tmp = genes[idx]
    genes[idx] = genes[r]
    genes[r] = tmp
    idx = idx - 1
  }

  { genes, fitness: 1000000000.0 }
}

///|
/// Decode a chromosome into a multi-vehicle dispatch plan using greedy split heuristics.
pub fn VRPTWProblem::decode_chromosome(
  self : VRPTWProblem,
  ch : Chromosome,
) -> DispatchPlan {
  let routes = Array::new()
  let fleet_len = self.fleet.length()
  if fleet_len == 0 || ch.genes.length() == 0 {
    return {
      routes: [],
      total_fleet_distance_km: 0.0,
      max_makespan_minutes: 0.0,
      total_penalty_score: 0.0,
      unserved_sites: ch.genes,
      is_feasible_solution: false,
    }
  }

  let site_count = ch.genes.length()
  let sites_per_vehicle = (site_count + fleet_len - 1) / fleet_len

  let mut gene_idx = 0
  let mut total_dist = 0.0
  let mut max_makespan = 0.0
  let mut total_penalty = 0.0
  let unserved = Array::new()
  let mut all_valid = true

  let mut v_idx = 0
  while v_idx < fleet_len && gene_idx < site_count {
    let eq = self.fleet[v_idx]
    let chunk = Array::new()

    let mut count = 0
    while count < sites_per_vehicle && gene_idx < site_count {
      chunk.push(ch.genes[gene_idx])
      gene_idx = gene_idx + 1
      count = count + 1
    }

    let route = self.evaluate_route(eq, chunk)
    routes.push(route)

    if !route.is_valid {
      all_valid = false
      let clen = chunk.length()
      let mut k = 0
      while k < clen {
        unserved.push(chunk[k])
        k = k + 1
      }
    } else {
      total_dist = total_dist + route.total_distance_km
      if route.total_travel_time > max_makespan {
        max_makespan = route.total_travel_time
      }
      total_penalty = total_penalty + route.time_window_penalty
    }

    v_idx = v_idx + 1
  }

  while gene_idx < site_count {
    unserved.push(ch.genes[gene_idx])
    gene_idx = gene_idx + 1
  }

  let is_feasible = all_valid && unserved.length() == 0

  {
    routes,
    total_fleet_distance_km: total_dist,
    max_makespan_minutes: max_makespan,
    total_penalty_score: total_penalty,
    unserved_sites: unserved,
    is_feasible_solution: is_feasible,
  }
}

///|
/// Order Crossover (OX) operator between two parent chromosomes.
pub fn Chromosome::ox_crossover(
  p1 : Chromosome,
  p2 : Chromosome,
  cut1 : Int,
  cut2 : Int,
) -> Chromosome {
  let len = p1.genes.length()
  if len <= 2 {
    return p1
  }

  let c1 = if cut1 < 0 { 0 } else if cut1 >= len { len - 1 } else { cut1 }
  let c2 = if cut2 < c1 { c1 } else if cut2 >= len { len - 1 } else { cut2 }

  let child_genes = Array::make(len, -1)
  let contained = Map([])

  let mut i = c1
  while i <= c2 {
    child_genes[i] = p1.genes[i]
    contained.set(p1.genes[i], true)
    i = i + 1
  }

  let mut p2_idx = (c2 + 1) % len
  let mut child_idx = (c2 + 1) % len
  let mut filled = c2 - c1 + 1

  while filled < len {
    let gene = p2.genes[p2_idx]
    let is_c = match contained.get(gene) {
      Some(b) => b
      None => false
    }
    if !is_c {
      child_genes[child_idx] = gene
      contained.set(gene, true)
      child_idx = (child_idx + 1) % len
      filled = filled + 1
    }
    p2_idx = (p2_idx + 1) % len
  }

  { genes: child_genes, fitness: 1000000000.0 }
}

///|
/// Swap mutation operator.
pub fn Chromosome::mutate_swap(
  self : Chromosome,
  i : Int,
  j : Int,
) -> Chromosome {
  let len = self.genes.length()
  if len <= 1 {
    return self
  }
  let idx1 = if i < 0 { 0 } else if i >= len { len - 1 } else { i }
  let idx2 = if j < 0 { 0 } else if j >= len { len - 1 } else { j }

  let mutated = Array::new()
  let mut k = 0
  while k < len {
    mutated.push(self.genes[k])
    k = k + 1
  }

  let tmp = mutated[idx1]
  mutated[idx1] = mutated[idx2]
  mutated[idx2] = tmp

  { genes: mutated, fitness: 1000000000.0 }
}
