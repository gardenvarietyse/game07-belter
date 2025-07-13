class_name BeltRenderer
extends Node3D

# todo: belt tier resources
const BELT_TIER1: PackedScene = preload("res://game/belt/prefab/belt_straight_tier1.tscn")
const BELT_CORNER_TIER1: PackedScene = preload("res://game/belt/prefab/belt_corner_tier1.tscn")

var belt: Belt
var renderer_ready: bool = false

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

  belt.ready.connect(init)

func _process(_delta: float) -> void:
  if not renderer_ready:
    return

  update_items()

func create_belt_items() -> void:
  for item_data in belt.items:
    if not item_data or not item_data.item.representation:
      push_error("Item or its representation is null", item_data)
      continue

    var item_instance: Node3D = item_data.item.representation.instantiate()
    item_instance.position.x = 0.5
    item_instance.position.y = 0.7
    item_instance.position.z = - item_data.age
    item_instance.add_to_group("belt_item")
    add_child(item_instance)

    # var label_instance: Label3D = Label3D.new()
    # label_instance.text = "%d" % item_data.index
    # label_instance.position = item_instance.position
    # label_instance.position.y += 1.5
    # label_instance.add_to_group("belt_label")
    # add_child(label_instance)

func update_items() -> void:
  # naive shit for now
  # var label_nodes = NodeTools.find_all(self, func(child): return child.is_in_group("belt_label"))
  # if label_nodes.size() != belt.items.size():
  #   for label_node in label_nodes:
  #     remove_child(label_node)
  #     label_node.queue_free()
  var item_nodes = NodeTools.find_all(self, func(child): return child.is_in_group("belt_item"))
  if item_nodes.size() != belt.items.size():
    # clear all children
    for item_node in item_nodes:
      remove_child(item_node)
      item_node.queue_free()

    create_belt_items()
  else:
    for i in range(belt.items.size()):
      var item = belt.items[i]
      var progress = item.age / belt.belt_length

      var piece = item_nodes[i] as Node3D
      piece.global_position.z = - progress * belt.belt_length

      # var label = label_nodes[i] as Label3D
      # label.position.z = - progress * belt.belt_length
  
func init() -> void:
  if not belt.points or belt.points.size() < 2:
    push_error("Belt must have at least two points")
    return

  var last_segment_direction: Vector3 = Vector3.ZERO

  for i in range(belt.points.size() - 1):
    var start: Vector3 = belt.points[i]
    var end: Vector3 = belt.points[i + 1]
    var segment_length: float = start.distance_to(end)

    if segment_length <= 0:
      push_error("Segment length must be greater than zero")
      return
    
    var is_first_segment: bool = i == 0

    var x: float = start.x
    var y: float = start.y
    var z: float = start.z

    var segment_direction = (end - start).normalized()

    if segment_direction.x != 0 and segment_direction.x * last_segment_direction.x == -1:
      push_error("Belt segments cannot connect in opposing directions")
      return
    if segment_direction.z != 0 and segment_direction.z * last_segment_direction.z == -1:
      push_error("Belt segments cannot connect in opposing directions")
      return

    var same_direction: bool = segment_direction == last_segment_direction
    var starts_with_corner: bool = false
    if not is_first_segment and not same_direction:
      starts_with_corner = true

    for j in range(segment_length):
      var is_corner: bool = starts_with_corner and j == 0
      var piece: Node3D = (BELT_CORNER_TIER1 if is_corner else BELT_TIER1).instantiate()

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
        print("   left turn (%d, %d)" % [i, j])
        piece_root.scale.z = -1

      # add_label(piece, i, "%d|%d" % [i, j])

    last_segment_direction = segment_direction

  create_belt_items()
  renderer_ready = true

func add_label(piece: Node3D, y_offset: float, text: String) -> void:
  var label: Label3D = Label3D.new()

  label.text = text
  label.position = piece.global_position
  label.position.y += 1 + 0.2 * y_offset

  label.add_to_group("belt_label")
  add_child(label)
