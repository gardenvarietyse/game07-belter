class_name Belt
extends Node3D

# todo: belt tiers
const ITEMS_PER_MINUTE: float = 30
const ITEM_SIZE: float = 0.5

@export var target: Node3D

@export var initial_item: ItemResource
@export var belt_length: float = 1.0
@export var points: Array[Vector3i] = []

var items_per_second: float = ITEMS_PER_MINUTE / 60.0
# format: { item: ItemResource, age: float }
var items: Array[Dictionary] = []

static func make_belt(_points: Array[Vector3i]) -> Belt:
  if _points.size() < 2:
    push_error("Belt must have at least two _points")
    return null

  var belt: Belt = Belt.new()

  var new_belt_length: float = 0.0
  for i in range(_points.size() - 1):
    var start: Vector3i = _points[i]
    var end: Vector3i = _points[i + 1]
    new_belt_length += start.distance_to(end)

  belt.points = _points.duplicate()
  belt.belt_length = new_belt_length

  return belt

#
# item transfer
#

func can_push_item() -> bool:
  if items.size() > 0 and items[items.size() - 1].age - ITEM_SIZE < ITEM_SIZE:
    # no space at start of belt
    return false

  if items.size() == belt_length / ITEM_SIZE + 1:
    # belt is full, cannot push new item
    # todo: probably not needed, condition above covers it
    return false

  return true

func push_item(new_item: ItemResource) -> bool:
  if not new_item:
    push_error("Cannot push null new_item to belt")
    return false

  if not can_push_item():
    return false

  items.insert(items.size(), {
    "item": new_item,
    "age": 0.0,
    "index": items.size(),
  })

  return true

func can_take_item() -> bool:
  if not target:
    return false

  if items.size() == 0:
    return false

  return items[items.size() - 1].age >= belt_length

func take_item() -> ItemResource:
  if not can_take_item():
    return null

  var item: Dictionary = items.pop_back()
  if not item or not item.item:
    push_error("Item is null, cannot take from belt")
    return null

  return item.item

#
# logic
#

func _ready() -> void:
  points = [
    Vector3i(
      int(transform.origin.x),
      int(transform.origin.y),
      int(transform.origin.z)
    ),
    Vector3i(
      int(transform.origin.x) + int(belt_length),
      int(transform.origin.y),
      int(transform.origin.z)
    ),
  ]

  if initial_item:
    push_item(initial_item)

func _process(delta: float) -> void:
  if target and items.size() > 0 and items[items.size() - 1].age >= belt_length:
    Factory.transfer_item(self, target)

  var age_delta: float = delta * items_per_second
  var previous_item_data: Variant = null

  for i in range(items.size()):
    var item_data: Dictionary = items[i]

    item_data.age = min(belt_length, item_data.age + age_delta)
    if previous_item_data:
      item_data.age = min(previous_item_data.age - ITEM_SIZE, item_data.age)

    previous_item_data = item_data
