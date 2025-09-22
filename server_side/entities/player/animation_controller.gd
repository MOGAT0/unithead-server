extends Node

class_name ANIMATION_CONTROLLER

@onready var player: Player = $".."
@onready var weapon_holder: Node = %weaponHolder


var is_holding_weapon : bool = false
var gun_state : String = "Idle" #Idle / Adsing
var weapon_type : String = "AR" #AR / SMG

var new_animation = ""

func _process(delta: float) -> void:
	rpc("recieve_character_animation", new_animation)
	rpc("send_player_inputs",GlobalScript.adsON,GlobalScript.shooting)
	rpc("recieve_weapon_state_animation",is_holding_weapon,weapon_type,gun_state)

@rpc("any_peer")
func player_character_animation(new_anim : String):
	new_animation = new_anim

@rpc("any_peer")
func recieve_character_animation(new_animation: String):
	pass
	
@rpc("any_peer")
func weapon_state_animation(isholding:bool, weaponType : String, gunState:String):
	is_holding_weapon = isholding
	weapon_type = weaponType
	gun_state = gunState

@rpc("any_peer")
func recieve_weapon_state_animation(isholding:bool, weaponType : String, gunState:String):
	pass

@rpc("any_peer")
func player_is_on_floor(is_on_floor:bool):
	GlobalScript.player_is_on_floor = is_on_floor

@rpc("any_peer")
func player_velocity(_velocity: Vector3):
	GlobalScript.player_vel = _velocity

@rpc("any_peer")
func receive_player_inputs(adsON:bool,shooting:bool):
	GlobalScript.adsON = adsON
	GlobalScript.shooting = shooting
