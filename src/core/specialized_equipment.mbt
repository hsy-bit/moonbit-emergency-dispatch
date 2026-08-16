///|
/// Specialized emergency equipment category classifier.
pub(all) enum EquipmentCategory {
  HeavyExcavator // Heavy excavation and concrete clearance
  MedicalHelicopter // Aerial emergency medical evacuation helicopter
  ChemicalHazmatVehicle // Chemical fire & toxic gas containment vehicle
  AmphibiousHovercraft // Amphibious swamp/flood hovercraft
  SatelliteCommVehicle // Emergency satellite communications van
  HeavyTransportTruck // Bulk food & water transport truck
} derive(Eq, Debug)

///|
/// Fleet capacity aggregate summary across all available equipment units.
pub(all) struct FleetCapacitySummary {
  total_units : Int // Total count of equipment units
  total_payload_kg : Double // Total combined payload capacity in kg
  helicopter_count : Int // Count of aerial medical helicopters
  drone_count : Int // Count of reconnaissance & supply delivery drones
  hovercraft_count : Int // Count of flood amphibious hovercrafts
  hazmat_certified_count : Int // Count of explosion-proof certified vehicles
} derive(Eq, Debug)

///|
/// Create a specialized medical rescue helicopter.
pub fn Equipment::create_medical_helicopter(
  id : Int,
  name : String,
  depot_id : Int,
) -> Equipment {
  {
    id,
    name,
    power_type: PowerType::GasolineMedium,
    max_payload_kg: 800.0,
    max_speed_kph: 220.0,
    explosion_proof: ExplosionProofLevel::Basic,
    energy_consumption_per_km: 0.80,
    is_amphibious: false,
    is_drone: true,
    home_depot_id: depot_id,
    available_time: 0.0,
  }
}

///|
/// Create an amphibious flood hovercraft unit.
pub fn Equipment::create_amphibious_hovercraft(
  id : Int,
  name : String,
  depot_id : Int,
) -> Equipment {
  {
    id,
    name,
    power_type: PowerType::GasolineMedium,
    max_payload_kg: 1500.0,
    max_speed_kph: 65.0,
    explosion_proof: ExplosionProofLevel::Basic,
    energy_consumption_per_km: 0.60,
    is_amphibious: true,
    is_drone: false,
    home_depot_id: depot_id,
    available_time: 0.0,
  }
}

///|
/// Create a emergency satellite communication command van.
pub fn Equipment::create_satellite_comm_van(
  id : Int,
  name : String,
  depot_id : Int,
) -> Equipment {
  {
    id,
    name,
    power_type: PowerType::DieselHeavy,
    max_payload_kg: 2500.0,
    max_speed_kph: 90.0,
    explosion_proof: ExplosionProofLevel::High,
    energy_consumption_per_km: 0.40,
    is_amphibious: false,
    is_drone: false,
    home_depot_id: depot_id,
    available_time: 0.0,
  }
}

///|
/// Summarize total operational capacity across an array of equipment units.
pub fn summarize_fleet_capacity(
  fleet : Array[Equipment],
) -> FleetCapacitySummary {
  let mut total_payload = 0.0
  let mut helico_cnt = 0
  let mut drone_cnt = 0
  let mut hover_cnt = 0
  let mut hazmat_cnt = 0

  let len = fleet.length()
  let mut i = 0
  while i < len {
    let eq = fleet[i]
    total_payload = total_payload + eq.max_payload_kg

    if eq.is_drone && eq.max_speed_kph > 180.0 {
      helico_cnt = helico_cnt + 1
    } else if eq.is_drone {
      drone_cnt = drone_cnt + 1
    }

    if eq.is_amphibious {
      hover_cnt = hover_cnt + 1
    }

    if eq.explosion_proof == ExplosionProofLevel::High ||
      eq.explosion_proof == ExplosionProofLevel::MilitaryGrade {
      hazmat_cnt = hazmat_cnt + 1
    }

    i = i + 1
  }

  {
    total_units: len,
    total_payload_kg: total_payload,
    helicopter_count: helico_cnt,
    drone_count: drone_cnt,
    hovercraft_count: hover_cnt,
    hazmat_certified_count: hazmat_cnt,
  }
}
