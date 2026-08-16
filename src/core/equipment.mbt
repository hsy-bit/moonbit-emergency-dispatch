///|
/// Explosion proof certification level for operating in chemical fires or gas leak areas.
pub(all) enum ExplosionProofLevel {
  None // Standard vehicle, no explosion proof certification
  Basic // Dust and spark resistant
  High // Certified for hazardous gas environments (Ex d II B T4)
  MilitaryGrade // Maximum armor and explosion containment
} derive(Eq, Debug)

///|
/// Equipment propulsion energy source type.
pub(all) enum PowerType {
  DieselHeavy // Diesel engine (heavy trucks, excavators)
  GasolineMedium // Gasoline vehicle (light rescue vans)
  ElectricBattery // Battery electric vehicle or drone
  HydrogenFuelCell // Hydrogen fuel cell clean power
} derive(Eq, Debug)

///|
/// Specialized rescue equipment vehicle unit specification.
pub(all) struct Equipment {
  id : Int // Unique equipment serial ID
  name : String // Name of vehicle or drone unit
  power_type : PowerType // Energy source type
  max_payload_kg : Double // Maximum cargo load capacity in kg
  max_speed_kph : Double // Maximum design speed km/h
  explosion_proof : ExplosionProofLevel // Hazard safety level
  energy_consumption_per_km : Double // Liters or kWh per km
  is_amphibious : Bool // Can navigate flooded roads/rivers
  is_drone : Bool // Aerial autonomous drone capability
  home_depot_id : Int // Origin depot location ID
  available_time : Double // Time when equipment becomes available (minutes)
} derive(Eq, Debug)

///|
/// Create a standard heavy diesel rescue truck.
pub fn Equipment::create_heavy_truck(
  id : Int,
  name : String,
  depot_id : Int,
  payload_kg : Double,
) -> Equipment {
  {
    id,
    name,
    power_type: PowerType::DieselHeavy,
    max_payload_kg: payload_kg,
    max_speed_kph: 80.0,
    explosion_proof: ExplosionProofLevel::None,
    energy_consumption_per_km: 0.35,
    is_amphibious: false,
    is_drone: false,
    home_depot_id: depot_id,
    available_time: 0.0,
  }
}

///|
/// Create a high-end explosion-proof chemical rescue vehicle.
pub fn Equipment::create_ex_proof_vehicle(
  id : Int,
  name : String,
  depot_id : Int,
) -> Equipment {
  {
    id,
    name,
    power_type: PowerType::DieselHeavy,
    max_payload_kg: 3000.0,
    max_speed_kph: 70.0,
    explosion_proof: ExplosionProofLevel::High,
    energy_consumption_per_km: 0.45,
    is_amphibious: false,
    is_drone: false,
    home_depot_id: depot_id,
    available_time: 0.0,
  }
}

///|
/// Create an emergency supply delivery drone.
pub fn Equipment::create_rescue_drone(
  id : Int,
  name : String,
  depot_id : Int,
) -> Equipment {
  {
    id,
    name,
    power_type: PowerType::ElectricBattery,
    max_payload_kg: 120.0,
    max_speed_kph: 110.0,
    explosion_proof: ExplosionProofLevel::Basic,
    energy_consumption_per_km: 0.15,
    is_amphibious: false,
    is_drone: true,
    home_depot_id: depot_id,
    available_time: 0.0,
  }
}

///|
/// Create an amphibious flood rescue boat/vehicle.
pub fn Equipment::create_amphibious_boat(
  id : Int,
  name : String,
  depot_id : Int,
) -> Equipment {
  {
    id,
    name,
    power_type: PowerType::GasolineMedium,
    max_payload_kg: 2000.0,
    max_speed_kph: 50.0,
    explosion_proof: ExplosionProofLevel::Basic,
    energy_consumption_per_km: 0.50,
    is_amphibious: true,
    is_drone: false,
    home_depot_id: depot_id,
    available_time: 0.0,
  }
}

///|
/// Calculate total energy consumed for traversing a distance carrying a given payload weight ratio.
pub fn Equipment::compute_energy_consumed(
  self : Equipment,
  distance_km : Double,
  current_payload_kg : Double,
) -> Double {
  let load_ratio = if self.max_payload_kg > 0.0 {
    current_payload_kg / self.max_payload_kg
  } else {
    0.0
  }
  let payload_factor = 1.0 + load_ratio * 0.4
  self.energy_consumption_per_km * distance_km * payload_factor
}
