class_name Factory
extends Object

static func perform_recipe(recipe: RecipeResource, output: Array[ItemResource], input: Array[ItemResource] = []) -> bool:
  if not recipe:
    push_error("recipe is null")
    return false

  var required_items := recipe.consumption_requirement()

  var available_items := {}
  for item in input:
    if not available_items.has(item.id):
      available_items[item.id] = 0

    available_items[item.id] += 1

  for item_id in required_items.keys():
    if not available_items.has(item_id):
      print("Missing required item: %s" % item_id)
      return false
    
    if available_items[item_id] < required_items[item_id]:
      var need: int = required_items[item_id]
      var have: int = available_items[item_id] if available_items.has(item_id) else 0
      print("Not enough of item %s: required %d, available %d" % [item_id, need, have])
      return false

  for item_id in required_items.keys():
    while required_items[item_id] > 0:
      for i in range(input.size()):
        if input[i].id == item_id:
          input.remove_at(i)
          required_items[item_id] -= 1
          break

  # todo: implement output stack limits
  var produced := recipe.produces.duplicate()
  for item in produced:
    if not item:
      push_error("Produced item is null; partial production applied")
      continue

    output.append(item)

  return true
