extends Node

@export var placed_hook: PackedScene
@export var hook_holding: Node3D
var currentHook: Node3D



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(Input.is_action_just_pressed("leftclick")):
		if(!playerdata.ray.colliding): return
		var position = Vector3(playerdata.ray.point)
		if(position == Vector3.ZERO): return
		
		#remove previous hook if it exists
		if(currentHook != null && is_instance_valid(currentHook)):
			currentHook.queue_free()
			currentHook = null
		var hook = Node3D.new()
		hook = placed_hook.instantiate()
		currentHook = hook
		
		get_tree().root.add_child(currentHook)
		
		var playerPos = Vector3(playerdata.player_position)
		var direction = Vector3(playerdata.look_direction.normalized())
		currentHook.look_at(direction, Vector3.UP)
		
		TweenHookToTarget(currentHook, playerPos, position)

func TweenHookToTarget(hook: Node3D, startPos: Vector3, targetPos: Vector3):
	#safety
	if(hook == null): return
	
	hook.global_position = startPos
	
	var distance = float(getGrappleDistance(startPos, targetPos))
	
	var time = float(NormalizeDistance(distance) / 2)
	
	var tween = get_tree().create_tween()
	tween.tween_property(
		hook,
		"global_position",
		targetPos,
		time
	).set_trans(tween.TransitionType.TRANS_QUAD).set_ease(tween.EaseType.EASE_OUT)

func getGrappleDistance(playerPos: Vector3, hookPos: Vector3) -> float:
	return playerPos.distance_to(hookPos)

func NormalizeDistance(distance: float) -> float:
	return clamp(distance / 10, 0.0, 1.0)
