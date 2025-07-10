class_name MachineResource
extends Resource

@export var name: String = "Base MachineResource"
@export var description: String = "Base description"

@export var recipe: RecipeResource

# how frequently the machine turns inputs into outputs
@export var production_time: float = 2.0
