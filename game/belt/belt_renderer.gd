@tool

class_name BeltRenderer
extends Node3D

# todo: belt tier resources
const BELT_TIER1: PackedScene = preload("res://game/belt/prefab/belt_straight_tier1.tscn")
const BELT_CORNER_TIER1: PackedScene = preload("res://game/belt/prefab/belt_corner_tier1.tscn")

@export var material_override: Material = null

var belt: Belt
var renderer_ready: bool = false
var first_belt_piece: Node3D
var belt_curve: Curve3D = null

static func is_left_turn(segment_direction: Vector3, last_segment_direction: Vector3) -> bool:
  if segment_direction == last_segment_direction:
    return false

  var a = Vector2(last_segment_direction.x, last_segment_direction.z)
  var b = Vector2(segment_direction.x, segment_direction.z)

  var cross = a.x * b.y - a.y * b.x

  return cross < 0

func _ready() -> void:
  belt = get_parent() as Belt
  if not belt:
    push_error("BeltRenderer must be a child of a Belt node")
    return

  belt.points_updated.connect(update_belt_pieces)

func _process(_delta: float) -> void:
  if not renderer_ready:
    return

  update_items()

func create_belt_items() -> void:
  for item_data in belt.items:
    if not item_data or not item_data.item.representation:
      if not Engine.is_editor_hint():
        push_error("Item or its representation is null", item_data)

      continue

    var item_node: Node3D = item_data.item.representation.instantiate()
    add_child(item_node)

    var progress = item_data.age / belt.length
    item_node.global_position = first_belt_piece.global_position + Vector3(0.5, 0.7, -progress * belt.length + 1.0)
    item_node.add_to_group("belt_item")


    # var label_instance: Label3D = Label3D.new()
    # label_instance.text = "%d" % item_data.index
    # label_instance.position = item_node.position
    # label_instance.position.y += 1.5
    # label_instance.add_to_group("belt_label")
    # add_child(label_instance)

func update_items() -> void:
  # naive shit for now
  var item_nodes = NodeTools.find_all(self, func(child): return child.is_in_group("belt_item"))
  if item_nodes.size() != belt.items.size():
    # clear all children
    for item_node in item_nodes:
      remove_child(item_node)
      item_node.queue_free()

    create_belt_items()
  else:
    for i in range(belt.items.size()):
      var item_data = belt.items[i]
      var progress = item_data.age / belt.length

      var item_node = item_nodes[i] as Node3D
      item_node.global_position = first_belt_piece.global_position + Vector3(0.5, 0.7, -progress * belt.length + 1.0)

      if belt_curve:
        item_node.global_position = belt_curve.sample_baked(progress * belt_curve.get_baked_length() + 1.0, true)

func create_belt_curve() -> void:
  belt_curve = Curve3D.new()

  var belt_pieces = NodeTools.find_all(self, func(child): return child.is_in_group("belt_piece"))

  for belt_piece in belt_pieces:
    belt_curve.add_point(belt_piece.global_position + Vector3(0.5, 0.7, 0.0))

func render_single_piece() -> void:
  if belt.points.size() == 0:
    return

  var start: Vector3 = belt.points[0]
  var piece: Node3D = BELT_TIER1.instantiate()

  piece.add_to_group("belt_piece")
  add_child(piece)

  if material_override:
    var piece_meshes: Array = NodeTools.find_all(piece, func(child): return child is MeshInstance3D)
    for mesh in piece_meshes:
      (mesh as MeshInstance3D).material_override = material_override

  piece.global_position = Vector3(start)

func update_belt_pieces() -> void:
  first_belt_piece = null

  var belt_pieces = NodeTools.find_all(self, func(child): return child.is_in_group("belt_piece"))
  for belt_piece in belt_pieces:
    remove_child(belt_piece)
    belt_piece.queue_free()

  if not belt.points:
    return

  var last_segment_direction: Vector3 = Vector3.ZERO

  for i in range(belt.points.size() - 1):
    var start: Vector3 = belt.points[i]
    var end: Vector3 = belt.points[i + 1]
    var segment_length: float = start.distance_to(end)

    if segment_length <= 0:
      render_single_piece()
      return
    
    var is_first_segment: bool = i == 0

    var x: float = start.x
    var y: float = start.y
    var z: float = start.z

    var segment_direction = (end - start).normalized()
    segment_direction.y = 0

    if segment_direction.x != 0 and segment_direction.x * last_segment_direction.x == -1:
      return
    if segment_direction.z != 0 and segment_direction.z * last_segment_direction.z == -1:
      return

    var same_direction: bool = segment_direction == last_segment_direction
    var starts_with_corner: bool = false
    if not is_first_segment and not same_direction:
      starts_with_corner = true

    for j in range(segment_length):
      var is_corner: bool = starts_with_corner and j == 0
      var piece: Node3D = (BELT_CORNER_TIER1 if is_corner else BELT_TIER1).instantiate()

      if not first_belt_piece:
        first_belt_piece = piece

      if material_override:
        var piece_meshes: Array = NodeTools.find_all(piece, func(child): return child is MeshInstance3D)
        for mesh in piece_meshes:
          (mesh as MeshInstance3D).material_override = material_override

      piece.add_to_group("belt_piece")
      add_child(piece)

      piece.global_position = Vector3(x, y, z) + segment_direction * j
      if is_corner:
        piece.global_position += Vector3(0, 0, 1)

      var piece_root: Node3D = piece.get_node("root")

      match segment_direction:
        Vector3.RIGHT:
          piece_root.rotation.y = 0
        Vector3.LEFT:
          piece_root.rotation.y = PI
        Vector3.FORWARD:
          piece_root.rotation.y = PI / 2
        Vector3.BACK:
          piece_root.rotation.y = - PI / 2
        _:
          push_error("Unknown segment direction: %s" % segment_direction)

      if is_corner and is_left_turn(segment_direction, last_segment_direction):
        piece_root.scale.z = -1

    last_segment_direction = segment_direction

  create_belt_curve()
  create_belt_items()
  renderer_ready = true
