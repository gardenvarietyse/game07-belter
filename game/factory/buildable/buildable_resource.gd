class_name BuildableResource
extends Resource

enum BuildablePlacement {
  SINGLE,
  START_END,
}


@export var name: String = "Base BuildableResource"
@export var description: String = "Base description"
@export var placement: BuildablePlacement = BuildablePlacement.SINGLE
@export var mesh: Mesh
@export var scene: PackedScene
@export var scene_offset: Vector3i = Vector3i.ZERO
