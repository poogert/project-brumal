
extends RayCast3D

func _physics_process(delta: float) -> void:
	force_raycast_update()
	playerdata.IsBlocking = is_colliding()
