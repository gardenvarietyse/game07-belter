class_name AttachmentPoint
extends Node3D

enum AttachmentPointType {
  INPUT,
  OUTPUT,
}

@export var type: AttachmentPointType = AttachmentPointType.INPUT

@export var provided_machine: Node3D:
  get:
    return _provided_machine
  set(value):
    if type == AttachmentPointType.OUTPUT and (not "target" in value):
      push_error("Attachment point provided machine does not have a 'target' property")

    _provided_machine = value

var _provided_machine: Node3D = null

var attached_machine: Node3D = null

func attach(machine: Node3D) -> void:
  if attached_machine != null:
    push_error("Attachment point is already attached")
    return

  match type:
    AttachmentPointType.INPUT:
      if not "target" in machine:
        push_error("Cannot attach machine without 'target' to INPUT attachment point")
        return

      if machine.get("target") != null:
        push_error("Cannot attach machine to INPUT attachment point that already has a target")
        return

      machine.set("target", provided_machine)
      attached_machine = machine
    AttachmentPointType.OUTPUT:
      if provided_machine.get("target") != null:
        push_error("Cannot attach OUTPUT attachment point to machine that already has a target")
        return

      provided_machine.set("target", machine)
      attached_machine = machine

func detach() -> void:
  if attached_machine == null:
    push_error("Attachment point is not attached")
    return

  match type:
    AttachmentPointType.INPUT:
      attached_machine.set("target", null)
      attached_machine = null

    AttachmentPointType.OUTPUT:
      provided_machine.set("target", null)
      attached_machine = null
