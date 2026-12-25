extends Area3D


# Called when the node enters the scene tree for the first time.

@onready var player: player = $"../../Player"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if overlaps_body(player):
		playerdata.health = playerdata.health - 1
	pass
