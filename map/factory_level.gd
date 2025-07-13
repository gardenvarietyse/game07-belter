class_name FactoryLevel
extends Node3D

@export var test_recipe: RecipeResource

var elapsed_time: float = 0.0

var belt: Node3D

func _ready() -> void:
  belt = Belt.make_belt([
    Vector3(0, 0, 0),
    Vector3(5, 0, 0),
    Vector3(5, 0, 5),
    Vector3(10, 0, 5),
    Vector3(10, 0, 0),
    Vector3(7, 0, 0),
  ])

  if not belt:
    push_error("Failed to create belt")
    return

  var renderer: BeltRenderer = BeltRenderer.new()
  belt.add_child(renderer)

  add_child(belt)
