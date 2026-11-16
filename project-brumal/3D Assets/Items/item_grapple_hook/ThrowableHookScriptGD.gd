extends RigidBody3D

@export var rope: PackedScene
@export var endRef: Node3D

var hit: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body is CharacterBody3D or hit:
		return

	# var distance = global_position.distance_to(PlayerData.player_position)
	# print("Distance to player: ", distance)

	var rope_instance = rope.instantiate() as Path3D
	
	get_tree().root.add_child(rope_instance)

	rope_instance.global_position = endRef.global_position

	rope_instance.curve.clear_points()
	rope_instance.curve.add_point(Vector3.ZERO)

	# var offset = 1.5
	# var spawn_global = PlayerData.player_position + (PlayerData.look_direction.normalized() * offset)
	
	var end_local = rope_instance.to_local(playerdata.player_position)
	rope_instance.curve.add_point(end_local)

	rope_instance.call("generate")

	set_deferred("freeze", true)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	hit = true
