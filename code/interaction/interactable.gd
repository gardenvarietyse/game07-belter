class_name Interactable
extends Node3D

const SET_MESSAGE: String = "set_interactable_message"

func can_interact() -> bool:
  return true

func get_prompt() -> String:
  return "Unset interactable prompt"

func show_prompt() -> void:
  if can_interact():
    SignalBus.emit(SET_MESSAGE, "[E] %s" % self.get_prompt())
  else:
    SignalBus.emit(SET_MESSAGE, self.get_prompt())

static func clear_prompt() -> void:
  SignalBus.emit(SET_MESSAGE, "")

func interact() -> void:
  pass
