///|
/// Road status classification following disaster impact.
pub(all) enum RoadCondition {
  Intact // Intact highway/road, nominal speed
  MinorDamage // Minor debris or water accumulation, slight speed decay
  SevereDamage // Severe road collapse or bridge damage, heavy speed decay
  Submerged // Completely flooded, passable only by amphibious or boat equipment
  Blocked // Entirely impassable due to landslide or structure collapse
} derive(Eq, Debug)

///|
/// Weather impact level during emergency response.
pub(all) enum WeatherSeverity {
  Clear // Clear weather, optimal visibility
  RainHeavy // Heavy rainstorm, reducing traction and speed
  FogDense // Dense fog, limiting speed and air drone operations
  StormTyphoon // Severe storm/typhoon, blocking aerial operations
} derive(Eq, Debug)

///|
/// Dynamic edge impedance model capturing physical length, damage, decay, and risk factors.
pub(all) struct EdgeImpedance {
  from_node : Int // Origin node ID
  to_node : Int // Destination node ID
  base_distance_km : Double // Nominal physical distance (km)
  road_condition : RoadCondition // Physical damage state of road segment
  speed_limit_kph : Double // Standard nominal speed limit (km/h)
  risk_factor : Double // Secondary disaster risk score (0.0 safe -> 1.0 extreme hazard)
  gradient_slope : Double // Incline/decline grade (-0.1 to +0.1)
  is_air_corridor : Bool // True if this link is an aerial flight path for drones
  is_waterway : Bool // True if this link is a river or flooded navigation path
} derive(Eq, Debug)

///|
/// Construct a default intact land road segment.
pub fn EdgeImpedance::new_road(
  from_node : Int,
  to_node : Int,
  distance_km : Double,
  speed_limit : Double,
  risk : Double,
) -> EdgeImpedance {
  {
    from_node,
    to_node,
    base_distance_km: distance_km,
    road_condition: RoadCondition::Intact,
    speed_limit_kph: speed_limit,
    risk_factor: risk,
    gradient_slope: 0.0,
    is_air_corridor: false,
    is_waterway: false,
  }
}

///|
/// Calculate dynamic effective speed (km/h) considering damage, weather, and slope.
pub fn EdgeImpedance::effective_speed(
  self : EdgeImpedance,
  weather : WeatherSeverity,
  is_amphibious : Bool,
  is_drone : Bool,
) -> Double {
  if self.road_condition == RoadCondition::Blocked {
    return 0.0
  }
  if self.is_waterway && !is_amphibious && !is_drone {
    return 0.0
  }
  if self.is_air_corridor {
    if !is_drone {
      return 0.0
    }
    match weather {
      StormTyphoon => return 0.0
      FogDense => return self.speed_limit_kph * 0.4
      RainHeavy => return self.speed_limit_kph * 0.7
      Clear => return self.speed_limit_kph
    }
  }

  let damage_multiplier = match self.road_condition {
    Intact => 1.0
    MinorDamage => 0.75
    SevereDamage => 0.40
    Submerged => if is_amphibious { 0.60 } else { 0.0 }
    Blocked => 0.0
  }

  let weather_multiplier = match weather {
    Clear => 1.0
    RainHeavy => 0.80
    FogDense => 0.65
    StormTyphoon => 0.35
  }

  let slope_multiplier = if self.gradient_slope > 0.0 {
    1.0 - self.gradient_slope * 2.0
  } else {
    1.0 + self.gradient_slope * 0.5
  }

  let final_speed = self.speed_limit_kph *
    damage_multiplier *
    weather_multiplier *
    slope_multiplier
  if final_speed < 1.0 {
    1.0
  } else {
    final_speed
  }
}

///|
/// Compute travel time in minutes over the road segment.
pub fn EdgeImpedance::travel_time_minutes(
  self : EdgeImpedance,
  weather : WeatherSeverity,
  is_amphibious : Bool,
  is_drone : Bool,
) -> Double {
  let speed = self.effective_speed(weather, is_amphibious, is_drone)
  if speed <= 0.0 {
    1000000000.0 // Impassable route delay
  } else {
    self.base_distance_km / speed * 60.0
  }
}

///|
/// Compute total risk cost incurred when traversing this edge segment.
pub fn EdgeImpedance::traversal_risk_cost(
  self : EdgeImpedance,
  weather : WeatherSeverity,
) -> Double {
  let base_risk = self.risk_factor * self.base_distance_km
  let weather_risk_mult = match weather {
    Clear => 1.0
    RainHeavy => 1.4
    FogDense => 1.6
    StormTyphoon => 2.5
  }
  let condition_risk_mult = match self.road_condition {
    Intact => 1.0
    MinorDamage => 1.3
    SevereDamage => 2.0
    Submerged => 2.8
    Blocked => 10.0
  }
  base_risk * weather_risk_mult * condition_risk_mult
}
