class_name RecipeResource
extends Resource

@export var name: String = "Unnamed recipe"

@export var consumes: Array[ItemResource]
@export var produces: Array[ItemResource]

func consumption_requirement() -> Dictionary:
  var result: Dictionary = {}

  for item in consumes:
    if not result.has(item.id):
      result[item.id] = 0

    result[item.id] += 1

  return result
