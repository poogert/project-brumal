extends Node3D

@onready var animation_player: AnimationPlayer = $gateNewtest/AnimationPlayer
@export var _switch: Switch
@export var Opened = true
@onready var Lever = $GateBody/leverRed
var StartClosed = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if _switch != null:
		_switch.switch_status.connect(_on_switch_status_reached_signal)
	else:
		Lever.lever_status.connect(_on_switch_status_reached_signal)
		
	if Opened:
		animation_player.play("GBOpen")
	else:
		StartClosed = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _on_switch_status_reached_signal(switch_toggle: bool) -> void:
	Opened = !Opened
	if StartClosed:
		if Opened:
			animation_player.play("GBClose")
		else:
			animation_player.play("GBOpen")
	else:
		if Opened:
			animation_player.play("GBOpen")
		else:
			animation_player.play("GBClose")
