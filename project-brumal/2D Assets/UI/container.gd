extends Container

@onready var dead: TextureRect = $"../StandSprite/Dead"
@onready var hurt: TextureRect = $"../Hurt"

@onready var stand_sprite: TextureRect = $"../StandSprite"
@onready var progress_bar: ProgressBar = $"../StandSprite/ProgressBar"
var blue = Color(0.921, 0.926, 0.93, 1.0)
var green = Color(0.0, 1.0, 0.0, 0.529) # Green with alpha of 50%
var red = Color(0.813, 0.74, 0.728, 1.0) # Red with alpha of 50%

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#progress_bar.modulate = fg.clamp(bg,playerdata.health)
	if playerdata.health < 75:
		hurt.modulate.a8 = (255 - (playerdata.health*2.55))
	else:
		hurt.modulate.a8 = 0
	progress_bar.value = playerdata.health
	if playerdata.health < 1:
		progress_bar.modulate = red
		stand_sprite.modulate = red
		dead.visible = true
		
		
	## remember ctrl + k to toggle comment on highlighted text - E
	#if get_tree().current_scene.name == "Player":
		#print(PlayerData.CurrentState())
		#if(PlayerData.CurrentState() == "idle"):
			#$StandSprite.visible = true
		#else:
			#$StandSprite.visible = false
		#if(PlayerData.CurrentState() == "crouching"):
			#$CrouchSprite.visible = true
		#else:
			#$CrouchSprite.visible = false
		#if(PlayerData.CurrentState() == "crawling"):
			#$CrawlSprite.visible = true
		#else:
			#$CrawlSprite.visible = false
	##else: 
		##print("fail")
	#print(playerdata.CurrentState + "state")
	match playerdata.CurrentState:
		"IDLE":
			stand_sprite.texture.current_frame = 0
		"CROUCHING":
			#print(playerdata.CurrentState + "state")
			stand_sprite.texture.current_frame = 1
		"CRAWLING":
			#print(playerdata.CurrentState)
			stand_sprite.texture.current_frame = 2
		_:
			stand_sprite.texture.current_frame = 0
