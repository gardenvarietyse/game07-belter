class_name BuildableResource
extends Resource

@export var name: String = "Base BuildableResource"
@export var description: String = "Base description"
@export var placement: Builder.BuildablePlacement

@export var ghost_mode: BuilderGhost.GhostMode

@export var mesh: Mesh
@export var scene: PackedScene
@export var scene_offset: Vector3 = Vector3.ZERO
