///|
/// Select optimal compromise solution using VIKOR multi-criteria optimization ranking.
pub fn select_best_vikor(
  archive : ParetoArchive,
  weights : DecisionWeights,
  v_weight : Double,
) -> ParetoCandidate? {
  let len = archive.solutions.length()
  if len == 0 {
    return None
  }
  if len == 1 {
    return Some(archive.solutions[0])
  }

  let mut f_best_time = 1000000000.0
  let mut f_best_risk = 1000000000.0
  let mut f_best_energy = 1000000000.0

  let mut f_worst_time = 0.0
  let mut f_worst_risk = 0.0
  let mut f_worst_energy = 0.0

  let mut i = 0
  while i < len {
    let obj = archive.solutions[i].objective
    if obj.arrival_time_cost < f_best_time {
      f_best_time = obj.arrival_time_cost
    }
    if obj.arrival_time_cost > f_worst_time {
      f_worst_time = obj.arrival_time_cost
    }
    if obj.safety_risk_cost < f_best_risk {
      f_best_risk = obj.safety_risk_cost
    }
    if obj.safety_risk_cost > f_worst_risk {
      f_worst_risk = obj.safety_risk_cost
    }
    if obj.energy_fuel_cost < f_best_energy {
      f_best_energy = obj.energy_fuel_cost
    }
    if obj.energy_fuel_cost > f_worst_energy {
      f_worst_energy = obj.energy_fuel_cost
    }
    i = i + 1
  }

  let range_t = if f_worst_time > f_best_time {
    f_worst_time - f_best_time
  } else {
    1.0
  }
  let range_r = if f_worst_risk > f_best_risk {
    f_worst_risk - f_best_risk
  } else {
    1.0
  }
  let range_e = if f_worst_energy > f_best_energy {
    f_worst_energy - f_best_energy
  } else {
    1.0
  }

  let s_values = Array::make(len, 0.0)
  let r_values = Array::make(len, 0.0)

  let mut idx = 0
  while idx < len {
    let obj = archive.solutions[idx].objective

    let d_t = weights.time_weight *
      (obj.arrival_time_cost - f_best_time) /
      range_t
    let d_r = weights.risk_weight *
      (obj.safety_risk_cost - f_best_risk) /
      range_r
    let d_e = weights.energy_weight *
      (obj.energy_fuel_cost - f_best_energy) /
      range_e

    s_values[idx] = d_t + d_r + d_e

    let mut max_d = d_t
    if d_r > max_d {
      max_d = d_r
    }
    if d_e > max_d {
      max_d = d_e
    }
    r_values[idx] = max_d

    idx = idx + 1
  }

  let mut s_star = s_values[0]
  let mut s_minus = s_values[0]
  let mut r_star = r_values[0]
  let mut r_minus = r_values[0]

  let mut k = 1
  while k < len {
    if s_values[k] < s_star {
      s_star = s_values[k]
    }
    if s_values[k] > s_minus {
      s_minus = s_values[k]
    }
    if r_values[k] < r_star {
      r_star = r_values[k]
    }
    if r_values[k] > r_minus {
      r_minus = r_values[k]
    }
    k = k + 1
  }

  let s_range = if s_minus > s_star { s_minus - s_star } else { 1.0 }
  let r_range = if r_minus > r_star { r_minus - r_star } else { 1.0 }

  let mut best_q_idx = 0
  let mut min_q = 1000000000.0

  let mut j = 0
  while j < len {
    let q = v_weight * (s_values[j] - s_star) / s_range +
      (1.0 - v_weight) * (r_values[j] - r_star) / r_range
    if q < min_q {
      min_q = q
      best_q_idx = j
    }
    j = j + 1
  }

  Some(archive.solutions[best_q_idx])
}
