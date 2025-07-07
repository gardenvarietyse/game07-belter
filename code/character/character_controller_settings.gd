class_name CharacterControllerSettings
extends Resource

@export var initial_state: CharacterController.ControllerState = CharacterController.ControllerState.InAir

@export_group("Shape")
@export var width: float = 0.8
@export var height: float = 2.0
@export var eye_height: float = 0.9

@export_group("General movement")
@export var acceleration: float = 10.0

@export_group("Walk")
@export var walk_speed: float = 7.0

@export_group("Run")
@export var can_run: bool = true
@export var run_speed: float = 12.0

@export_group("Crouch")
@export var can_crouch: bool = true
@export var crouch_height: float = 1.0
@export var crouch_speed: float = 3.0

@export_group("Air")
@export var jump_height: float = 2
@export var gravity_factor: float = 1.0
@export var air_control: float = 0.1
@export var variable_jump_cut: float = 2.0

@export_group("Fly")
@export var can_fly: bool = false
@export var fly_speed: float = 10.0
