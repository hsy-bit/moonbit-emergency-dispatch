///|
test "Snapshot test for Node representation" {
  let n = Node::create_depot(1, "Main Reserve Depot", 30.0, 120.0, 100.0)
  inspect(n.id, content="1")
  inspect(n.name, content="Main Reserve Depot")
}
