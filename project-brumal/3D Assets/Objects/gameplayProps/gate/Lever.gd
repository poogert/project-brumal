class_name Lever
extends Node3D

var lever_toggle: bool = false
var lever: Node3D

var off := Vector3(0, 0, -65)
var on := Vector3(0, 0, 65)

var tween: Tween

var target_rotation: Vector3

signal lever_status(status: bool)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	lever = $"."
	target_rotation = off
	lever.rotation_degrees = target_rotation


func interact() -> void:
	
	lever_toggle = not lever_toggle
	lever_status.emit(lever_toggle)
	
	target_rotation = on if lever_toggle else off
	
	if tween:
		tween.kill()
	
	target_rotation = on if lever_toggle else off
	
	tween = create_tween()
	
	tween.set_trans(Tween.TRANS_SPRING)
	tween.set_ease(Tween.EASE_OUT)
	
	tween.tween_property(lever, "rotation_degrees", target_rotation, 0.5)
