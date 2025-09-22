extends Node
#
#var player_character_in_floor : bool = true
#var player_character_velocity : int = 0
#@onready var weapon_holder: Node = %weaponHolder
#
#var last_animation = ""
#
#func _process(delta: float) -> void:
#
	#var new_animation = ""
	#if !player_character_in_floor:
		#rpc_id(get_multiplayer_authority(),"player_in_floor",player_character_in_floor)
		#new_animation = "floating"
		#rpc("play_character_animation","floating")
	#elif GlobalScript.player_vel != 0:
		#rpc_id(get_multiplayer_authority(),"player_velocity",player_character_velocity)
		#if GlobalScript.shooting or GlobalScript.adsON:
			#if GlobalScript.key_press == "s":
				#new_animation = "backward"
				#rpc("play_character_animation","backward")
			#elif GlobalScript.key_press == "w":
				#new_animation = "run"
				#rpc("play_character_animation","run")
			#else:
				#new_animation = "run"
				#rpc("play_character_animation","run")
		#else:
			#new_animation = "run"
			#rpc("play_character_animation","run")
	#else:
		#new_animation = "idle_ads" if (GlobalScript.adsON or GlobalScript.shooting) and weapon_holder.get_child_count() > 0 else "idle"
		#rpc("play_character_animation","idle_ads" if (GlobalScript.adsON or GlobalScript.shooting) and GlobalScript.weapon_hold_count > 0 else "idle")
		#
	##play_animation(new_animation)
	#rpc('play_character_animation',new_animation)
	#last_animation = new_animation
	#
#
#
#
#@rpc("any_peer")
#func play_character_animation(animation_name : String):
	#rpc("play_character_animation", animation_name)
#
#@rpc("any_peer")
#func player_key_press(key_press: String):
	#GlobalScript.key_press = key_press
#
#@rpc("any_peer")
#func player_in_floor(state: bool = true):
	#player_character_in_floor = state
#
#@rpc("any_peer")
#func player_velocity(player_vel : int):
	#player_character_velocity = player_vel
	#GlobalScript.player_vel = player_vel
#
#@rpc("any_peer")
#func player_set_ads(state: bool):
	#GlobalScript.adsON = state
#
#@rpc("any_peer")
#func player_set_shooting(state: bool):
	#GlobalScript.shooting = state
