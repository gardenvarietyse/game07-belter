extends Label

var last_prio: int = 0

func _ready() -> void:
  SignalBus.connect_signal(Interactable.SET_MESSAGE, set_message)

func set_message(data: Dictionary) -> void:
  print("set_message: %s" % str(data))
  var message: String = data.get("message", "")
  var prio: int = data.get("prio", 0)

  if prio < last_prio:
    return

  if message == "":
    self.visible = false
    last_prio = 0
    return

  self.text = message
  self.visible = true
  last_prio = prio