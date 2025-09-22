extends Button
class_name Player

var player_character_shooting : bool = false
var player_character_adsON : bool = false
var player_character_weapon_count : int = 0


func _ready() -> void:
	text = name

func _process(delta: float) -> void:
	if GlobalScript.player_name.has(get_multiplayer_authority()):
		text = "%s_%d" % [GlobalScript.player_name[get_multiplayer_authority()],get_multiplayer_authority()]
	
	
func _on_pressed() -> void:
	pass # kick player

@rpc("any_peer")
func player_adsON(adsON : bool = false):
	player_character_adsON = adsON
	GlobalScript.adsON = adsON

@rpc("any_peer")
func player_shooting(shooting : bool = false):
	player_character_shooting = shooting
	GlobalScript.shooting = shooting
	
@rpc("any_peer")
func player_weapon_count(weapon_cnt : int = 0):
	player_character_weapon_count = weapon_cnt
	GlobalScript.weapon_hold_count = weapon_cnt
