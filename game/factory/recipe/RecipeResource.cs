using System.Collections.Generic;
using Godot;

public partial class RecipeResource : Resource
{
  public string Name = "Unnamed recipe";

  public List<ItemResource> Consumes = [];
  public List<ItemResource> Produces = [];

  public Dictionary<string, int> CalculateConsumptionRequirement()
  {
    Dictionary<string, int> result = [];

    foreach (var item in Consumes)
    {
      if (!result.ContainsKey(item.Id))
      {
        result[item.Id] = 0;
      }

      result[item.Id] += 1;
    }

    return result;
  }

}
