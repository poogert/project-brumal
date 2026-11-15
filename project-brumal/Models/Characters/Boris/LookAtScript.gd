extends Node3D



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var PlayerPos = Vector3(playerdata.camera_position)
	self.global_position = PlayerPos
