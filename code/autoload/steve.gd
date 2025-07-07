extends Node

var previous_mouse_mode: int = 0
var can_switch_mouse_mode: bool = true

func debug_stuff() -> void:
  if Input.is_key_pressed(KEY_ESCAPE):
    get_tree().quit()

  if can_switch_mouse_mode and Input.is_key_pressed(KEY_M):
    can_switch_mouse_mode = false
    
    if previous_mouse_mode == 0:
      previous_mouse_mode = Input.get_mouse_mode()
      Input.set_mouse_mode(Input.MouseMode.MOUSE_MODE_VISIBLE)
    else:
      Input.set_mouse_mode(previous_mouse_mode)
      previous_mouse_mode = 0
  elif !can_switch_mouse_mode and !Input.is_key_pressed(KEY_M):
    can_switch_mouse_mode = true

func production_stuff() -> void:
  if Input.is_key_pressed(KEY_F11):
    var window: Window = get_window()

    if Engine.is_embedded_in_editor():
      return

    if window.get_mode() == Window.Mode.MODE_WINDOWED:
      window.set_mode(Window.Mode.MODE_FULLSCREEN)
    else:
      window.set_mode(Window.Mode.MODE_WINDOWED)

func _process(_delta: float) -> void:
  if OS.is_debug_build():
    debug_stuff()

  production_stuff()