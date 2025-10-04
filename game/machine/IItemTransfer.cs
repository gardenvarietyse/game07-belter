public interface IItemTransfer
{
  bool CanPushItem();
  void PushItem(ItemResource item);

  bool CanTakeItem();
  ItemResource TakeItem();
}