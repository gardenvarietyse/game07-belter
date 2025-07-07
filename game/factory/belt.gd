class_name Belt
extends Node3D

# todo: belt tiers
const ITEMS_PER_SECOND: float = 1.0

@export var length: float = 1.0

# format: { item: ItemResource, age: float }
var items: Array[Dictionary] = []

static func make_belt(points: Array[Vector3i]) -> Belt:
  if points.size() < 2:
    push_error("Belt must have at least two points")
    return null

  var belt: Belt = Belt.new()

  var belt_length: float = 0.0
  for i in range(points.size() - 1):
    var start: Vector3i = points[i]
    var end: Vector3i = points[i + 1]
    belt_length += start.distance_to(end)

  belt.length = belt_length

  return belt

func push_item(new_item: ItemResource) -> bool:
  if not new_item:
    push_error("Cannot push null new_item to belt")
    return false

  if items.size() > 0 and items[items.size() - 1].age < 1.0:
    # no space for new item
    return false

  if items.size() == length + 1:
    # belt is full, cannot push new item
    return false

  items.insert(0, {
    "item": new_item,
    "age": 0.0
  })

  return true

func _ready() -> void:
  items.append({
    "item": ItemResource.new(),
    "age": 0.0
  })

  items.append({
    "item": ItemResource.new(),
    "age": 1.0
  })

  items.append({
    "item": ItemResource.new(),
    "age": 2.0
  })

func _process(delta: float) -> void:
  # todo: transfer item from belt to target
  var age_delta: float = delta * ITEMS_PER_SECOND
  var previous_item: Variant = null
  var max_age: float = length

  for i in range(items.size(), 0, -1):
    if previous_item != null:
      max_age = previous_item.age - 1
    else:
      max_age = length

    var item: Dictionary = items[i - 1]
    item.age = min(item.age + age_delta, max_age)

    previous_item = item
