extends Control

@rpc("any_peer")
func to_server_send(color: Color, new_name:String):
	var sender_id : int = multiplayer.get_remote_sender_id()
	GlobalScript.player_color[sender_id] = color
	if new_name != "":
		GlobalScript.player_name[sender_id] = new_name
	else:
		GlobalScript.player_name[sender_id] = "Player_%d" % sender_id
	
	rpc("to_client_send",GlobalScript.player_color,GlobalScript.player_name)

@rpc("any_peer")
func to_client_send(player_colors : Dictionary, player_names: Dictionary):
	pass
