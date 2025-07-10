class_name RayInteractor
extends RayCast3D

var interactable: Interactable = null

# func _ready() -> void:
  # InputManager.connect(InputManager.PLAYER_INTERACTION_ENABLED, enable)
  # InputManager.connect(InputManager.PLAYER_INTERACTION_DISABLED, disable)

func enable() -> void:
  self.set_physics_process(true)

func disable() -> void:
  self.set_physics_process(false)

func _physics_process(_delta: float) -> void:
  if is_colliding():
    var body: Node3D = get_collider()

    if body is Interactable:
      set_interactable(body)
    elif body.get_parent_node_3d() is Interactable:
      set_interactable(body.get_parent_node_3d())
    else:
      set_interactable(null)
  else:
    set_interactable(null)

  if Input.is_action_just_pressed("player_interact") and interactable:
    interactable.interact()

func set_interactable(new_interactable: Interactable) -> void:
  if interactable and not new_interactable:
    Interactable.clear_prompt()
  elif not interactable and new_interactable:
    new_interactable.show_prompt()

  if new_interactable != interactable:
    interactable = new_interactable
