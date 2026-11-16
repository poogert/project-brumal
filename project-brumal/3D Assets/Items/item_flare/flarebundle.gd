
extends Node
const Interactable = preload("uid://cdvxmabjreu3f")

# Called when the node enters the scene tree for the first time.
func Interact():
	playerdata.flare_count += 10
	print("player now has " + str(playerdata.flare_count) + " flares")
	self.queue_free()
