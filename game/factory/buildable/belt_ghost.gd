class_name BeltGhost
extends Node3D

#
# internal
#

const GHOST_COLOR_VALID: Color = Color("#156ed49f")
const GHOST_COLOR_INVALID: Color = Color("#d4156e9f")

var _ready: bool = false

@onready var belt: Belt = $"Belt"
@onready var belt_renderer: BeltRenderer = $"Belt/BeltRenderer"

func on_belt_body_entered() -> void:
  placement_valid.emit()

func on_belt_body_exited() -> void:
  placement_invalid.emit()

func init() -> void:
  if not buildable_resource:
    push_error("BuildableResource is not set")
    return


  if not belt or not belt_renderer:
    push_error("Belt or BeltRenderer not found in BeltGhost")
    return

  _ready = true

#
# api
# 

signal placement_valid
signal placement_invalid

@export var points: Array[Vector3]:
  get:
    return belt.points
  set(value):
    belt.points = value

@export var buildable_resource: BuildableResource
@export var material: Material

func rotate_ghost(_ccw: bool) -> void:
  # noop
  pass

func build(root: Node3D) -> Node3D:
  if not _ready:
    push_error("Ghost is not ready, cannot build")
    return

  if not buildable_resource:
    push_error("BuildableResource is not set")
    return

  if points.size() < 1:
    push_error("Cannot build without >= 2 points")
    return

  if not root:
    push_error("Root node is null, cannot build")
    return

  var belt_buildable: Belt = buildable_resource.scene.instantiate() as Belt
  if not belt_buildable:
    push_error("Failed to instantiate buildable resource")
    return

  belt_buildable.points = points
  root.add_child(belt_buildable)

  belt_buildable.name = buildable_resource.name

  return belt_buildable
