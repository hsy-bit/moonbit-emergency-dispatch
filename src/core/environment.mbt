///|
/// Environmental hazard dynamics model for disaster zones.
pub(all) struct EnvironmentHazard {
  aftershock_risk_index : Double // Probability of secondary aftershocks (0.0 - 1.0)
  landslide_susceptibility : Double // Landslide risk factor based on slope & rainfall
  flood_water_velocity_mps : Double // River/flood water velocity in meters per second
  visibility_distance_meters : Double // Atmospheric visibility in meters
  ambient_temperature_celsius : Double // Ambient air temperature (-30C to +50C)
  elapsed_disaster_hours : Double // Hours elapsed since initial disaster occurrence
} derive(Eq, Debug)

///|
/// Create default baseline environment hazard assessment.
pub fn EnvironmentHazard::baseline() -> EnvironmentHazard {
  {
    aftershock_risk_index: 0.1,
    landslide_susceptibility: 0.1,
    flood_water_velocity_mps: 0.0,
    visibility_distance_meters: 10000.0,
    ambient_temperature_celsius: 20.0,
    elapsed_disaster_hours: 1.0,
  }
}

///|
/// Create severe earthquake aftershock environmental condition.
pub fn EnvironmentHazard::earthquake_aftershock(
  hours_elapsed : Double,
) -> EnvironmentHazard {
  let risk = if hours_elapsed <= 24.0 {
    0.8 * @math.exp(-hours_elapsed / 48.0)
  } else {
    0.2
  }
  {
    aftershock_risk_index: risk,
    landslide_susceptibility: risk * 1.2,
    flood_water_velocity_mps: 0.0,
    visibility_distance_meters: 5000.0,
    ambient_temperature_celsius: 15.0,
    elapsed_disaster_hours: hours_elapsed,
  }
}

///|
/// Create flash flood storm environmental condition.
pub fn EnvironmentHazard::flash_flood(
  water_velocity_mps : Double,
  visibility_m : Double,
) -> EnvironmentHazard {
  {
    aftershock_risk_index: 0.0,
    landslide_susceptibility: 0.7,
    flood_water_velocity_mps: water_velocity_mps,
    visibility_distance_meters: visibility_m,
    ambient_temperature_celsius: 18.0,
    elapsed_disaster_hours: 2.0,
  }
}

///|
/// Calculate speed decay multiplier due to environmental hazards.
pub fn EnvironmentHazard::compute_speed_multiplier(
  self : EnvironmentHazard,
  is_drone : Bool,
  is_boat : Bool,
) -> Double {
  if is_drone {
    let vis_mult = if self.visibility_distance_meters < 500.0 {
      0.3
    } else if self.visibility_distance_meters < 2000.0 {
      0.7
    } else {
      1.0
    }
    let temp_mult = if self.ambient_temperature_celsius < -10.0 ||
      self.ambient_temperature_celsius > 40.0 {
      0.8
    } else {
      1.0
    }
    return vis_mult * temp_mult
  }

  if is_boat {
    if self.flood_water_velocity_mps > 5.0 {
      return 0.2
    } else if self.flood_water_velocity_mps > 2.5 {
      return 0.5
    } else {
      return 0.85
    }
  }

  let aftershock_mult = 1.0 - self.aftershock_risk_index * 0.4
  let landslide_mult = 1.0 - self.landslide_susceptibility * 0.3
  let final_m = aftershock_mult * landslide_mult
  if final_m < 0.1 {
    0.1
  } else {
    final_m
  }
}

///|
/// Compute safety risk factor multiplier incurred by the environment.
pub fn EnvironmentHazard::compute_risk_multiplier(
  self : EnvironmentHazard,
) -> Double {
  1.0 + self.aftershock_risk_index * 2.0 + self.landslide_susceptibility * 1.5
}
