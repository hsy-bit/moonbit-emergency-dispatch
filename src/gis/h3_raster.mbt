///|
/// Neighboring H3 grid cells in ring traversal around a central coordinate.
pub fn H3Index::get_ring_neighbors(
  self : H3Index,
  ring_radius : Int,
) -> Array[H3Index] {
  let neighbors = Array::new()
  if ring_radius <= 0 {
    neighbors.push(self)
    return neighbors
  }

  let mut i = 1
  while i <= ring_radius {
    let grid_id_n = self.grid_id + "_r" + i.to_string()
    neighbors.push({ resolution: self.resolution, grid_id: grid_id_n })
    i = i + 1
  }

  neighbors
}

///|
/// Check if two geographic coordinates reside in the same H3 spatial grid cell.
pub fn is_same_h3_cell(
  coord1 : GeoCoord,
  coord2 : GeoCoord,
  resolution : Int,
) -> Bool {
  let h3_1 = coord1.to_h3(resolution)
  let h3_2 = coord2.to_h3(resolution)
  h3_1.grid_id == h3_2.grid_id
}
