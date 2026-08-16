///|
/// Compute 3D Hypervolume Indicator score of a Pareto front relative to a reference worst-case point.
pub fn compute_3d_hypervolume(
  archive : ParetoArchive,
  ref_time : Double,
  ref_risk : Double,
  ref_energy : Double,
) -> Double {
  let len = archive.solutions.length()
  if len == 0 {
    return 0.0
  }

  let mut total_vol = 0.0
  let mut i = 0
  while i < len {
    let obj = archive.solutions[i].objective
    let dt = if ref_time > obj.arrival_time_cost {
      ref_time - obj.arrival_time_cost
    } else {
      0.0
    }
    let dr = if ref_risk > obj.safety_risk_cost {
      ref_risk - obj.safety_risk_cost
    } else {
      0.0
    }
    let de = if ref_energy > obj.energy_fuel_cost {
      ref_energy - obj.energy_fuel_cost
    } else {
      0.0
    }
    total_vol = total_vol + dt * dr * de
    i = i + 1
  }

  total_vol / Double::from_int(len)
}
