///|
/// Strength Pareto Evolutionary Algorithm II (SPEA2) candidate fitness evaluator.
pub fn calculate_spea2_fitness(archive : ParetoArchive) -> Array[Double] {
  let len = archive.solutions.length()
  if len == 0 {
    return []
  }

  let strength = Array::make(len, 0)
  let raw_fitness = Array::make(len, 0.0)

  let mut i = 0
  while i < len {
    let mut s_cnt = 0
    let mut j = 0
    while j < len {
      if i != j &&
        archive.solutions[i].objective.dominates(archive.solutions[j].objective) {
        s_cnt = s_cnt + 1
      }
      j = j + 1
    }
    strength[i] = s_cnt
    i = i + 1
  }

  i = 0
  while i < len {
    let mut r = 0.0
    let mut j = 0
    while j < len {
      if i != j &&
        archive.solutions[j].objective.dominates(archive.solutions[i].objective) {
        r = r + Double::from_int(strength[j])
      }
      j = j + 1
    }
    raw_fitness[i] = r
    i = i + 1
  }

  raw_fitness
}
