extends Node3D

@export var timer: Timer
@export var light: OmniLight3D
@export var particles: Node3D

var burn: GPUParticles3D
var smoke: GPUParticles3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.timeout.connect(flareDie)
	burn = particles.get_node("burn")
	smoke = particles.get_node("smoke")

func flareDie():
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(light, "light_energy", float(0), float(1.0))
	tween.tween_property(burn, "amount_ratio", float(0), float(1.0))
	tween.tween_callback(func(): burn.emitting = false)
	
	tween.tween_property(smoke, "amount_ratio", float(0), float(5.0))
	tween.tween_callback(func(): burn.emitting = false)
	
	
