class_name MouseLook
extends Node3D

@export var root_node: NodePath
@export var pitch_limit: float = 80.0;
@export var sensitivity: float = 0.5;

var root: Node3D
var yaw_angle: float = 0.0;
var pitch_angle: float = 0.0;
var handle_input: bool = true;

func enable_input() -> void:
  handle_input = true

func disable_input() -> void:
  handle_input = false

func _ready() -> void:
  if root_node:
    root = get_node(root_node)

  if not root:
    root = get_parent()

  if not root or not root is Node3D:
    push_error("MouseLook must be a child of a Node3D")
    return

  yaw_angle = root.transform.basis.get_euler().y
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
  if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and handle_input:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

  if not handle_input or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
    return

  if event is InputEventMouseMotion:
    yaw_angle -= event.relative.x * 0.01 * sensitivity
    pitch_angle -= event.relative.y * 0.01 * sensitivity

    var pitch_limit_radians: float = deg_to_rad(pitch_limit)
    pitch_angle = clampf(pitch_angle, -pitch_limit_radians, pitch_limit_radians)

func _physics_process(_delta: float) -> void:
  root.transform.basis = Basis(Vector3.UP, yaw_angle)
  transform.basis = Basis(Vector3.RIGHT, pitch_angle)
