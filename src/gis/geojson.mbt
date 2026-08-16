///|
/// Export graph topology nodes and edges to standard GeoJSON FeatureCollection string.
pub fn export_graph_geojson(graph : @graph.DynamicGraph) -> String {
  let buf = StringBuilder::new()
  buf.write_string("{\n")
  buf.write_string("  \"type\": \"FeatureCollection\",\n")
  buf.write_string("  \"features\": [\n")

  let mut first = true

  for _, node in graph.nodes {
    if !first {
      buf.write_string(",\n")
    }
    first = false
    buf.write_string("    {\n")
    buf.write_string("      \"type\": \"Feature\",\n")
    buf.write_string("      \"geometry\": {\n")
    buf.write_string("        \"type\": \"Point\",\n")
    buf.write_string("        \"coordinates\": [")
    buf.write_string(node.longitude.to_string())
    buf.write_string(", ")
    buf.write_string(node.latitude.to_string())
    buf.write_string("]\n")
    buf.write_string("      },\n")
    buf.write_string("      \"properties\": {\n")
    buf.write_string("        \"id\": ")
    buf.write_string(node.id.to_string())
    buf.write_string(",\n")
    buf.write_string("        \"name\": \"")
    buf.write_string(node.name)
    buf.write_string("\",\n")
    buf.write_string("        \"type\": \"")
    buf.write_string(node.node_type.to_string())
    buf.write_string("\"\n")
    buf.write_string("      }\n")
    buf.write_string("    }")
  }

  buf.write_string("\n  ]\n}")
  buf.to_string()
}

///|
/// Export single vehicle dispatch route to GeoJSON LineString string.
pub fn export_route_geojson(
  route : @dispatch.VehicleRoute,
  graph : @graph.DynamicGraph,
) -> String {
  let buf = StringBuilder::new()
  buf.write_string("{\n")
  buf.write_string("  \"type\": \"Feature\",\n")
  buf.write_string("  \"geometry\": {\n")
  buf.write_string("    \"type\": \"LineString\",\n")
  buf.write_string("    \"coordinates\": [\n")

  let coords = Array::new()
  let depot_node = graph.nodes.get(route.depot_id)
  match depot_node {
    Some(d) => coords.push(d)
    None => ()
  }

  let len = route.visit_sequence.length()
  let mut i = 0
  while i < len {
    match graph.nodes.get(route.visit_sequence[i]) {
      Some(n) => coords.push(n)
      None => ()
    }
    i = i + 1
  }

  match depot_node {
    Some(d) => coords.push(d)
    None => ()
  }

  let c_len = coords.length()
  let mut idx = 0
  while idx < c_len {
    buf.write_string("      [")
    buf.write_string(coords[idx].longitude.to_string())
    buf.write_string(", ")
    buf.write_string(coords[idx].latitude.to_string())
    buf.write_string("]")
    if idx < c_len - 1 {
      buf.write_string(",")
    }
    buf.write_string("\n")
    idx = idx + 1
  }

  buf.write_string("    ]\n")
  buf.write_string("  },\n")
  buf.write_string("  \"properties\": {\n")
  buf.write_string("    \"equipment_id\": ")
  buf.write_string(route.equipment_id.to_string())
  buf.write_string(",\n")
  buf.write_string("    \"distance_km\": ")
  buf.write_string(route.total_distance_km.to_string())
  buf.write_string(",\n")
  buf.write_string("    \"travel_time_min\": ")
  buf.write_string(route.total_travel_time.to_string())
  buf.write_string("\n")
  buf.write_string("  }\n")
  buf.write_string("}")

  buf.to_string()
}
