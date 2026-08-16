///|
/// Bounded Pareto Archive maintaining non-dominated 3D solution points.
pub(all) struct ParetoArchive {
  capacity : Int // Maximum archive capacity limit
  solutions : Array[ParetoCandidate] // Array of non-dominated solutions
} derive(Eq, Debug)

///|
/// Create a new empty Pareto Archive.
pub fn ParetoArchive::new(capacity : Int) -> ParetoArchive {
  let cap = if capacity <= 0 { 50 } else { capacity }
  { capacity: cap, solutions: [] }
}

///|
/// Add a solution candidate to the archive, maintaining strict non-domination.
pub fn ParetoArchive::add_solution(
  self : ParetoArchive,
  candidate : ParetoCandidate,
) -> Bool {
  let len = self.solutions.length()
  let filtered = Array::new()

  let mut i = 0
  while i < len {
    let existing = self.solutions[i]
    if existing.objective.dominates(candidate.objective) {
      return false
    }
    if !candidate.objective.dominates(existing.objective) {
      filtered.push(existing)
    }
    i = i + 1
  }

  filtered.push(candidate)

  if filtered.length() > self.capacity {
    let crowded = calculate_crowding_distance(filtered)
    let mut min_cd_idx = 0
    let mut min_cd = crowded[0].crowding_distance
    let clen = crowded.length()
    let mut k = 1
    while k < clen {
      if crowded[k].crowding_distance < min_cd {
        min_cd = crowded[k].crowding_distance
        min_cd_idx = k
      }
      k = k + 1
    }

    let bounded = Array::new()
    let mut idx = 0
    while idx < clen {
      if idx != min_cd_idx {
        bounded.push(crowded[idx])
      }
      idx = idx + 1
    }

    self.solutions.clear()
    let blen = bounded.length()
    let mut b = 0
    while b < blen {
      self.solutions.push(bounded[b])
      b = b + 1
    }
  } else {
    self.solutions.clear()
    let flen = filtered.length()
    let mut f = 0
    while f < flen {
      self.solutions.push(filtered[f])
      f = f + 1
    }
  }

  true
}
