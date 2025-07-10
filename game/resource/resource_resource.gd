class_name ResourceResource
extends Resource

@export var resource_recipe: RecipeResource

func name() -> String:
  if resource_recipe:
    return "%s patch" % resource_recipe.name
  return "Unassigned resource patch"
