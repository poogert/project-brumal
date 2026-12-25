

class_name playerdata
extends Node

const MAX_STAMINA = int(200)
const INITIAL_HEALTH = int(100)
const INITIAL_FLARE_COUNT = int(5)
const INITIAL_CALCIUM_COUNT = int(100)

# player info      =========================================
static var player_position = Vector3()
#static Vector3 player_position;
static var  camera_position = Vector3()
static var  look_direction = Vector3()
#public static Vector3 camera_position;
#public static Vector3 look_direction;
static var rot_horizontal = float()
static var rot_vertical = float()
#public static float rot_horizontal;
#public static float rot_vertical; 

#player resources =========================================
static var flare_count = int(5)
static var calcium_fuel = INITIAL_CALCIUM_COUNT

func GetCalciumFuel():
	return calcium_fuel

func SetCalciumFuel(value: float):
	calcium_fuel = value

static var stamina = int(MAX_STAMINA)
static var health = int(INITIAL_HEALTH)

static var CurrentState = String("")

static func GetCurrentState():
	return CurrentState

func SetCurrentState(value: String):
	CurrentState = value

static var CurrentItem = String("")

static var IsInAir = bool(false)
static var IsBlocking = bool(false)
static var hotbarinventory: Array[bool] = [false,false,false,false,false]

#raycast
static var ray: Dictionary = {
	"colliding": false,
	"point": Vector3()
}
static var collider: Node
func GetCollider() -> Node:
	return collider

func SetCollider(value: Node):
	collider = value
