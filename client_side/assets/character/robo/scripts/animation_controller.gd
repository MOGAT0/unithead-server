extends Node
class_name ANIMATION_CONTROLLER

@onready var animation: ANIMATIONS = %animations
@onready var player: Player = $".."
@onready var weapon_holder: BoneAttachment3D = %weaponHolder
@onready var body_bone: BoneAttachment3D = %body_bone

var is_holding_weapon : bool = false
var gun_state : String = "Idle" #Idle / Adsing
var weapon_type : String = "AR" #AR / SMG

func _process(delta: float) -> void:
	if(!player.is_multiplayer_authority()):
		return
	
	if GlobalScript.shooting or GlobalScript.adsON:
		body_bone.override_pose = true
	else:
		body_bone.override_pose = false
		
	
	is_holding_weapon = weapon_holder.get_child_count() > 0
	
	if is_holding_weapon:
		weapon_type = weapon_holder.get_child(0).get_child(0).name

	if GlobalScript.adsON or GlobalScript.shooting:
		gun_state = "Adsing"
	else:
		gun_state = "Idle"

	character_animations()
	send_player_info()
	
func send_player_info():
	rpc_id(1,"player_is_on_floor", player.is_on_floor())
	rpc_id(1,"player_velocity",player.velocity)
	rpc_id(1,"receive_player_inputs",GlobalScript.adsON,GlobalScript.shooting)
	rpc_id(1,"weapon_state_animation",is_holding_weapon,weapon_type,gun_state)

func character_animations():
	var new_animation = ""
	
	if not player.is_on_floor():
		new_animation = "float_rifle"
	elif player.velocity.length() > 0:
		new_animation = "run_rifle"
	else:
		if gun_state == "Adsing":
			new_animation = "idle_ads"
		else:
			new_animation = "rifle_idle"
			
	rpc_id(1,"player_character_animation",new_animation)

func play_animation(animation: String):
	match animation:
		"rifle_idle": rifle_idle(true)
		"idle_ads": idle_ads(true)
		"run_rifle": run_rifle(true)
		"backward_rifle": backward_rifle(true)
		"float_rifle": float_rifle(true)

func rifle_idle(value: bool): animation.rifle_idle(true, is_holding_weapon)
func idle_ads(value: bool): animation.idle_ads(true, is_holding_weapon)
func run_rifle(value: bool): animation.run_rifle(true, is_holding_weapon, weapon_type, gun_state, -1)
func backward_rifle(value: bool): animation.run_rifle(true, is_holding_weapon, weapon_type, gun_state,1)
func float_rifle(value: bool): animation.float_rifle(true, is_holding_weapon, weapon_type, gun_state)

@rpc("any_peer")
func player_character_animation(new_animation : String):
	pass

@rpc("any_peer")
func recieve_character_animation(new_animation: String):
	play_animation(new_animation)

@rpc("any_peer")
func weapon_state_animation(isholding:bool, weaponType : String, gunState:String):
	pass

@rpc("any_peer")
func recieve_weapon_state_animation(isholding:bool, weaponType : String, gunState:String):
	is_holding_weapon = isholding
	weapon_type = weaponType
	gun_state = gunState

@rpc("any_peer")
func player_is_on_floor(is_on_floor:bool):
	pass

@rpc("any_peer")
func player_velocity(_velocity: float):
	pass

@rpc("any_peer")
func receive_player_inputs(adsON:bool,shooting:bool):
	pass
