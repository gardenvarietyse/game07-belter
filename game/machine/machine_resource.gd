class_name MachineResource
extends Resource

@export var name: String = "Base MachineResource"
@export var description: String = "Base description"
@export var recipe: RecipeResource

# how frequently the machine turns inputs into outputs
@export var output_per_second: float = 2.0
