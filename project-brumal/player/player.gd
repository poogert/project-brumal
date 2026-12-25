extends CharacterBody3D
class_name player
@export var noise: FastNoiseLite
@export var DEFAULT_SPEED: float = 3
@export var CROUCH_SPEED: float = 2
@export var CRAWL_SPEED: float = 1.5
@export var SPRINT_SPEED: float = 6.0
#const PlayerData = preload("uid://bw0l1biis8agw")
@onready var PlayerData = load("res://player/playerdata.gd")
# Dev mode
@export var dev_mode_check: bool = true
const DEV_MODE: float = 3.0
const PLAYER_MODE: float = 1.0
var ALIVE = true
var input_dir := Vector2(0,0)
const HEAD_CROUCH_OFFSET: float = -0.6
const HEAD_CRAWL_OFFSET: float = -1.2
const FOV_DEFAULT: float = 70.0
const FOV_SPRINT: float = 85.0
const ROTATION_AMOUNT: float = 35.0
const ITEM_OUT_OFFSET: float = -1.0
var _item_rest_y: float
const RECOVERY_DELAY_MS: float = 2000.0 # 2000 milliseconds = 2 seconds
const STAMINA_REGEN_RATE: int = 2
const SPRINT_USAGE_RATE: int = 5
const JUMP_USAGE_RATE: int = 15
const CLIMBING_SPEED: float = 3.5

# Exports
@export var speed: float = 3.0
@export var jump_velocity: float = 4.5
@export var sensitivity: float = 0.003
@export var stand_col: CollisionShape3D
@export var crouch_col: CollisionShape3D
@export var player_node: Node3D # Scene root reference
@export var head: Node3D
@export var camera: Camera3D
@export var headeffects: Node3D
@export var handeffects: Node3D
@export var sound: AudioStreamPlayer3D
@export var stamina_timer: Timer
@export var rope_detector: Area3D

# Item scenes
@export var lamp_scene: PackedScene
@export var pickaxe_scene: PackedScene
@export var flare_scene: PackedScene
@export var ghook_scene: PackedScene
@export var CHAINSAW_scene: PackedScene
#@export var map_scene: PackedScene

# Bobbing point
var bob_time: float = 0.0

# Rotation lerping
var target_rotation_z: float = 0.0
var current_rotation_z: float = 0.0

var leaning_check: bool = false

# Crawl/crouch lerping
var finished_lowering: bool = false
var height_adjustments_running: bool = false

var item_setting: bool = false

var target_fov: float = 70.0

# Item States
enum Items {
	LAMP,
	PICKAXE,
	FLARE,
	GHOOK,
	MAP,
	CHAINSAW,
	EMPTY,
	ALL,
	NONE
}

var current_item: Items = Items.EMPTY

# 1 lamp 2 pickaxe 3 flare 4 grapple hook 5 map 6 CHAINSAW
static var available_items: Array[bool] = [false, false, false, false, false, false]

static func equip_item(item: Items, give: bool = false) -> void:
	match item:
		Items.LAMP:
			available_items[0] = give
		Items.PICKAXE:
			available_items[1] = give
		Items.FLARE:
			available_items[2] = give
		Items.GHOOK:
			available_items[3] = give
		Items.MAP:
			available_items[4] = give
		Items.ALL:
			for i in range(available_items.size()):
				available_items[i] = give

func print_items() -> void:
	print(
		"1) lamp : " + ("available" if available_items[0] else "NOT available") + "\n" +
		"2) pickaxe : " + ("available" if available_items[1] else "NOT available") + "\n" +
		"3) flare : " + ("available" if available_items[2] else "NOT available") + "\n" +
		"4) grapple-hook : " + ("available" if available_items[3] else "NOT available") + "\n" +
		"5) map : " + ("available" if available_items[4] else "NOT available") + "\n"
	)

func has_item(item: Items) -> bool:
	match item:
		Items.LAMP:
			return available_items[0]
		Items.PICKAXE:
			return available_items[1]
		Items.FLARE:
			return available_items[2]
		Items.GHOOK:
			return available_items[3]
		Items.MAP:
			return available_items[4]
		_:
			return false

func set_item(selected_item: Items, item_scene: PackedScene) -> void:
	if not has_item(selected_item):
		if sound:
			sound.play()
		return

	if item_setting:
		return
	item_setting = true

	if current_item != Items.EMPTY:
		await item_switch_tween(true) # out
		remove_item()

	if selected_item == current_item:
		current_item = Items.EMPTY
		item_setting = false
		return
	
	current_item = selected_item

	if item_scene:
		var item_instance = item_scene.instantiate()
		if item_instance is Node3D:
			handeffects.add_child(item_instance)
			await item_switch_tween(false)

	item_setting = false

func remove_item() -> void:
	if handeffects.get_child_count() <= 0:
		return
	
	var child = handeffects.get_child(0)
	handeffects.remove_child(child)
	child.queue_free()

# Movement States
enum MovementState {
	IDLE,
	RUNNING,
	CROUCHING,
	CRAWLING,
	WALKING,
	CLIMBING
}

var current_state: MovementState = MovementState.IDLE
var is_on_rope: bool = false

func is_neutral_state() -> bool:
	return current_state == MovementState.IDLE or current_state == MovementState.WALKING

func can_un_crouch_check() -> bool:
	return not PlayerData.IsBlocking

func set_state(state: MovementState) -> void:
	if is_neutral_state():
		current_state = state

func set_default_state() -> void:
	current_state = MovementState.IDLE

func on_rope_entered(body: Node3D) -> void:
	if body.is_in_group("rope") or body.is_in_group("ropescene"):
		is_on_rope = true

func on_rope_exited(body: Node3D) -> void:
	if body.is_in_group("rope") or body.is_in_group("ropescene"):
		is_on_rope = false

# Timer for draining
var last_stamina_drain_time: float = 0.0

func sprint_drain_stamina() -> void:
	if current_state != MovementState.RUNNING:
		return
	if not has_min_action_stamina(SPRINT_USAGE_RATE):
		stop_sprint()
		return

	print("Stamina Level -> ", PlayerData.stamina)
	PlayerData.stamina -= SPRINT_USAGE_RATE
	last_stamina_drain_time = Time.get_ticks_msec()

func stop_sprint() -> void:
	set_default_state()
	speed = DEFAULT_SPEED * DEV_MODE if dev_mode_check else DEFAULT_SPEED * PLAYER_MODE
	target_fov = FOV_DEFAULT

func set_default_speed() -> void:
	speed = DEFAULT_SPEED * DEV_MODE if dev_mode_check else DEFAULT_SPEED * PLAYER_MODE

func jump_drain_stamina() -> void:
	PlayerData.stamina -= JUMP_USAGE_RATE
	last_stamina_drain_time = Time.get_ticks_msec()

func has_min_action_stamina(min_val: int) -> bool:
	return PlayerData.stamina >= min_val

func recover_stamina() -> void:
	if PlayerData.stamina == PlayerData.MAX_STAMINA:
		return
	if (Time.get_ticks_msec() - last_stamina_drain_time) <= RECOVERY_DELAY_MS:
		return
	if not is_neutral_state():
		return

	var min_stamina_state = PlayerData.MAX_STAMINA - STAMINA_REGEN_RATE
	
	if PlayerData.stamina > min_stamina_state and PlayerData.stamina < PlayerData.MAX_STAMINA:
		PlayerData.stamina += PlayerData.MAX_STAMINA - PlayerData.stamina

	if PlayerData.stamina < PlayerData.MAX_STAMINA:
		PlayerData.stamina += STAMINA_REGEN_RATE

func calculate_stamina() -> void:
	sprint_drain_stamina()
	recover_stamina()

# Godot event methods
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_item_rest_y = handeffects.transform.origin.y
	if stamina_timer:
		stamina_timer.timeout.connect(calculate_stamina)

	if dev_mode_check:
		equip_item(Items.ALL, true)
		PlayerData.calcium_fuel += 1000
		PlayerData.flare_count += 100
	
	if rope_detector:
		rope_detector.body_entered.connect(on_rope_entered)
		rope_detector.body_exited.connect(on_rope_exited)

func _unhandled_input(event: InputEvent) -> void:
	if ALIVE:
		if event is InputEventMouseMotion:
			camera.rotate_x(-event.relative.y * sensitivity)
			if player_node:
				player_node.rotate_y(-event.relative.x * sensitivity)
			
			# Clamp camera X rotation between -90 and 90 degrees
			camera.rotation_degrees = Vector3(
				clamp(camera.rotation_degrees.x, -90.0, 90.0),
				camera.rotation_degrees.y,
				camera.rotation_degrees.z
			)

func _process(delta: float) -> void:
	_handle_fov()
	match playerdata.health:
		var x when x<1:
			set_state(MovementState.CRAWLING)
			ALIVE = false
	_handle_input()

func _physics_process(delta: float) -> void:
	_handle_movement(delta)
	_handle_leaning(delta)
	_handle_bobbing(delta)
	update_player_info()

# Functions
func _handle_leaning(delta: float) -> void:
	if leaning_check:
		current_rotation_z = lerp(current_rotation_z, target_rotation_z, 9.0 * delta)
		var basis = Basis.from_euler(Vector3(0, 0, deg_to_rad(current_rotation_z)))
		head.transform = Transform3D(basis, head.transform.origin)
	else:
		current_rotation_z = lerp(current_rotation_z, 0.0, 9.0 * delta)
		var basis = Basis.from_euler(Vector3(0, 0, deg_to_rad(current_rotation_z)))
		head.transform = Transform3D(basis, head.transform.origin)

func _handle_fov() -> void:
	if target_fov != camera.fov:
		camera.fov = lerp(camera.fov, target_fov, 0.1)

func _handle_input() -> void:
	# Close window
	if Input.is_action_just_pressed("escape"):
		get_tree().quit()
	if(ALIVE):
		# Debug print
		if Input.is_action_just_pressed("debug print"):
			print_items()

		# Items
		if Input.is_action_just_pressed("itemone"):
			await set_item(Items.LAMP, lamp_scene)
		if Input.is_action_just_pressed("itemtwo"):
			await set_item(Items.PICKAXE, pickaxe_scene)
		if Input.is_action_just_pressed("itemthree"):
			await set_item(Items.FLARE, flare_scene)
		if Input.is_action_just_pressed("itemfour"):
			await set_item(Items.GHOOK, ghook_scene)
		if Input.is_action_just_pressed("itemfive"):
			await set_item(Items.GHOOK, CHAINSAW_scene)

		# Crouching
		if Input.is_action_just_pressed("crouch"):
			if is_neutral_state():
				finished_lowering = false
				set_state(MovementState.CROUCHING)
				if stand_col: stand_col.disabled = true
				speed = CROUCH_SPEED * DEV_MODE if dev_mode_check else CROUCH_SPEED * PLAYER_MODE
				lerp_head_height(HEAD_CROUCH_OFFSET)
			elif can_un_crouch_check():
				finished_lowering = true
				set_default_state()
				if stand_col: stand_col.disabled = false
				set_default_speed()
				reset_head_height()

		# Crawling
		if Input.is_action_just_pressed("crawl"):
			if is_neutral_state():
				finished_lowering = false
				set_state(MovementState.CRAWLING)
				if stand_col: stand_col.disabled = true
				speed = CRAWL_SPEED * DEV_MODE if dev_mode_check else CRAWL_SPEED * PLAYER_MODE
				lerp_head_height(HEAD_CRAWL_OFFSET)
			elif can_un_crouch_check():
				finished_lowering = true
				set_default_state()
				if stand_col: stand_col.disabled = false
				set_default_speed()
				reset_head_height()

		# Sprinting
		if Input.is_action_pressed("sprint") and is_neutral_state() and has_min_action_stamina(SPRINT_USAGE_RATE):
			set_state(MovementState.RUNNING)
			speed = SPRINT_SPEED * DEV_MODE if dev_mode_check else SPRINT_SPEED * PLAYER_MODE
			target_fov = FOV_SPRINT

		if Input.is_action_just_released("sprint") and current_state == MovementState.RUNNING:
			stop_sprint()

		# Leaning
		if Input.is_action_pressed("LeanLeft"):
			leaning_check = true
			target_rotation_z = ROTATION_AMOUNT
		if Input.is_action_just_released("LeanLeft"):
			leaning_check = false
			target_rotation_z = 0.0
		if Input.is_action_pressed("LeanRight"):
			leaning_check = true
			target_rotation_z = -ROTATION_AMOUNT
		if Input.is_action_just_released("LeanRight"):
			leaning_check = false
			target_rotation_z = 0.0

		# Jumping
		if Input.is_action_just_pressed("jump") and is_on_floor() and has_min_action_stamina(JUMP_USAGE_RATE) and not is_on_rope:
			velocity.y = jump_velocity
			jump_drain_stamina()

		if Input.is_action_pressed("jump") and is_on_rope:
			velocity.y = CLIMBING_SPEED

		if Input.is_action_just_released("jump") and is_on_rope:
			velocity.y = 0.0

func _handle_movement(delta: float) -> void:
	var vel = velocity
	
	if not is_on_floor() and not is_on_rope:
		vel += get_gravity() * delta
		PlayerData.IsInAir = true
	else:
		PlayerData.IsInAir = false
	if(ALIVE):
		input_dir = Input.get_vector("left", "right", "forward", "backward")
	else:
		input_dir.x = 0
		input_dir.y = 0

	var direction := (head.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction != Vector3.ZERO:
		if current_state == MovementState.IDLE:
			set_state(MovementState.WALKING)
		vel.x = direction.x * speed
		vel.z = direction.z * speed
	else:
		if current_state == MovementState.WALKING:
			set_default_state()
		vel.x = 0.0
		vel.z = 0.0

	velocity = vel
	move_and_slide()

func _handle_bobbing(delta: float) -> void:
	var vel = velocity
	var actual_speed := Vector2(vel.x, vel.z).length()

	if actual_speed > 0.01 and is_on_floor():
		bob_time += delta * actual_speed * 5.0
		var bob := sin(bob_time) * 0.06

		const HAND_OFFSET := PI / 4.0
		var bob_hand := sin(bob_time + HAND_OFFSET) * 0.06

		var het = headeffects.transform
		if(playerdata.health < 75):
			het.origin.x = bob * ((playerdata.health * noise.get_noise_1d(delta)) * 200 - 1)
		het.origin.y = bob
		headeffects.transform = het

		var hand = handeffects.transform
		hand.origin.x = bob_hand * ((playerdata.health * noise.get_noise_1d(delta)) * 200 - 1)
		hand.origin.y = bob_hand
		handeffects.transform = hand
	else:
		bob_time = 0.0

func update_player_info() -> void:
	PlayerData.player_position = global_position
	PlayerData.camera_position = camera.global_position
	
	PlayerData.look_direction = camera.global_transform.basis.z * -1.0

	PlayerData.rot_horizontal = player_node.rotation.y if player_node else 0.0
	PlayerData.rot_vertical = camera.rotation.x
	
	PlayerData.CurrentState = MovementState.keys()[current_state]
	PlayerData.CurrentItem = Items.keys()[current_item]
	PlayerData.hotbarinventory = available_items

# Lerps
func lerp_head_height(offset: float) -> void:
	if height_adjustments_running:
		return
	height_adjustments_running = true

	var tf = head.transform
	var start_y = tf.origin.y
	var target_y = start_y + offset

	var duration := 0.15
	var elapsed := 0.0

	while elapsed < duration:
		if finished_lowering:
			break
		elapsed += get_process_delta_time()
		var t = elapsed / duration
		tf.origin.y = lerp(start_y, target_y, t)
		head.transform = tf
		await get_tree().process_frame

	tf.origin.y = target_y
	head.transform = tf
	height_adjustments_running = false

func reset_head_height() -> void:
	if height_adjustments_running:
		return
	height_adjustments_running = true

	var tf = head.transform
	var start_y = tf.origin.y
	var target_y := 0.0

	var duration := 0.12
	var elapsed := 0.0

	while elapsed < duration:
		if not finished_lowering:
			break
		elapsed += get_process_delta_time()
		var t = elapsed / duration
		tf.origin.y = lerp(start_y, target_y, t)
		head.transform = tf
		await get_tree().process_frame

	tf.origin.y = 0.0
	head.transform = tf
	height_adjustments_running = false

func item_switch_tween(move_out: bool) -> void:
	var tf = handeffects.transform
	var start_y = tf.origin.y
	var target_y = (_item_rest_y + ITEM_OUT_OFFSET) if move_out else _item_rest_y

	var duration := 0.15
	var elapsed := 0.0

	while elapsed < duration:
		elapsed += get_process_delta_time()
		var t = elapsed / duration
		tf.origin.y = lerp(start_y, target_y, t)
		handeffects.transform = tf
		await get_tree().process_frame

	tf.origin.y = target_y
	handeffects.transform = tf
