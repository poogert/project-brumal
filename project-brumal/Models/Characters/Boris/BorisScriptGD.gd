extends Node3D


@onready var borisAP: AnimationPlayer = $rig/AnimationPlayer
@export var borisAT: AnimationTree
@export var sound: AudioStreamPlayer3D

var lines: Array[String] = [
	"res://Models/Characters/Boris/Voicelines/NewVL/VoiceMeno1.wav",
	"res://Models/Characters/Boris/Voicelines/NewVL/VoiceMeno2.wav",
	"res://Models/Characters/Boris/Voicelines/NewVL/Voicemeno3.wav",
	"res://Models/Characters/Boris/Voicelines/NewVL/Voicemeno4.wav"
]

var line = int(0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	borisAP.play("Hunchback")
	pass
	#borisAP.autoplay = "Hunchback"
# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	if(line >= lines.size()): line = 0
	
	sound.stream = ResourceLoader.load(lines[line])
	print("sound : " + str(sound.stream))
	sound.play()
	line += 1
	borisAT.set("parameters/MouthBlend/add_amount", 1.0)
	print("mouthing")
	
	while (sound.playing):
		await get_tree().create_timer(.1).timeout
	borisAT.set("parameters/MouthBlend/add_amount", 0.0)
	print("NOT mouthing")	
	
