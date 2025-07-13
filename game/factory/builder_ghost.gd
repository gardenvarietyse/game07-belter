class_name BuilderGhost
extends Node3D

enum GhostMode {
  # ghost displays a single mesh at some location
  MESH,
  # ghost is a scene whose root has an Array[Vector3] called points
  SCENE_POINTS,
}

const BASIC_MESH_GHOST_SCENE: PackedScene = preload("res://game/factory/buildable/basic_mesh_ghost.tscn")
const GHOST_COLOR_VALID: Color = Color("#156ed49f")
const GHOST_COLOR_INVALID: Color = Color("#d4156e9f")

signal placement_valid
signal placement_invalid

func on_placement_valid() -> void:
  placement_valid.emit()

func on_placement_invalid() -> void:
  placement_invalid.emit()

var _ghost_mode: GhostMode = GhostMode.MESH
var ghost_instance: Node3D = null
var ghost_material: StandardMaterial3D = null
var ghost_mode: GhostMode:
  get:
    return _ghost_mode
  set(value):
    if _ghost_ready:
      push_error("Cannot change ghost mode after it has been initialized")
      return

    _ghost_mode = value

var _ghost_ready: bool = false

#
# ghost area for mesh
#

var ghost_area: Area3D = null

func create_ghost_area() -> void:
  if ghost_area:
    push_error("Ghost area already exists")
    return
  if not ghost_instance:
    push_error("Cannot create ghost area without ghost instance")

  ghost_area = Area3D.new()
  ghost_area.collision_layer = PhysicsLayer.BUILDER_GHOST
  ghost_area.collision_mask = PhysicsLayer.BUILDABLE | PhysicsLayer.RESOURCE_PATCH | PhysicsLayer.PLAYER | PhysicsLayer.NPC

  var ghost_aabb = ghost_instance.get_aabb()

  var ghost_area_shape = CollisionShape3D.new()
  ghost_area_shape.shape = BoxShape3D.new()
  ghost_area_shape.shape.extents = ghost_aabb.size * 0.5 * 0.99

  ghost_area.add_child(ghost_area_shape)
  ghost_instance.add_child(ghost_area)

func update_ghost_area() -> void:
  if not ghost_area:
    return

  var ghost_aabb = ghost_instance.get_aabb()
  ghost_area.global_transform.origin = ghost_instance.global_transform.origin

  var ghost_area_shape: CollisionShape3D = NodeTools.get_collision_shape(ghost_area)
  if not ghost_area_shape:
    push_error("Ghost area does not have a collision shape")
    return

  ghost_area_shape.shape.extents = ghost_aabb.size * 0.5 * 0.99

#
# ghost api
#

func show_ghost() -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot show")
    return

  if ghost_instance:
    ghost_instance.visible = true

  if ghost_area:
    ghost_area.monitoring = true

func hide_ghost() -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot hide")
    return

  if ghost_instance:
    ghost_instance.visible = false
  if ghost_area:
    ghost_area.monitoring = false

func create_ghost(mode: GhostMode, buildable: BuildableResource, material: StandardMaterial3D) -> void:
  if _ghost_ready:
    push_error("Cannot create ghost after it has been initialized")
    return

  if not buildable:
    push_error("Cannot create ghost without buildable resource")
    return

  if not material:
    push_error("Cannot create ghost without material")
    return

  _ghost_mode = mode
  ghost_material = material

  if mode == GhostMode.MESH:
    ghost_instance = BASIC_MESH_GHOST_SCENE.instantiate() as BasicMeshGhost
    if not ghost_instance:
      push_error("Failed to instantiate BasicMeshGhost")
      return

    ghost_instance.buildable_resource = buildable
    ghost_instance.visible = false
    ghost_instance.material = material

    add_child(ghost_instance)
    
    ghost_instance.placement_valid.connect(on_placement_valid)
    ghost_instance.placement_invalid.connect(on_placement_invalid)

    ghost_instance.init()
    
    # create_ghost_area()

  elif mode == GhostMode.SCENE_POINTS:
    print("SCENE_POINTS not implemented!!!")
    return
  else:
    push_error("Unknown GhostMode: %s" % str(mode))
    return

  _ghost_ready = true

func update_ghost(points: Array[Vector3], offset: Vector3 = Vector3.ZERO) -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot update points")
    return

  if points.size() < 1:
      push_error("points must contain at least one point")
      return

  offset = ghost_instance.global_transform.basis * offset

  if ghost_mode == GhostMode.SCENE_POINTS:
    if not "points" in ghost_instance:
      push_error("Ghost instance does not have 'points' property")
      return

    var offset_points: Array[Vector3] = []
    for point in points:
      offset_points.append(point)
    ghost_instance.points = offset_points

  elif ghost_mode == GhostMode.MESH:
    if not ghost_instance:
      push_error("Ghost instance is null, cannot update mesh position")
      return

    ghost_instance.points[0] = Vector3(points[0]) + offset
  else:
    push_error("Unknown GhostMode: %s" % str(ghost_mode))
    return

  update_ghost_area()
  update_placement_is_valid()

func rotate_ghost(ccw: bool) -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot rotate")
    return

  if ghost_mode == GhostMode.SCENE_POINTS:
    push_error("Cannot rotate ghost in SCENE_POINTS mode")
    return

  if not ghost_instance:
    push_error("Ghost instance is null, cannot rotate mesh")
    return

  var direction: float = 1 if ccw else -1
  ghost_instance.global_transform.basis = Basis().rotated(Vector3.UP, PI / 2 * direction) * ghost_instance.global_transform.basis
  update_ghost_area()
  update_placement_is_valid()

func update_placement_is_valid() -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot update placement validity")
    return

func build(root: Node3D) -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot build")

    return

  if not ghost_instance:
    push_error("Ghost instance is null, cannot build")
    return

  if not root:
    push_error("Root node is null, cannot build")
    return

  if not "build" in ghost_instance:
    push_error("Ghost instance does not have 'build' method")
    return

  ghost_instance.build(root)

  # var overlapping_areas: int = 0
  # var overlapping_bodies: int = 0

  # if ghost_mode == GhostMode.MESH:
  #   if not ghost_area:
  #     push_error("Ghost area is not created, cannot update placement validity")
  #     return

  #   overlapping_areas = ghost_area.get_overlapping_areas().size()
  #   overlapping_bodies = ghost_area.get_overlapping_bodies().size()

  # elif ghost_mode == GhostMode.SCENE_POINTS:
  #   var ghost_areas: Array[Area3D] = NodeTools.find_all(ghost_instance, func(child: Node):
  #     return child is Area3D
  #   )
  #   var ghost_bodies: Array[Node3D] = NodeTools.find_all(ghost_instance, func(child: Node):
  #     return child is Node3D and not (child is Area3D)
  #   )

  #   for area in ghost_areas:
  #     overlapping_areas += area.get_overlapping_areas().size()

  #   for body in ghost_bodies:
  #     overlapping_bodies += body.get_overlapping_bodies().size()

  # var valid_placement: bool = overlapping_areas > 0
  # valid_placement = valid_placement and overlapping_bodies == 0

  # if valid_placement:
  #   if ghost_material:
  #     ghost_material.albedo_color = GHOST_COLOR_VALID
  #     ghost_material.emission = GHOST_COLOR_VALID

  #   placement_valid.emit()

  # else:
  #   if ghost_material:
  #     ghost_material.albedo_color = GHOST_COLOR_INVALID
  #     ghost_material.emission = GHOST_COLOR_INVALID

  #   placement_invalid.emit()
