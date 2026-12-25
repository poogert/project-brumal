extends Node3D

var animation_tree: AnimationTree
var state_machine: AnimationNodeStateMachinePlayback

var max_hold_time: float = .5
var holding_timer: float = 0
var is_holding: bool = false

const EQUIP = &"Equip"      # 0
const IDLE = &"IdleReal"    # 1
const CHARGE = &"Charge"    # 2
const HIT = &"Hit"          # 3
const MISS = &"Miss"        # 4
const SPRINT = &"Sprint"    # 5

#@onready var player_data = load("res://player/playerdata.gd")



func _ready() -> void:
	animation_tree =  get_node("AnimationTree") as AnimationTree
	state_machine = animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	state_machine.start(EQUIP)


func _physics_process(delta: float) -> void:
	print(holding_timer)
	
	var is_running_and_not_holding: bool = (get_player_state() == "RUNNING") and (is_holding == false)
	var is_not_running_and_not_holding: bool = (get_player_state() != "RUNNING") and (is_holding == false)
	if ( not (Input.is_action_pressed("leftclick")) ):
		is_holding = false
		if (is_running_and_not_holding):
			state_machine.travel(SPRINT)
		elif ( is_not_running_and_not_holding ):
			state_machine.travel(IDLE)
		return
	
	

	
	var is_miss: bool = state_machine.get_current_node() == MISS
	var is_hit: bool = state_machine.get_current_node() == HIT

		
	if ( not is_miss and not is_hit ):
		holding_timer += delta
		
		if (not is_holding):
			is_holding = true
			state_machine.travel( CHARGE ) 
			
	else:

		if (holding_timer >= max_hold_time):
			
			mine()

			if (mine()):
				state_machine.travel(HIT)
			else:
				state_machine.travel(MISS)

			holding_timer = 0.0

		elif (is_holding):
			state_machine.travel(IDLE)
			is_holding = false

		holding_timer = 0.0


func mine() -> bool:
	if (get_player_collider == null):
		return false

	var node_object = get_player_collider().get_parent().get_parent()
	node_object = node_object as Node

	var target = find_object(node_object)
	target = target as Node

	if (target == null):
		target.mine()
		return true
	else:
		return false


func find_object(target: Node) -> Node:
	if target == null:
		return null

	if target.has_method("mine"):
		return target

	return find_object(target.get_parent())

	
func get_player_state():
	print(playerdata.CurrentState)
	return playerdata.CurrentState
	

func get_player_collider() -> Node:
	return playerdata.collider
