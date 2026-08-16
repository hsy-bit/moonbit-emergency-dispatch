///|
/// Represents the classification of topological graph nodes in an emergency rescue network.
pub(all) enum NodeType {
  DisasterSite // Disaster epicenter, demand site requiring emergency rescue
  Depot // Emergency supply warehouse/depot storing rescue equipment
  Shelter // Emergency evacuation shelter or field hospital
  TransferNode // Transportation junction or road intersection
} derive(Eq, Debug)

///|
/// String representation of NodeType for serialization.
pub fn NodeType::to_string(self : NodeType) -> String {
  match self {
    DisasterSite => "DisasterSite"
    Depot => "Depot"
    Shelter => "Shelter"
    TransferNode => "TransferNode"
  }
}

///|
/// Urgent classification level for disaster sites.
pub(all) enum UrgencyLevel {
  Low // Low urgency, standard dispatch window
  Medium // Medium urgency, moderate priority
  High // High urgency, rapid response required
  Critical // Critical life-threatening emergency, immediate priority
} derive(Eq, Debug)

///|
/// Time window constraint (start time, end time in minutes from emergency onset).
pub(all) struct TimeWindow {
  earliest : Double // Earliest acceptable arrival time (minutes)
  latest : Double // Latest acceptable arrival time before severe risk escalation
  max_delay : Double // Maximum tolerable soft delay penalty threshold
} derive(Eq, Debug)

///|
/// Create a new TimeWindow instance with safe boundary validation.
pub fn TimeWindow::new(
  earliest : Double,
  latest : Double,
  max_delay : Double,
) -> TimeWindow {
  let e = if earliest < 0.0 { 0.0 } else { earliest }
  let l = if latest < e { e + 1.0 } else { latest }
  let m = if max_delay < 0.0 { 0.0 } else { max_delay }
  { earliest: e, latest: l, max_delay: m }
}

///|
/// Check if an arrival time falls within the strict hard time window.
pub fn TimeWindow::is_feasible(
  self : TimeWindow,
  arrival_time : Double,
) -> Bool {
  arrival_time >= self.earliest && arrival_time <= self.latest
}

///|
/// Compute soft time window penalty for arrival times past the latest threshold.
pub fn TimeWindow::penalty(self : TimeWindow, arrival_time : Double) -> Double {
  if arrival_time <= self.latest {
    0.0
  } else if arrival_time <= self.latest + self.max_delay {
    let excess = arrival_time - self.latest
    excess * 1.5
  } else {
    let excess = arrival_time - self.latest
    excess * 5.0 + 100.0
  }
}

///|
/// Emergency material demand specification for a disaster node.
pub(all) struct ResourceDemand {
  medical_kits : Int // Count of urgent medical & surgical kits
  heavy_machinery : Int // Count of heavy rescue machinery units (digger, life finder)
  life_boats : Int // Count of flood rescue life boats
  drones : Int // Count of aerial reconnaissance/supply drones
  food_water_tons : Double // Tons of food, water, and thermal blankets
} derive(Eq, Debug)

///|
/// Create a default empty resource demand.
pub fn ResourceDemand::empty() -> ResourceDemand {
  {
    medical_kits: 0,
    heavy_machinery: 0,
    life_boats: 0,
    drones: 0,
    food_water_tons: 0.0,
  }
}

///|
/// Check if a demand is completely satisfied (all counts <= 0).
pub fn ResourceDemand::is_satisfied(self : ResourceDemand) -> Bool {
  self.medical_kits <= 0 &&
  self.heavy_machinery <= 0 &&
  self.life_boats <= 0 &&
  self.drones <= 0 &&
  self.food_water_tons <= 0.0
}

///|
/// Topological node representing a physical location in the emergency area.
pub(all) struct Node {
  id : Int // Unique numeric node identifier
  name : String // Human readable location identifier
  node_type : NodeType // Category of node (Site, Depot, Shelter, Transfer)
  latitude : Double // WGS84 Latitude degree
  longitude : Double // WGS84 Longitude degree
  elevation : Double // Elevation above sea level in meters
  time_window : TimeWindow // Operational time window for dispatch/evacuation
  urgency : UrgencyLevel // Disaster urgency classification
  demand : ResourceDemand // Resource requirement (empty for depots/shelters)
  population_count : Int // Affected population at site or capacity at shelter
} derive(Eq, Debug)

///|
/// Construct a disaster site node with required payload details.
pub fn Node::create_disaster_site(
  id : Int,
  name : String,
  lat : Double,
  lon : Double,
  elevation : Double,
  tw : TimeWindow,
  urgency : UrgencyLevel,
  demand : ResourceDemand,
  population : Int,
) -> Node {
  {
    id,
    name,
    node_type: NodeType::DisasterSite,
    latitude: lat,
    longitude: lon,
    elevation,
    time_window: tw,
    urgency,
    demand,
    population_count: population,
  }
}

///|
/// Construct an emergency depot warehouse node.
pub fn Node::create_depot(
  id : Int,
  name : String,
  lat : Double,
  lon : Double,
  elevation : Double,
) -> Node {
  let tw = TimeWindow::new(0.0, 1440.0, 0.0)
  {
    id,
    name,
    node_type: NodeType::Depot,
    latitude: lat,
    longitude: lon,
    elevation,
    time_window: tw,
    urgency: UrgencyLevel::Low,
    demand: ResourceDemand::empty(),
    population_count: 0,
  }
}

///|
/// Construct an emergency evacuation shelter node.
pub fn Node::create_shelter(
  id : Int,
  name : String,
  lat : Double,
  lon : Double,
  elevation : Double,
  capacity : Int,
) -> Node {
  let tw = TimeWindow::new(0.0, 1440.0, 0.0)
  {
    id,
    name,
    node_type: NodeType::Shelter,
    latitude: lat,
    longitude: lon,
    elevation,
    time_window: tw,
    urgency: UrgencyLevel::Low,
    demand: ResourceDemand::empty(),
    population_count: capacity,
  }
}

///|
/// Compute Euclidean distance approximation in kilometers between two geographic nodes.
pub fn Node::distance_km(self : Node, other : Node) -> Double {
  let dlat = (self.latitude - other.latitude) * 111.0
  let avg_lat_rad = (self.latitude + other.latitude) /
    2.0 *
    0.017453292519943295
  let dlon = (self.longitude - other.longitude) * 111.0 * @math.cos(avg_lat_rad)
  let dele = (self.elevation - other.elevation) / 1000.0
  Double::sqrt(dlat * dlat + dlon * dlon + dele * dele)
}
