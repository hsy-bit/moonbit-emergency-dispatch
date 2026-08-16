///|
/// Prioritized disaster demand item for triaging rescue operations.
pub(all) struct PrioritizedDemandItem {
  site_id : Int // Disaster site node ID
  urgency : UrgencyLevel // Disaster urgency classification
  demand : ResourceDemand // Requested emergency materials
  weighted_priority_score : Double // Priority score (higher score receives earlier dispatch)
} derive(Eq, Debug)

///|
/// Compute priority score for a disaster site node considering urgency, population, and time window.
pub fn compute_site_priority_score(node : Node) -> Double {
  let urgency_weight = match node.urgency {
    Critical => 100.0
    High => 50.0
    Medium => 20.0
    Low => 5.0
  }

  let pop_factor = Double::from_int(node.population_count) * 0.1
  let time_factor = if node.time_window.latest > 0.0 {
    1000.0 / node.time_window.latest
  } else {
    100.0
  }

  urgency_weight * 10.0 + pop_factor + time_factor
}

///|
/// Triage array of disaster sites into a prioritized demand queue ordered from highest to lowest priority.
pub fn triage_disaster_sites(
  sites : Array[Node],
) -> Array[PrioritizedDemandItem] {
  let queue = Array::new()
  let len = sites.length()

  let mut i = 0
  while i < len {
    let node = sites[i]
    let score = compute_site_priority_score(node)
    queue.push({
      site_id: node.id,
      urgency: node.urgency,
      demand: node.demand,
      weighted_priority_score: score,
    })
    i = i + 1
  }

  let q_len = queue.length()
  let mut a = 0
  while a < q_len - 1 {
    let mut b = a + 1
    while b < q_len {
      if queue[b].weighted_priority_score > queue[a].weighted_priority_score {
        let tmp = queue[a]
        queue[a] = queue[b]
        queue[b] = tmp
      }
      b = b + 1
    }
    a = a + 1
  }

  queue
}

///|
/// Split a large resource demand into smaller deliverable partial batches matching vehicle capacity limits.
pub fn split_demand_for_capacity(
  demand : ResourceDemand,
  max_vehicle_payload_kg : Double,
) -> Array[ResourceDemand] {
  let total_kg = Double::from_int(demand.medical_kits) * 10.0 +
    Double::from_int(demand.heavy_machinery) * 1500.0 +
    Double::from_int(demand.life_boats) * 400.0 +
    demand.food_water_tons * 1000.0

  if total_kg <= max_vehicle_payload_kg || max_vehicle_payload_kg <= 0.0 {
    return [demand]
  }

  let splits = Array::new()
  let num_splits = ((total_kg + max_vehicle_payload_kg - 1.0) /
  max_vehicle_payload_kg).to_int()

  let kits_per_split = demand.medical_kits / num_splits
  let heavy_per_split = demand.heavy_machinery / num_splits
  let boats_per_split = demand.life_boats / num_splits
  let food_per_split = demand.food_water_tons / Double::from_int(num_splits)

  let mut s = 0
  while s < num_splits {
    splits.push({
      medical_kits: kits_per_split,
      heavy_machinery: heavy_per_split,
      life_boats: boats_per_split,
      drones: demand.drones / num_splits,
      food_water_tons: food_per_split,
    })
    s = s + 1
  }

  splits
}
