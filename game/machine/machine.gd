class_name Machine
extends Node3D

enum MachineState {
  INIT,
  IDLE,
  STARTUP,
  WORKING,
  STALLED,
}

@export var machine: MachineResource
@export var state: MachineState = MachineState.INIT

# todo: input/output limits
@export var input: Array[ItemResource] = []
@export var output: Array[ItemResource] = []

var think: float = 0.0

func set_recipe(recipe: RecipeResource) -> void:
  if not recipe:
    state = MachineState.IDLE
    return
  
  machine.recipe = recipe
  # todo: startup time
  state = MachineState.WORKING

func _ready() -> void:
  if not machine:
    push_error("MachineResource is not set")
  
  set_recipe(machine.recipe)
  think = machine.production_time

func _process(delta: float) -> void:
  if not machine.recipe:
    return

  think -= delta
  if think <= 0.0:
    think = machine.production_time + think
    if Factory.perform_recipe(machine.recipe, output, input):
      print("Machine produced: ", output)
      state = MachineState.WORKING
    else:
      print("Machine failed to produce output")
      state = MachineState.STALLED
