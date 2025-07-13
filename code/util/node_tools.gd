class_name NodeTools
extends Object

static func get_mesh_instance(parent: Node) -> MeshInstance3D:
  for child: Node in parent.get_children():
    if child is MeshInstance3D:
      return child
      
  return null

static func get_light(parent: Node) -> Light3D:
  for child: Node in parent.get_children():
    if child is Light3D:
      return child
      
  return null

static func get_collision_shape(parent: Node) -> CollisionShape3D:
  for child: Node in parent.get_children():
    if child is CollisionShape3D:
      return child
      
  return null

static func find(parent: Node, predicate: Callable) -> Node:
  for child: Node in parent.get_children():
    if predicate.call(child):
      return child

    var grandchild: Node = NodeTools.find(child, predicate)
    if grandchild:
      return grandchild
      
  return null

static func find_all(parent: Node, predicate: Callable, ignore_list: Array[String] = []) -> Array:
  var result: Array = []
  for child: Node in parent.get_children():
    if ignore_list.has(child.name):
      continue

    if predicate.call(child):
      result.append(child)

    var grandchild: Array = NodeTools.find_all(child, predicate)
    if grandchild.size() > 0:
      result.append_array(grandchild)
      
  return result

# by u/Magodra
static func get_node_aabb(node: Node, exclude_top_level_transform: bool = true) -> AABB:
  var bounds: AABB = AABB()

  if node.is_queued_for_deletion():
    return bounds

  if node is VisualInstance3D:
    bounds = node.get_aabb();

  for child in node.get_children():
    var child_bounds: AABB = get_node_aabb(child, false)
    if bounds.size == Vector3.ZERO:
      bounds = child_bounds
    else:
      bounds = bounds.merge(child_bounds)

  if !exclude_top_level_transform:
    bounds = node.transform * bounds

  return bounds
