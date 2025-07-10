extends Interactable

@export var resource_name: String = "Pink Cubite"

func get_prompt() -> String:
  return resource_name

func can_interact() -> bool:
  return false
