class_name MachineResource
extends Resource

@export var name: String = "Base MachineResource"
@export var description: String = "Base description"

# todo: replace this with RecipeResource
@export var inputs: int = 0
@export var outputs: int = 0

# how frequently the machine turns inputs into outputs
@export var tick_time: float = 1.0
