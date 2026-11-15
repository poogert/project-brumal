extends RayCast3D



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if(is_colliding()):
#		playerdata.ray = (true, GetCollisionPoint())
		playerdata.ray["colliding"] = true
		playerdata.ray["point"] = get_collision_point()
	else:
		playerdata.ray["colliding"] = false
		playerdata.ray["point"] = null
