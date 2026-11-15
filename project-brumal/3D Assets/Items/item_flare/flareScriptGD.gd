extends Node3D

@export var throwable: PackedScene

var player: Node
var playerNode3D: Node3D
var playerBody: CharacterBody3D
var camera: Node3D

var playerposition = Vector3()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(Input.is_action_just_pressed("leftclick") && playerdata.flare_count > 0):
		
		var flare = throwable.instantiate()
		
		#spawn into world
		get_tree().root.add_child(flare)
		
		#variable shortening
		var spawn: Vector3 = playerdata.player_position
		var direction: Vector3 = playerdata.look_direction.normalized()
		
		# height and spacing from player offset
		spawn.y += float(0.5); 
		spawn += direction * float(1.0); 
		
		#spawn position
		flare.global_position = spawn
		flare.look_at(spawn + direction, Vector3.UP)
		
		#the throwable item currently has a rigidbody as child
		var rigidbody: RigidBody3D = flare.get_node("RigidBody3D")
		rigidbody.apply_impulse(direction * float(2.0))
		
		playerdata.flare_count -+ 1
		print("flares : " + str(playerdata.flare_count))
		 
