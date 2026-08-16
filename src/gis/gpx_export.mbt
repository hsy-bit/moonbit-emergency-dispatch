///|
/// Export vehicle dispatch route to standard GPX 1.1 XML format for handheld GPS devices and mobile navigation apps.
pub fn export_route_gpx(
  route : @dispatch.VehicleRoute,
  graph : @graph.DynamicGraph,
) -> String {
  let buf = StringBuilder::new()
  buf.write_string("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n")
  buf.write_string(
    "<gpx version=\"1.1\" creator=\"MoonBit Emergency Dispatch Engine\">\n",
  )
  buf.write_string("  <trk>\n")
  buf.write_string("    <name>Rescue Route Vehicle #")
  buf.write_string(route.equipment_id.to_string())
  buf.write_string("</name>\n")
  buf.write_string("    <trkseg>\n")

  let coords = Array::new()
  match graph.nodes.get(route.depot_id) {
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

  match graph.nodes.get(route.depot_id) {
    Some(d) => coords.push(d)
    None => ()
  }

  let c_len = coords.length()
  let mut idx = 0
  while idx < c_len {
    let node = coords[idx]
    buf.write_string("      <trkpt lat=\"")
    buf.write_string(node.latitude.to_string())
    buf.write_string("\" lon=\"")
    buf.write_string(node.longitude.to_string())
    buf.write_string("\">\n")
    buf.write_string("        <ele>")
    buf.write_string(node.elevation.to_string())
    buf.write_string("</ele>\n")
    buf.write_string("        <name>")
    buf.write_string(node.name)
    buf.write_string("</name>\n")
    buf.write_string("      </trkpt>\n")
    idx = idx + 1
  }

  buf.write_string("    </trkseg>\n")
  buf.write_string("  </trk>\n")
  buf.write_string("</gpx>")
  buf.to_string()
}
