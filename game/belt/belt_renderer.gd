class_name BeltRenderer
extends Node3D

const BELT_TIER1: PackedScene = preload("res://game/belt/prefab/belt_straight_tier1.tscn")

var belt: Belt
var belt_ready: bool = false

func _ready() -> void:
  belt = get_parent() as Belt
  if not belt:
    push_error("BeltRenderer must be a child of a Belt node")
    return

  belt.ready.connect(init)

func _process(_delta: float) -> void:
  if not belt_ready:
    return

  update_items()

func create_belt_pieces() -> void:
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

    create_belt_pieces()
  else:
    for i in range(belt.items.size()):
      var item = belt.items[i]
      var progress = item.age / belt.belt_length

      var piece = item_nodes[i] as Node3D
      piece.position.z = - progress * belt.belt_length

      # var label = label_nodes[i] as Label3D
      # label.position.z = - progress * belt.belt_length
  
func init() -> void:
  if not belt.points or belt.points.size() < 2:
    push_error("Belt must have at least two points")
    return

  for i in range(belt.points.size() - 1):
    var start: Vector3i = belt.points[i]
    var end: Vector3i = belt.points[i + 1]
    var segment_length: float = start.distance_to(end)

    if segment_length <= 0:
      push_error("Segment length must be greater than zero")
      continue

    var x: float = start.x
    var y: float = start.y
    var z: float = start.z

    for j in range(segment_length):
      var piece: Node3D = BELT_TIER1.instantiate()
      piece.transform.origin = Vector3(x, y, z - j)
      add_child(piece)

  create_belt_pieces()
  belt_ready = true
