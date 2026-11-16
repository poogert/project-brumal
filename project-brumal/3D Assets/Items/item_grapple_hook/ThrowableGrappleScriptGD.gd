extends Node

@export var throwable: PackedScene


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(Input.is_action_just_released("leftclick")):
		var hook = Node3D.new()
		hook = throwable.instantiate()
		
		#spawn in world
		get_tree().root.add_child(hook)
		
		#variable shortening
		var spawn = Vector3(playerdata.player_position)
		var direction = Vector3(playerdata.look_direction.normalized())
		
		spawn.y += float(0.5)
		spawn += direction * float(1.0)
		
		hook.global_position = spawn
		hook.look_at(spawn + direction, Vector3.UP)
		
