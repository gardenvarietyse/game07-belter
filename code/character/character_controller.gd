class_name CharacterController
extends CharacterBody3D

@export var settings: CharacterControllerSettings

signal moved(velocity: Vector3)
signal jumped()
signal landed()

enum ControllerState {
  Grounded,
  InAir,
  Flying
}

const GRAVITY: float = -9.8
const DOUBLETAP_TIME: float = 0.2
const CROUCH_TIME: float = 0.1

# todo: make configurable after moving push_pushables() out of CC
const PUSHABLE_MASS_LIMIT: float = 1.0
const PUSHABLE_FORCE: float = 0.1

var state: ControllerState
var collision_shape: CollisionShape3D

var height: float
var is_crouching: bool = false
var crouch_tween: Tween

var is_running: bool = false

var forward_velocity: float = 0.0
var right_velocity: float = 0.0
var up_velocity: float = 0.0
var handle_input: bool = true

var doubletap_timer: float = 0.0
var doubletap_action: String = ""

func _ready() -> void:
  if settings:
    state = settings.initial_state
  else:
    push_error("CharacterControllerSettings not set")
    return

  height = settings.height
  collision_shape = NodeTools.get_collision_shape(self)

  if not collision_shape:
    collision_shape = CollisionShape3D.new()
    add_child(collision_shape)
    
  setup_collision_shape()

func setup_collision_shape() -> void:
  if not collision_shape.shape:
    collision_shape.shape = CapsuleShape3D.new()

  if collision_shape.shape is CapsuleShape3D:
    var capsule_shape: CapsuleShape3D = collision_shape.shape as CapsuleShape3D
    capsule_shape.radius = settings.width / 2
    capsule_shape.height = height
    collision_shape.position.y = height / 2
  else:
    push_error("unsupported collision shape")

  # fine for now
  var mouselook_node: Node3D = $MouseLook

  if mouselook_node:
    mouselook_node.position.y = height * settings.eye_height
  else:
    push_error("MouseLook node not found")
  
func enable_input() -> void:
  handle_input = true

func disable_input() -> void:
  handle_input = false

func apply_move_input(delta: float, acceleration_factor: float = 1.0) -> void:
  var aim: Basis = get_global_transform().basis

  var forward_vector: Vector3 = aim.z
  var right_vector: Vector3 = aim.x
  up_velocity = velocity.y

  var move_input: float = Input.get_axis("player_move_forward", "player_move_backward") if handle_input else 0.0

  var move_speed: float = settings.crouch_speed if is_crouching else settings.walk_speed
  if is_running:
    move_speed = settings.run_speed

  if (move_input > 0.0):
    forward_velocity = min(move_speed * move_input, forward_velocity + move_speed * settings.acceleration * acceleration_factor * delta)
  elif (move_input < 0.0):
    forward_velocity = max(move_speed * move_input, forward_velocity - move_speed * settings.acceleration * acceleration_factor * delta)
  else:
    forward_velocity = lerp(forward_velocity, 0.0, move_speed * settings.acceleration * acceleration_factor * delta / 2.0)

    if abs(forward_velocity) < 0.1:
      forward_velocity = 0.0

  var strafe_input: float = Input.get_axis("player_move_left", "player_move_right") if handle_input else 0.0

  if (strafe_input > 0.0):
    right_velocity = min(move_speed * strafe_input, right_velocity + move_speed * settings.acceleration * acceleration_factor * delta)
  elif (strafe_input < 0.0):
    right_velocity = max(move_speed * strafe_input, right_velocity - move_speed * settings.acceleration * acceleration_factor * delta)
  else:
    right_velocity = lerp(right_velocity, 0.0, move_speed * settings.acceleration * acceleration_factor * delta / 2.0)

    if abs(right_velocity) < 0.1:
      right_velocity = 0.0

  if move_input == 0.0:
    is_running = false

  if state == ControllerState.Flying:
    var fly_input: float = Input.get_axis("player_crouch", "player_jump") if handle_input else 0.0

    if (fly_input > 0.0):
      up_velocity = min(settings.fly_speed * fly_input, up_velocity + settings.fly_speed * settings.acceleration * acceleration_factor * delta)
    elif (fly_input < 0.0):
      up_velocity = max(settings.fly_speed * fly_input, up_velocity - settings.fly_speed * settings.acceleration * acceleration_factor * delta)
    else:
      up_velocity = lerp(up_velocity, 0.0, settings.fly_speed * settings.acceleration * acceleration_factor * delta / 2.0)

      if abs(up_velocity) < 0.1:
        up_velocity = 0.0

  velocity = forward_vector * forward_velocity + right_vector * right_velocity
  velocity.y = up_velocity

func process_physics(delta: float) -> void:
  match state:
    ControllerState.Grounded:
      apply_move_input(delta)
      velocity.y = 0
    ControllerState.InAir:
      apply_move_input(delta, settings.air_control)
      velocity.y = max(GRAVITY * settings.gravity_factor, velocity.y + GRAVITY * settings.gravity_factor * delta)
    ControllerState.Flying:
      apply_move_input(delta)

  move_and_slide()
  push_pushables(delta)

func process_state() -> void:
  match state:
    ControllerState.Grounded:
      if handle_input and Input.is_action_just_pressed("player_jump"):
        jump()

      if not is_on_floor():
        state = ControllerState.InAir

    ControllerState.InAir:
      if handle_input and Input.is_action_just_released("player_jump") and velocity.y > 0:
        velocity.y /= settings.variable_jump_cut

      if is_on_floor():
        state = ControllerState.Grounded
        velocity.y = 0
        landed.emit()

  handle_flying()
  handle_crouching()
  handle_running()

# todo: move out of CharacterController
func push_pushables(delta: float) -> void:
  var col: KinematicCollision3D = get_last_slide_collision()

  if col:
    var pushable: Object = col.get_collider()

    if not pushable is RigidBody3D:
      return

    var pushable_body: RigidBody3D = pushable as RigidBody3D
    
    if pushable_body.mass > PUSHABLE_MASS_LIMIT:
      return

    var push_position: Vector3 = col.get_position() - pushable_body.global_position
    var push_direction: Vector3 = - col.get_normal()

    pushable_body.apply_impulse(push_direction * PUSHABLE_FORCE * delta, push_position)

func hack_setup_collision_shape(_ignore: Variant) -> void:
  setup_collision_shape()

func set_crouch(crouched: bool) -> void:
  if is_crouching == crouched:
    return

  # todo: prevent uncrouching if there's no space
  is_crouching = crouched

  var target_height: float = settings.crouch_height if is_crouching else settings.height

  if crouch_tween:
    crouch_tween.kill()

  crouch_tween = create_tween()
  crouch_tween.tween_property(self, "height", target_height, CROUCH_TIME)
  crouch_tween.parallel().tween_method(hack_setup_collision_shape, null, null, CROUCH_TIME)

  if is_crouching:
    is_running = false

func jump() -> void:
  set_crouch(false)
  velocity.y = sqrt(-2 * GRAVITY * settings.gravity_factor * settings.jump_height)
  state = ControllerState.InAir
  jumped.emit()

func handle_crouching() -> void:
  if not settings.can_crouch:
    return

  if state == ControllerState.Flying:
    return

  if Input.is_action_just_pressed("player_crouch"):
    set_crouch(not is_crouching)

func handle_running() -> void:
  if not settings.can_run:
    return

  if state == ControllerState.Flying:
    return

  if Input.is_action_just_pressed("player_run"):
    is_running = not is_running
    set_crouch(false)

func handle_flying() -> void:
  if not handle_input:
    return

  if not settings.can_fly:
    return
  
  if Input.is_action_just_pressed("player_jump"):
    if doubletap_action == "player_jump" and doubletap_timer > 0.0:
      state = ControllerState.Flying
    else:
      doubletap_timer = DOUBLETAP_TIME
      doubletap_action = "player_jump"

  if Input.is_action_just_pressed("player_crouch"):
    if doubletap_action == "player_crouch" and doubletap_timer > 0.0:
      state = ControllerState.InAir
    else:
      doubletap_timer = DOUBLETAP_TIME
      doubletap_action = "player_crouch"
      
func _physics_process(delta: float) -> void:
  if not settings:
    return

  doubletap_timer = max(0.0, doubletap_timer - delta)

  if doubletap_timer == 0.0:
    doubletap_action = ""

  process_physics(delta)
  moved.emit(velocity)

  process_state()
