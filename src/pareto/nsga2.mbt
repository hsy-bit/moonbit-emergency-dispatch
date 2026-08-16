///|
/// A candidate solution paired with its evaluated 3D Pareto objective vector.
pub(all) struct ParetoCandidate {
  id : Int // Candidate ID
  plan : @dispatch.DispatchPlan // Solution dispatch plan
  objective : ParetoObjective // 3D objective values
  rank : Int // Non-dominated rank (0 = Rank 1 Pareto front)
  crowding_distance : Double // Diversity crowding distance
} derive(Eq, Debug)

///|
/// Fast Non-Dominated Sorting algorithm (NSGA-II) dividing candidate solutions into Pareto fronts.
pub fn non_dominated_sort(
  candidates : Array[ParetoCandidate],
) -> Array[Array[ParetoCandidate]] {
  let n = candidates.length()
  if n == 0 {
    return []
  }

  let domination_count : Map[Int, Int] = Map([])
  let dominated_set : Map[Int, Array[Int]] = Map([])
  let fronts : Array[Array[Int]] = [[]]

  let mut i = 0
  while i < n {
    domination_count.set(i, 0)
    dominated_set.set(i, [])
    i = i + 1
  }

  let mut p = 0
  while p < n {
    let mut q = 0
    while q < n {
      if p != q {
        if candidates[p].objective.dominates(candidates[q].objective) {
          match dominated_set.get(p) {
            Some(s) => s.push(q)
            None => ()
          }
        } else if candidates[q].objective.dominates(candidates[p].objective) {
          let cnt = match domination_count.get(p) {
            Some(c) => c
            None => 0
          }
          domination_count.set(p, cnt + 1)
        }
      }
      q = q + 1
    }

    let p_cnt = match domination_count.get(p) {
      Some(c) => c
      None => 0
    }
    if p_cnt == 0 {
      fronts[0].push(p)
    }

    p = p + 1
  }

  let mut front_idx = 0
  for ;; {
    let current_front = fronts[front_idx]
    if current_front.length() == 0 {
      break
    }

    let next_front = Array::new()
    let cf_len = current_front.length()
    let mut k = 0
    while k < cf_len {
      let p_id = current_front[k]
      let p_dominated = match dominated_set.get(p_id) {
        Some(s) => s
        None => []
      }
      let pd_len = p_dominated.length()
      let mut j = 0
      while j < pd_len {
        let q_id = p_dominated[j]
        let q_cnt = match domination_count.get(q_id) {
          Some(c) => c
          None => 0
        }
        let new_cnt = q_cnt - 1
        domination_count.set(q_id, new_cnt)
        if new_cnt == 0 {
          next_front.push(q_id)
        }
        j = j + 1
      }
      k = k + 1
    }

    if next_front.length() > 0 {
      fronts.push(next_front)
      front_idx = front_idx + 1
    } else {
      break
    }
  }

  let sorted_fronts = Array::new()
  let f_count = fronts.length()
  let mut f = 0
  while f < f_count {
    let front_ids = fronts[f]
    let front_candidates = Array::new()
    let fi_len = front_ids.length()
    let mut idx = 0
    while idx < fi_len {
      let c_id = front_ids[idx]
      let cand = candidates[c_id]
      front_candidates.push({
        id: cand.id,
        plan: cand.plan,
        objective: cand.objective,
        rank: f,
        crowding_distance: 0.0,
      })
      idx = idx + 1
    }
    sorted_fronts.push(front_candidates)
    f = f + 1
  }

  sorted_fronts
}

///|
/// Calculate crowding distance for candidates in a Pareto front to maintain diversity.
pub fn calculate_crowding_distance(
  front : Array[ParetoCandidate],
) -> Array[ParetoCandidate] {
  let len = front.length()
  if len <= 2 {
    let res = Array::new()
    let mut i = 0
    while i < len {
      res.push({
        id: front[i].id,
        plan: front[i].plan,
        objective: front[i].objective,
        rank: front[i].rank,
        crowding_distance: 1000000000.0,
      })
      i = i + 1
    }
    return res
  }

  let distances = Array::make(len, 0.0)

  let sort_by_time = Array::new()
  let mut i = 0
  while i < len {
    sort_by_time.push((i, front[i].objective.arrival_time_cost))
    i = i + 1
  }

  let mut a = 0
  while a < len - 1 {
    let mut b = a + 1
    while b < len {
      if sort_by_time[b].1 < sort_by_time[a].1 {
        let tmp = sort_by_time[a]
        sort_by_time[a] = sort_by_time[b]
        sort_by_time[b] = tmp
      }
      b = b + 1
    }
    a = a + 1
  }

  distances[sort_by_time[0].0] = 1000000000.0
  distances[sort_by_time[len - 1].0] = 1000000000.0

  let min_time = sort_by_time[0].1
  let max_time = sort_by_time[len - 1].1
  let time_range = if max_time > min_time { max_time - min_time } else { 1.0 }

  let mut k = 1
  while k < len - 1 {
    let idx = sort_by_time[k].0
    let dist = (sort_by_time[k + 1].1 - sort_by_time[k - 1].1) / time_range
    distances[idx] = distances[idx] + dist
    k = k + 1
  }

  let result = Array::new()
  let mut idx = 0
  while idx < len {
    result.push({
      id: front[idx].id,
      plan: front[idx].plan,
      objective: front[idx].objective,
      rank: front[idx].rank,
      crowding_distance: distances[idx],
    })
    idx = idx + 1
  }

  result
}
