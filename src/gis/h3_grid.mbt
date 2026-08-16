///|
/// WGS84 Geographic Coordinate Point (Latitude, Longitude).
pub(all) struct GeoCoord {
  latitude : Double // Latitude degree (-90 to +90)
  longitude : Double // Longitude degree (-180 to +180)
} derive(Eq, Debug)

///|
/// H3 Hexagonal Spatial Grid Index stub for GIS map integration.
pub(all) struct H3Index {
  resolution : Int // H3 Grid resolution level (0-15)
  grid_id : String // Hexagonal spatial cell hash identifier
} derive(Eq, Debug)

///|
/// Convert WGS84 coordinate to H3 spatial grid index stub.
pub fn GeoCoord::to_h3(self : GeoCoord, resolution : Int) -> H3Index {
  let lat_scaled = (self.latitude * 100.0).to_int()
  let lon_scaled = (self.longitude * 100.0).to_int()
  let grid_hash = "8" +
    resolution.to_string() +
    "28" +
    lat_scaled.to_string() +
    lon_scaled.to_string()
  { resolution, grid_id: grid_hash }
}

///|
/// Bounding box area defining the rescue operation boundary.
pub(all) struct BoundingBox {
  min_lat : Double // Southernmost latitude
  max_lat : Double // Northernmost latitude
  min_lon : Double // Westernmost longitude
  max_lon : Double // Easternmost longitude
} derive(Eq, Debug)

///|
/// Compute spatial bounding box enclosing a set of topological nodes.
pub fn compute_bounding_box(nodes : Array[@core.Node]) -> BoundingBox {
  let len = nodes.length()
  if len == 0 {
    return { min_lat: 0.0, max_lat: 0.0, min_lon: 0.0, max_lon: 0.0 }
  }

  let mut min_lat = nodes[0].latitude
  let mut max_lat = nodes[0].latitude
  let mut min_lon = nodes[0].longitude
  let mut max_lon = nodes[0].longitude

  let mut i = 1
  while i < len {
    let lat = nodes[i].latitude
    let lon = nodes[i].longitude
    if lat < min_lat {
      min_lat = lat
    }
    if lat > max_lat {
      max_lat = lat
    }
    if lon < min_lon {
      min_lon = lon
    }
    if lon > max_lon {
      max_lon = lon
    }
    i = i + 1
  }

  { min_lat, max_lat, min_lon, max_lon }
}
