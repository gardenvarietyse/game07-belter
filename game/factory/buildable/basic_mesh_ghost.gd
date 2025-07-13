class_name BasicMeshGhost
extends Node3D

#
# internal
#

const GHOST_COLOR_VALID: Color = Color("#156ed49f")
const GHOST_COLOR_INVALID: Color = Color("#d4156e9f")

var _ready: bool = false

@onready var mesh_instance: MeshInstance3D = $"MeshInstance3D"
@onready var ghost_area: Area3D = $"Area3D"

func init() -> void:
  if not buildable_resource:
    push_error("BuildableResource is not set")
    return


  if not mesh_instance or not ghost_area:
    push_error("MeshInstance3D or CollisionShape3D not found in BasicMeshGhost")
    return

  mesh_instance.mesh = buildable_resource.mesh

  _ready = true

  # todo: dynamic collision mask

func _physics_process(_delta: float) -> void:
  if not _ready:
    return

  if not mesh_instance or not ghost_area:
    return

  self.global_position = points[0]
  self.mesh_instance.position = mesh_instance.global_transform.basis * buildable_resource.scene_offset

  update_ghost_area()
  update_placement_is_valid()

func update_ghost_area() -> void:
  if not ghost_area:
    return

  var ghost_aabb = mesh_instance.get_aabb()
  ghost_area.global_transform.origin = mesh_instance.global_transform.origin

  var ghost_area_shape: CollisionShape3D = NodeTools.get_collision_shape(ghost_area)
  if not ghost_area_shape:
    push_error("Ghost area does not have a collision shape")
    return

  ghost_area_shape.shape.extents = ghost_aabb.size * 0.5 * 0.99

func update_placement_is_valid() -> void:
  if not ghost_area:
    push_error("Ghost area is not created, cannot update placement validity")
    return

  var valid_placement: bool = ghost_area.get_overlapping_areas().size() > 0
  valid_placement = valid_placement and ghost_area.get_overlapping_bodies().size() == 0

  if valid_placement:
    if mesh_instance.material_override:
      mesh_instance.material_override.albedo_color = GHOST_COLOR_VALID
      mesh_instance.material_override.emission = GHOST_COLOR_VALID

    placement_valid.emit()

  else:
    if mesh_instance.material_override:
      mesh_instance.material_override.albedo_color = GHOST_COLOR_INVALID
      mesh_instance.material_override.emission = GHOST_COLOR_INVALID

    placement_invalid.emit()

#
# api
# 

signal placement_valid
signal placement_invalid

@export var points: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
@export var buildable_resource: BuildableResource
@export var material: Material

func rotate_ghost(ccw: bool) -> void:
  if not _ready:
    push_error("Ghost is not ready, cannot rotate mesh")
    return

  if not mesh_instance:
    push_error("MeshInstance3D is not set")
    return

  var rotation_angle: float = PI / 2.0
  if ccw:
    rotation_angle = - rotation_angle

  mesh_instance.rotate_y(rotation_angle)

  update_ghost_area()
  update_placement_is_valid()

func build(root: Node3D) -> void:
  if not _ready:
    push_error("Ghost is not ready, cannot build")
    return

  if not buildable_resource:
    push_error("BuildableResource is not set")
    return

  if points.size() < 1:
    push_error("Cannot build without points")
    return

  if not root:
    push_error("Root node is null, cannot build")
    return

  var building: Node3D = buildable_resource.scene.instantiate()
  if not building:
    push_error("Failed to instantiate buildable resource")
    return

  root.add_child(building)

  building.name = buildable_resource.name
  building.global_transform.origin = points[0]
  building.global_transform.basis = mesh_instance.global_transform.basis
