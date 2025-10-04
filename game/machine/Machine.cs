using System.Collections.Generic;
using Godot;

public enum MachineState
{
  Init,
  Idle,
  Startup,
  Working,
  Stalled,
}

public partial class Machine : Node3D, IMachine, IItemTransfer
{
  Queue<ItemResource> inputBuffer = [];
  Queue<ItemResource> outputBuffer = [];

  private IMachine _target;
  private MachineState state = MachineState.Init;
  private RecipeResource recipe;

  public MachineResource machineResource;


  public IMachine Target
  {
    // todo: handle attachment point api
    get => _target;
    set => _target = value;
  }

  public bool SetRecipe(RecipeResource recipe)
  {
    if (recipe == null)
    {
      state = MachineState.Idle;
      return false;
    }

    this.recipe = recipe;
    // todo: startup time
    state = MachineState.Working;

    return true;
  }

  /*
    item transfer
  */

  const float TRANSFER_RATE = 8.0f;
  double nextTransfer = TRANSFER_RATE;

  public bool CanPushItem()
  {
    if (machineResource == null || recipe == null)
    {
      return false;
    }

    return true;
  }

  public void PushItem(ItemResource item)
  {
    if (item == null)
    {
      GD.PrintErr("Cannot push null item to machine.");
      return;
    }

    if (!CanPushItem())
    {
      GD.PrintErr("Cannot push item to machine");
      return;
    }

    inputBuffer.Enqueue(item);
  }

  public bool CanTakeItem()
  {
    return outputBuffer.Count > 0;
  }

  public ItemResource TakeItem()
  {
    if (!CanTakeItem())
    {
      return null;
    }

    ItemResource item = outputBuffer.Dequeue();
    if (item == null)
    {
      GD.PrintErr("Took a null item from machine");

      return null;
    }

    return item;
  }

  /*
    logic
  */

  double nextProduction = 0.0f;

  public override void _Ready()
  {
    base._Ready();

    if (machineResource == null)
    {
      GD.PrintErr("MachineResource is not set for " + Name);
      return;
    }

    if (!SetRecipe(recipe))
    {
      GD.PrintErr("Failed to set recipe for " + Name);
      return;
    }

    nextProduction = 1.0f / machineResource.OutputPerSecond;
  }

  public override void _Process(double delta)
  {
    base._Process(delta);

    /*
      if not machine.recipe:
    return

  if target:
    next_transfer -= delta
    if next_transfer <= 0.0:
      Factory.transfer_item(self, target)
      next_transfer = 1 / TRANSFER_RATE + next_transfer

  next_production -= delta
  if next_production <= 0.0:
    next_production = machine.output_per_second + next_production
    if Factory.perform_recipe(machine.recipe, output_buffer, input_buffer):
      state = MachineState.WORKING
    else:
      state = MachineState.STALLED

    */

    if (recipe == null)
    {
      return;
    }

    if (Target != null)
    {
      nextTransfer -= delta;

      if (nextTransfer <= 0.0)
      {
        nextTransfer = 1.0f / TRANSFER_RATE + nextTransfer;
      }
    }

    nextProduction -= delta;

  }



}
