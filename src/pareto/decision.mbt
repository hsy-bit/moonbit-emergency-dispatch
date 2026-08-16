///|
/// Decision maker weight preferences for 3 objectives (must sum to 1.0).
pub(all) struct DecisionWeights {
  time_weight : Double // Weight preference for rescue arrival time
  risk_weight : Double // Weight preference for route safety risk
  energy_weight : Double // Weight preference for fuel/energy consumption
} derive(Eq, Debug)

///|
/// Create balanced equal decision weights.
pub fn DecisionWeights::balanced() -> DecisionWeights {
  { time_weight: 0.50, risk_weight: 0.30, energy_weight: 0.20 }
}

///|
/// Select optimal Pareto solution candidate using TOPSIS (Technique for Order Preference by Similarity to Ideal Solution).
pub fn select_best_topsis(
  archive : ParetoArchive,
  weights : DecisionWeights,
) -> ParetoCandidate? {
  let len = archive.solutions.length()
  if len == 0 {
    return None
  }
  if len == 1 {
    return Some(archive.solutions[0])
  }

  let mut min_t = 1000000000.0
  let mut min_r = 1000000000.0
  let mut min_e = 1000000000.0
  let mut max_t = 0.0
  let mut max_r = 0.0
  let mut max_e = 0.0

  let mut i = 0
  while i < len {
    let obj = archive.solutions[i].objective
    if obj.arrival_time_cost < min_t {
      min_t = obj.arrival_time_cost
    }
    if obj.arrival_time_cost > max_t {
      max_t = obj.arrival_time_cost
    }
    if obj.safety_risk_cost < min_r {
      min_r = obj.safety_risk_cost
    }
    if obj.safety_risk_cost > max_r {
      max_r = obj.safety_risk_cost
    }
    if obj.energy_fuel_cost < min_e {
      min_e = obj.energy_fuel_cost
    }
    if obj.energy_fuel_cost > max_e {
      max_e = obj.energy_fuel_cost
    }
    i = i + 1
  }

  let range_t = if max_t > min_t { max_t - min_t } else { 1.0 }
  let range_r = if max_r > min_r { max_r - min_r } else { 1.0 }
  let range_e = if max_e > min_e { max_e - min_e } else { 1.0 }

  let mut best_idx = 0
  let mut best_score = -1000000000.0

  let mut idx = 0
  while idx < len {
    let obj = archive.solutions[idx].objective

    let norm_t = (obj.arrival_time_cost - min_t) / range_t
    let norm_r = (obj.safety_risk_cost - min_r) / range_r
    let norm_e = (obj.energy_fuel_cost - min_e) / range_e

    let dist_to_ideal = Double::sqrt(
      weights.time_weight * norm_t * norm_t +
      weights.risk_weight * norm_r * norm_r +
      weights.energy_weight * norm_e * norm_e,
    )

    let score = -dist_to_ideal
    if score > best_score {
      best_score = score
      best_idx = idx
    }

    idx = idx + 1
  }

  Some(archive.solutions[best_idx])
}
