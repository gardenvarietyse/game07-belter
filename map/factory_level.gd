class_name FactoryLevel
extends Node3D

@export var test_recipe: RecipeResource

func _ready() -> void:
  if not test_recipe:
    print("No test recipe set for FactoryLevel. Please set a valid RecipeResource in the inspector.")
    return

  print("= Factory recipe test =")
  var input: Array[ItemResource] = [test_recipe.produces[0].duplicate()]
  var output: Array[ItemResource] = []
  var output_success = Factory.perform_recipe(test_recipe, output, input)
  print("input after ", input)
  print("output after ", output)
  print('success? ', output_success)
  print("===")
