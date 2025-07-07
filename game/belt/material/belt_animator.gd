class_name BeltAnimator
extends Node

# todo: belt tiers
@export var meters_per_second: float = 1.0
@export var belt_material: BaseMaterial3D

func _process(delta: float) -> void:
  if not belt_material:
    return

  var offset: float = meters_per_second * delta
  offset = fmod(belt_material.uv1_offset.y + offset, 1.0)

  belt_material.uv1_offset.y = offset
