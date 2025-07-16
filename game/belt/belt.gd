@tool
class_name Belt
extends Node3D

# todo: belt tiers
const ITEMS_PER_MINUTE: float = 30
const ITEM_SIZE: float = 0.5

signal points_updated

@export var target: Node3D
@export var points: Array[Vector3]:
  get:
    return _points
  set(value):
    if value.size() < 2:
      push_error("Belt must have at least two points")
      return
    _points = value.duplicate(true)

    update_belt_length()

    points_updated.emit()

var _points: Array[Vector3] = []

var length: float:
  get:
    return _length

var _length: float = -1.0

var items_per_second: float = ITEMS_PER_MINUTE / 60.0
# format: { item: ItemResource, age: float }
@export var items: Array[Dictionary] = []

static func make_belt(belt_points: Array[Vector3]) -> Belt:
  if belt_points.size() < 2:
    push_error("Belt must have at least two belt_points")
    return null

  var belt: Belt = Belt.new()


  belt.points = belt_points.duplicate(true)
  belt.update_belt_length()

  return belt

#
# item transfer
#

func can_push_item() -> bool:
  if items.size() > 0 and items[items.size() - 1].age - ITEM_SIZE < ITEM_SIZE:
    # no space at start of belt
    return false

  if items.size() == length / ITEM_SIZE + 1:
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

  return items[items.size() - 1].age >= length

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

func update_belt_length() -> void:
  if not _points or _points.size() < 2:
    _length = _points.size()
    return

  var new_belt_length: float = 0.0
  for i in range(_points.size() - 1):
    var start: Vector3 = _points[i]
    var end: Vector3 = _points[i + 1]
    new_belt_length += start.distance_to(end)

  _length = new_belt_length

func _ready() -> void:
  update_belt_length()
  points_updated.emit()

func _process(delta: float) -> void:
  if Engine.is_editor_hint():
    return

  if target and items.size() > 0 and items[items.size() - 1].age >= length:
    Factory.transfer_item(self, target)

  var age_delta: float = delta * items_per_second
  var previous_item_data: Variant = null

  for i in range(items.size()):
    var item_data: Dictionary = items[i]

    item_data.age = min(length, item_data.age + age_delta)
    if previous_item_data:
      item_data.age = min(previous_item_data.age - ITEM_SIZE, item_data.age)

    previous_item_data = item_data
