extends Node3D

var hp: int = 3
@onready var player_data: Node = get_node("/root/PlayerData")

func mine() -> void:
    
    hp -= 1

    if (hp <= 0):
        player_add_fuel(100)
        queue_free()


func player_add_fuel(amount: int) -> void:
    player_data.SetCalciumFuel(amount)