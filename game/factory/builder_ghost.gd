class_name BuilderGhost
extends Node3D

enum GhostMode {
  MESH,
  BELT,
}

const BASIC_MESH_GHOST_SCENE: PackedScene = preload("res://game/factory/buildable/basic_mesh_ghost.tscn")
const BELT_GHOST_SCENE: PackedScene = preload("res://game/factory/buildable/belt_ghost.tscn")

signal placement_valid
signal placement_invalid

func on_placement_valid() -> void:
  placement_valid.emit()

func on_placement_invalid() -> void:
  placement_invalid.emit()

var _ghost_mode: GhostMode = GhostMode.MESH
var ghost_instance: Node3D = null
var ghost_mode: GhostMode:
  get:
    return _ghost_mode
  set(value):
    if _ghost_ready:
      push_error("Cannot change ghost mode after it has been initialized")
      return

    _ghost_mode = value

var _ghost_ready: bool = false

func _ready() -> void:
  set_process(false)

#
# ghost api
#

func show_ghost() -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot show")
    return

  if ghost_instance:
    ghost_instance.visible = true

func hide_ghost() -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot hide")
    return

  if ghost_instance:
    ghost_instance.visible = false

func create_ghost(buildable: BuildableResource) -> void:
  if _ghost_ready:
    push_error("Cannot create ghost after it has been initialized")
    return

  if not buildable:
    push_error("Cannot create ghost without buildable resource")
    return

  _ghost_mode = buildable.ghost_mode

  if _ghost_mode == GhostMode.MESH:
    ghost_instance = BASIC_MESH_GHOST_SCENE.instantiate() as BasicMeshGhost
    if not ghost_instance:
      push_error("Failed to instantiate BasicMeshGhost")
      return

    ghost_instance.buildable_resource = buildable
    ghost_instance.visible = false

    add_child(ghost_instance)
    
    ghost_instance.placement_valid.connect(on_placement_valid)
    ghost_instance.placement_invalid.connect(on_placement_invalid)

    ghost_instance.init()

  elif _ghost_mode == GhostMode.BELT:
    ghost_instance = BELT_GHOST_SCENE.instantiate() as BeltGhost
    if not ghost_instance:
      push_error("Failed to instantiate Belt ghost")
      return

    ghost_instance.buildable_resource = buildable
    ghost_instance.visible = false

    add_child(ghost_instance)

    ghost_instance.placement_valid.connect(on_placement_valid)
    ghost_instance.placement_invalid.connect(on_placement_invalid)

    ghost_instance.init()

  else:
    push_error("Unknown GhostMode: %s" % str(_ghost_mode))
    return

  _ghost_ready = true

func update_ghost(points: Array[Vector3]) -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot update points")
    return

  if not ghost_instance:
    push_error("Ghost instance is null, cannot update points")

  if points.size() < 1:
      push_error("points must contain at least one point")
      return

  if ghost_instance.points == points:
    return

  ghost_instance.points = points

func rotate_ghost(ccw: bool) -> void:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot rotate")
    return

  if ghost_mode == GhostMode.BELT:
    return

  if not ghost_instance:
    push_error("Ghost instance is null, cannot rotate mesh")
    return

  ghost_instance.rotate_ghost(ccw)

func build(root: Node3D) -> Node3D:
  if not _ghost_ready:
    push_error("Ghost is not ready, cannot build")

    return null

  if not ghost_instance:
    push_error("Ghost instance is null, cannot build")
    return null

  if not root:
    push_error("Root node is null, cannot build")
    return null

  if not "build" in ghost_instance:
    push_error("Ghost instance does not have a build method")
    return null

  return ghost_instance.build(root)
