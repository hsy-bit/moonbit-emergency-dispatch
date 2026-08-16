///|
/// Specialized error types for emergency dispatch operations.
pub(all) suberror DispatchError {
  NodeNotFound(Int)
  DepotCapacityExceeded(
    depot_id~ : Int,
    requested~ : Double,
    capacity~ : Double
  )
  VehiclePayloadExceeded(vehicle_id~ : Int, payload~ : Double, limit~ : Double)
  TimeWindowViolation(node_id~ : Int, arrival~ : Double, latest~ : Double)
  ImpassableRoute(from_id~ : Int, to_id~ : Int, reason~ : String)
  EmptyFleetAvailable
  InvalidParameter(String)
} derive(Eq, Debug)

///|
/// Format human readable message for DispatchError.
pub fn DispatchError::to_string(self : DispatchError) -> String {
  match self {
    NodeNotFound(id) =>
      "Node ID " + id.to_string() + " not found in network graph"
    DepotCapacityExceeded(depot_id~, requested~, capacity~) =>
      "Depot " +
      depot_id.to_string() +
      " capacity exceeded: requested " +
      requested.to_string() +
      " > max " +
      capacity.to_string()
    VehiclePayloadExceeded(vehicle_id~, payload~, limit~) =>
      "Vehicle " +
      vehicle_id.to_string() +
      " payload exceeded: loaded " +
      payload.to_string() +
      " kg > limit " +
      limit.to_string() +
      " kg"
    TimeWindowViolation(node_id~, arrival~, latest~) =>
      "Time window violation at node " +
      node_id.to_string() +
      ": arrived at " +
      arrival.to_string() +
      " min > latest deadline " +
      latest.to_string() +
      " min"
    ImpassableRoute(from_id~, to_id~, reason~) =>
      "Route from " +
      from_id.to_string() +
      " to " +
      to_id.to_string() +
      " is impassable: " +
      reason
    EmptyFleetAvailable => "No available rescue equipment units in fleet"
    InvalidParameter(msg) => "Invalid parameter: " + msg
  }
}
