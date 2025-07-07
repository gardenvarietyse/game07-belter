extends Node

func connect_signal(signal_name: String, callable: Callable, flags: int = 0) -> void:
  if not has_user_signal(signal_name):
    add_user_signal(signal_name)
    
  self.connect(signal_name, callable, flags)
  
func emit(signal_name: String, arg: Variant = null) -> void:
  if not has_user_signal(signal_name):
    add_user_signal(signal_name)

  emit_signal(signal_name, arg)
