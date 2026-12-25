extends CharacterBody3D

@onready var navigation_agent_3d: NavigationAgent3D = $NavigationAgent3D
@export var target: Node3D
@onready var area_3d: Area3D = $Area3D
@onready var timer: Timer = $Timer

@export var SMOOTHING_FACTOR = .1
@export var SPEED = 150.0
@export var UPDATE_TIME = .2
var update_timer = 0.0
func _physics_process(delta: float) -> void:
	move_to_agent(delta)

func update_target_location(target_location):
	navigation_agent_3d.set_target_position(target_location) 
	
func move_to_agent(delta: float, speed: float = SPEED):
	update_timer -= delta
	if update_timer <= 0.0:
		update_timer = UPDATE_TIME
		if target:
			update_target_location(target.position)
			
	if not is_on_floor():
		velocity += get_gravity() * delta
		move_and_slide()
		return
		
	if navigation_agent_3d.is_navigation_finished():
		return
	
	var next_pos = navigation_agent_3d.get_next_path_position()
	var dir = (next_pos - global_position).normalized()
	dir.y = 0
	var current_facing = -global_transform.basis.z
	var new_dir = current_facing.slerp(-dir, SMOOTHING_FACTOR).normalized()
	look_at((global_position + new_dir), Vector3.UP)
	velocity = velocity.lerp(dir*speed*delta, SMOOTHING_FACTOR)
	move_and_slide()
