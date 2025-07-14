class_name Builder
extends RayCast3D

enum BuilderState {
  INACTIVE,
  PLACING,
}

enum BuildablePlacement {
  SINGLE,
  MULTIPLE,
}

const OUTPUT_NODE_NAME: String = "buildables"
const DISTANCE_FADE_MAX_DISTANCE: float = 4096.0

@export var attachment_point_material: StandardMaterial3D = null

var state: BuilderState = BuilderState.INACTIVE
var placing_point: int = 0
var points: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]

var source_machine: Node3D = null

var valid_placement: bool = false

var buildable_resource: BuildableResource
var builder_ghost: BuilderGhost = null

func set_state(new_state: BuilderState) -> void:
  if new_state == state:
    return

  state = new_state

  if state == BuilderState.INACTIVE:
    SignalBus.emit(Interactable.SET_MESSAGE, {
      "message": "",
      "prio": 2,
    })

    buildable_resource = null
    placing_point = 0
    valid_placement = false
    points = [Vector3.ZERO, Vector3.ZERO]

    if attachment_point_material:
      attachment_point_material.distance_fade_min_distance = DISTANCE_FADE_MAX_DISTANCE
      attachment_point_material.distance_fade_max_distance = DISTANCE_FADE_MAX_DISTANCE

    clear_ghost()
  elif state == BuilderState.PLACING:
    SignalBus.emit(Interactable.SET_MESSAGE, {
      "message": "placing %s" % buildable_resource.name,
      "prio": 2,
    })

    if attachment_point_material:
      attachment_point_material.distance_fade_min_distance = abs(target_position.z) * 1.5
      attachment_point_material.distance_fade_max_distance = 0.0
    create_ghost()
  else:
    push_error("Unknown BuilderState: %s" % str(state))

func set_buildable(buildable: BuildableResource) -> void:
  if not buildable:
    push_error("Cannot set null buildable resource")
    return
    
  # todo: allow switching buildable while in PLACING state
  buildable_resource = buildable

  set_state(BuilderState.PLACING)

func can_place() -> bool:
  if state != BuilderState.PLACING:
    return false

  if not is_colliding():
    return false
 
  return valid_placement

func build() -> void:
  if not can_place() and buildable_resource.placement == BuildablePlacement.SINGLE:
    return

  var buildables_root: Node3D = owner.get_node_or_null(OUTPUT_NODE_NAME) as Node3D
  if not buildables_root:
    buildables_root = Node3D.new()
    buildables_root.name = OUTPUT_NODE_NAME
    owner.add_child(buildables_root)

  var building: Node3D = builder_ghost.build(buildables_root)

  if source_machine:
    if not "target" in source_machine:
      push_error("Source attachment point does not have a 'target' property")
    else:
      source_machine.set("target", building)

  set_state(BuilderState.INACTIVE)

#
# ghost management
#

func placement_valid() -> void:
  valid_placement = true

func placement_invalid() -> void:
  valid_placement = false

func clear_ghost() -> void:
  if builder_ghost:
    builder_ghost.placement_valid.disconnect(placement_valid)
    builder_ghost.placement_invalid.disconnect(placement_invalid)

    get_tree().root.remove_child(builder_ghost)
    builder_ghost.queue_free()
    builder_ghost = null

func create_ghost() -> void:
  if not buildable_resource:
    push_error("Cannot create ghost without buildable resource")
    return

  clear_ghost()

  builder_ghost = BuilderGhost.new()
  builder_ghost.name = "BuilderGhost"

  get_tree().root.add_child(builder_ghost)

  builder_ghost.placement_valid.connect(placement_valid)
  builder_ghost.placement_invalid.connect(placement_invalid)

  builder_ghost.create_ghost(buildable_resource)
  
func place_ghost() -> void:
  if not builder_ghost:
    push_error("Buildable ghost is null, cannot set ghost_position")
    return

  builder_ghost.update_ghost(points)
  
func show_ghost() -> void:
  if builder_ghost:
    builder_ghost.show_ghost()

func hide_ghost() -> void:
  if builder_ghost:
    builder_ghost.hide_ghost()

#
# logic
#

func _physics_process(_delta: float) -> void:
  if not is_colliding():
    hide_ghost()
    return

  if state == BuilderState.PLACING:
    show_ghost()

    if placing_point == 0:
      source_machine = null
  
    var target_point: Vector3 = get_collision_point()

    var collider = get_collider()
    if collider is CollisionObject3D:
      var collision_object: CollisionObject3D = collider as CollisionObject3D

      # todo: handle input, output attachment points
      if collision_object.collision_layer == PhysicsLayer.ATTACHMENT_POINT:
        target_point = collider.global_transform.origin
        target_point.y -= 1.0
        source_machine = (collision_object.get_parent() as Node3D).get_parent() as Node3D

    target_point.x = floor(target_point.x)
    target_point.z = floor(target_point.z)
    
    if placing_point == 0:
      for i in range(points.size()):
        points[i] = target_point
    else:
      points[placing_point] = target_point
      # confine to cardinal directions
      if abs(points[placing_point].x - points[placing_point - 1].x) > abs(points[placing_point].z - points[placing_point - 1].z):
        points[placing_point].z = points[placing_point - 1].z
      else:
        points[placing_point].x = points[placing_point - 1].x


    place_ghost()

func _input(event: InputEvent) -> void:
  if event.is_action_pressed("player_build"):
    if state == BuilderState.INACTIVE:
      # todo: buildable picker ui
      var miner: BuildableResource = load("res://game/machine/miner_v1/miner_v1.buildable.tres")
      set_buildable(miner)

    elif state == BuilderState.PLACING:
      set_state(BuilderState.INACTIVE)
      return

  elif event is InputEventKey:
    var key_event: InputEventKey = event as InputEventKey
    if key_event.is_pressed() and key_event.keycode == KEY_B:
      var belt: BuildableResource = load("res://game/factory/buildable/belt_v1.buildable.tres")
      set_buildable(belt)

  elif event.is_action_pressed("wheel_down"):
    if builder_ghost:
      builder_ghost.rotate_ghost(true)

  elif event.is_action_pressed("wheel_up"):
    if builder_ghost:
      builder_ghost.rotate_ghost(false)

  elif event.is_action_pressed("player_lmb"):
    if not buildable_resource:
      return

    match buildable_resource.placement:
      Builder.BuildablePlacement.SINGLE:
        build()

      Builder.BuildablePlacement.MULTIPLE:
        if placing_point == 0:
          placing_point = 1
        else:
          if not Input.is_key_pressed(KEY_SHIFT) and points[placing_point - 1].distance_to(points[placing_point]) > 1.0:
            build()
          else:
            placing_point += 1
            points.append(points[placing_point - 1])
      _:
        push_error("Unknown BuildablePlacement: %s" % str(buildable_resource.placement))

  elif event.is_action_pressed("player_rmb"):
    if state == BuilderState.PLACING:
      set_state(BuilderState.INACTIVE)
      return

    clear_ghost()
    buildable_resource = null
    SignalBus.emit(Interactable.SET_MESSAGE, {
      "message": "",
      "prio": 2,
    })
