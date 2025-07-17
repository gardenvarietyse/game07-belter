@tool

class_name BeltItemRenderer
extends Node3D

const BELT_HEIGHT: float = 0.7

var belt: Belt
var renderer_ready: bool = false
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
    push_error("BeltItemRenderer must be a child of a Belt node")
    return

  belt.points_updated.connect(create_belt_curve)

func _process(_delta: float) -> void:
  update_belt_items()

func create_belt_items() -> void:
  for item_data in belt.items:
    if not item_data or not item_data.item.representation:
      if not Engine.is_editor_hint():
        push_error("Item or its representation is null", item_data)

      continue

    var item_node: Node3D = item_data.item.representation.instantiate()
    add_child(item_node)

    var progress = item_data.age / belt.length
    if belt_curve:
      item_node.global_position = belt_curve.sample_baked(progress * belt_curve.get_baked_length(), true)
    item_node.add_to_group("belt_item")

func update_belt_items() -> void:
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

      if belt_curve:
        item_node.global_position = belt_curve.sample_baked(progress * belt_curve.get_baked_length(), true)

func create_belt_curve() -> void:
  belt_curve = Curve3D.new()

  # from parent for now
  var belt_pieces = NodeTools.find_all(get_parent(), func(child): return child.is_in_group("belt_piece"))

  var first_piece = belt_pieces[0].get_node("root") as Node3D
  var second_piece = belt_pieces[1].get_node("root") as Node3D
  var start_direction = (second_piece.global_position - first_piece.global_position).normalized() * 0.5
  start_direction.y -= BELT_HEIGHT

  belt_curve.add_point(first_piece.global_position - start_direction)

  for belt_piece in belt_pieces:
    var root = belt_piece.get_node("root") as Node3D
    belt_curve.add_point(root.global_position + Vector3(0.0, 0.7, 0.0))

  var second_to_last_piece = belt_pieces[belt_pieces.size() - 2].get_node("root") as Node3D
  var last_piece = belt_pieces[belt_pieces.size() - 1].get_node("root") as Node3D
  var end_direction = (last_piece.global_position - second_to_last_piece.global_position).normalized() * 0.5
  end_direction.y += BELT_HEIGHT

  belt_curve.add_point(last_piece.global_position + end_direction)
