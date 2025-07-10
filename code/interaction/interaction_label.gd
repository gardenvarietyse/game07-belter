extends Label

func _ready() -> void:
  SignalBus.connect_signal(Interactable.SET_MESSAGE, set_text)
