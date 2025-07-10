class_name Belt
extends Node3D

# todo: belt tiers
const ITEMS_PER_SECOND: float = 0.5
const MIN_ITEM_SPACE: float = 0.5

@export var target: Node3D

@export var initial_item: ItemResource
@export var belt_length: float = 1.0
var points: Array[Vector3i] = []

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
  if items.size() > 0 and items[items.size() - 1].age - MIN_ITEM_SPACE < MIN_ITEM_SPACE:
    # no space at start of belt
    return false

  if items.size() == belt_length / MIN_ITEM_SPACE + 1:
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

  items.append({
    "item": new_item,
    "age": 0.0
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
  if target:
    Factory.transfer_item(self, target)

  var age_delta: float = delta * ITEMS_PER_SECOND
  var previous_item: Variant = null
  var max_age: float = belt_length

  for i in range(items.size(), 0, -1):
    if previous_item != null:
      max_age = previous_item.age - MIN_ITEM_SPACE
    else:
      max_age = belt_length

    var item: Dictionary = items[i - 1]
    item.age = min(item.age + age_delta, max_age)

    if item.age < 0:
      print("Item age is negative")
      print(item.age)
      print("vs previous")
      print(previous_item.age)
      print("")

    previous_item = item
