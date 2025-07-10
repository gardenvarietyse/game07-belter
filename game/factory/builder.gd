class_name Builder
extends RayCast3D

enum BuilderState {
  INACTIVE,
  PLACING,
}

const OUTPUT_NODE_NAME: String = "buildables"

@export var ghost_material: Material

var state: BuilderState = BuilderState.INACTIVE

var buildable_resource: BuildableResource
var buildable_ghost: MeshInstance3D
@onready var buildable_ghost_area: Area3D = $"GhostArea"
var buildable_ghost_area_shape: BoxShape3D

var valid_placement: bool = false
var ghost_rotation: int = 0

func set_state(new_state: BuilderState) -> void:
  if new_state == state:
    return

  state = new_state

  if state == BuilderState.INACTIVE:
    buildable_resource = null
    clear_ghost()
  elif state == BuilderState.PLACING:
    create_ghost()
  else:
    push_error("Unknown BuilderState: %s" % str(state))

func set_buildable(buildable: BuildableResource) -> void:
  if not buildable:
    push_error("Cannot set null buildable resource")
    return
    
  buildable_resource = buildable

  create_ghost()

func can_place() -> bool:
  if state != BuilderState.PLACING:
    return false

  if not buildable_resource or not buildable_ghost:
    push_error("Cannot place without buildable resource or ghost")
    return false

  if not is_colliding():
    return false
 
  return valid_placement

func check_valid_placement():
  if not buildable_ghost_area:
    push_error("Buildable ghost area is null, cannot check valid placement")
    return false

  var overlapping_ghost_areas: Array[Area3D] = buildable_ghost_area.get_overlapping_areas()
  print(overlapping_ghost_areas)
  var overlapping_patches: Array[Area3D] = overlapping_ghost_areas.filter(func(area: Area3D) -> bool:
    return area.is_in_group("resource_patch")
  )
  var overlapping_other = max(0, overlapping_ghost_areas.size() - overlapping_patches.size())

  print("overlapping %d total; %d patches, %d other" % [
    overlapping_ghost_areas.size(),
    overlapping_patches.size(),
    overlapping_other,
  ])

  # todo: check that all patches are of same type
  valid_placement = overlapping_patches.size() > 0
  valid_placement = valid_placement and overlapping_other == 0

func place_building() -> void:
  if not can_place():
    return

  var buildables_root: Node3D = owner.get_node_or_null(OUTPUT_NODE_NAME) as Node3D
  if not buildables_root:
    buildables_root = Node3D.new()
    buildables_root.name = OUTPUT_NODE_NAME
    owner.add_child(buildables_root)

  if not buildable_resource.scene:
    push_error("Buildable resource has no scene to instantiate")
    return

  var building: Node3D = buildable_resource.scene.instantiate()
  if not building:
    push_error("Failed to instantiate buildable resource")
    return

  buildables_root.add_child(building)
  building.global_transform.origin = buildable_ghost.global_transform.origin - buildable_resource.scene_offset

  set_state(BuilderState.INACTIVE)

#
# ghost management
#

func clear_ghost() -> void:
  if buildable_ghost:
    get_tree().root.remove_child(buildable_ghost)
    buildable_ghost.queue_free()
    buildable_ghost = null
    buildable_ghost_area.monitoring = false

func create_ghost() -> void:
  if not buildable_resource:
    push_error("Cannot create ghost without buildable resource")
    return

  clear_ghost()

  buildable_ghost = MeshInstance3D.new()
  buildable_ghost.mesh = buildable_resource.mesh
  buildable_ghost.visible = false
  buildable_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  buildable_ghost.material_override = ghost_material

  get_tree().root.add_child(buildable_ghost)

  buildable_ghost_area_shape = NodeTools.get_collision_shape(buildable_ghost_area).shape as BoxShape3D
  
func place_ghost(ghost_position: Vector3) -> void:
  if not buildable_ghost:
    push_error("Buildable ghost is null, cannot set ghost_position")
    return

  ghost_position.x = int(ghost_position.x)
  ghost_position.y = int(ghost_position.y)
  ghost_position.z = int(ghost_position.z)

  buildable_ghost.global_transform.origin = ghost_position + buildable_resource.scene_offset
  buildable_ghost.visible = true

  var ghost_aabb = buildable_ghost.get_aabb()
  
  buildable_ghost_area.global_transform.origin = ghost_position + buildable_resource.scene_offset
  buildable_ghost_area.global_transform.origin.y += ghost_aabb.size.y * 0.5
  buildable_ghost_area.global_rotation = Vector3.ZERO

  buildable_ghost_area_shape.extents = ghost_aabb.size * 0.5

  check_valid_placement()
  
func show_ghost() -> void:
  if buildable_ghost:
    buildable_ghost.visible = true
    buildable_ghost_area.monitoring = true

    if valid_placement:
      (buildable_ghost.material_override as StandardMaterial3D).albedo_color = Color(0.0, 1.0, 0.0, 0.5) # green
      (buildable_ghost.material_override as StandardMaterial3D).emission = Color(0.0, 1.0, 0.0, 0.5) # green
    else:
      (buildable_ghost.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.0, 0.0, 0.5) # red
      (buildable_ghost.material_override as StandardMaterial3D).emission = Color(1.0, 0.0, 0.0, 0.5) # red

func hide_ghost() -> void:
  if buildable_ghost:
    buildable_ghost.visible = false
    buildable_ghost_area.monitoring = false

#
# logic
#

func _process(_delta: float) -> void:
  if not is_colliding():
    hide_ghost()
    return

  if state == BuilderState.PLACING:
    show_ghost()
    var target_point: Vector3 = get_collision_point()
    place_ghost(target_point)

func _input(event: InputEvent) -> void:
  if event.is_action_pressed("player_build"):
    if state == BuilderState.INACTIVE:
      # todo: buildable picker ui
      buildable_resource = load("res://game/factory/buildable/miner_v1.buildable.tres")

      set_state(BuilderState.PLACING)
    elif state == BuilderState.PLACING:
      set_state(BuilderState.INACTIVE)
      return

    if buildable_resource or not is_colliding():
      return

    create_ghost()

    var target_point: Vector3 = get_collision_point()
    place_ghost(target_point)
  elif event.is_action_pressed("player_fire"):
    place_building()
