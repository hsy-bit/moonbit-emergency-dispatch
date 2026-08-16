///|
test "GeoCoord to H3 grid index conversion" {
  let coord : GeoCoord = { latitude: 30.2741, longitude: 120.1551 }
  let h3 = coord.to_h3(8)
  inspect(h3.resolution, content="8")
  inspect(h3.grid_id.length() > 0, content="true")
}

///|
test "Bounding box computation for geographic nodes" {
  let n1 = @core.Node::create_depot(1, "Depot West", 30.0, 120.0, 0.0)
  let n2 = @core.Node::create_shelter(2, "Shelter East", 30.5, 120.8, 50.0, 500)

  let bbox = compute_bounding_box([n1, n2])
  inspect(bbox.min_lat, content="30")
  inspect(bbox.max_lat, content="30.5")
  inspect(bbox.min_lon, content="120")
  inspect(bbox.max_lon, content="120.8")
}

///|
test "GeoJSON graph export formatting" {
  let g = @graph.DynamicGraph::new()
  let n = @core.Node::create_depot(1, "Main Depot", 30.0, 120.0, 0.0)
  g.add_node(n)

  let geojson = export_graph_geojson(g)
  inspect(geojson.length() > 50, content="true")
}
