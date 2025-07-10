class_name Machine
extends Node3D

enum MachineState {
  INIT,
  IDLE,
  STARTUP,
  WORKING,
  STALLED,
}

# todo: find optimal value
const TRANSFER_RATE: float = 8

@export var machine: MachineResource
@export var state: MachineState = MachineState.INIT

# todo: input_buffer/output_buffer limits
@export var input_buffer: Array[ItemResource] = []
@export var output_buffer: Array[ItemResource] = []

@export var target: Node3D

var think: float = 0.0

func set_recipe(recipe: RecipeResource) -> void:
  if not recipe:
    state = MachineState.IDLE
    return
  
  machine.recipe = recipe
  # todo: startup time
  state = MachineState.WORKING

#
# item transfer
#

var next_transfer: float = 0.0

func can_push_item() -> bool:
  # todo: input limits
  if not machine or not machine.recipe:
    return false

  return true
  
func push_item(item: ItemResource) -> bool:
  if not item:
    push_error("Cannot push null item to machine")
    return false
  
  input_buffer.append(item)
  return true

func can_take_item() -> bool:
  return output_buffer.size() > 0

func take_item() -> ItemResource:
  if not can_take_item():
    return null

  var item: ItemResource = output_buffer.pop_back()
  if not item:
    push_error("Item is null, cannot take from machine")
    return null
  
  return item

#
# logic
#

func _ready() -> void:
  if not machine:
    push_error("MachineResource is not set")
  
  set_recipe(machine.recipe)
  think = machine.production_time

func _process(delta: float) -> void:
  if not machine.recipe:
    return

  if target:
    next_transfer -= delta
    if next_transfer <= 0.0:
      Factory.transfer_item(self, target)
      next_transfer += TRANSFER_RATE

  think -= delta
  if think <= 0.0:
    think = machine.production_time + think
    if Factory.perform_recipe(machine.recipe, output_buffer, input_buffer):
      state = MachineState.WORKING
    else:
      state = MachineState.STALLED
