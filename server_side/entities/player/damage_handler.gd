extends Node

@rpc("any_peer")
func send_damage(hit_player:int,damage:int):
	rpc_id(hit_player,"received_damage",hit_player,damage)
	var sender_id = multiplayer.get_remote_sender_id()
	rpc_id(sender_id,"hit_feedback")

@rpc("any_peer")
func hit_feedback():
	pass

@rpc("any_peer")
func received_damage(damage:int):
	pass

@rpc("any_peer")
func notify_server_death():
	rpc("trigger_death")
	
@rpc("any_peer")
func trigger_death():
	pass

#this rpc function was called multiple times -------------------------------------------------------------------------------------------------
@rpc("any_peer")
func send_broadcast_to_server(hit_player:int,killer:int):
	GlobalScript.player_scores[killer] = GlobalScript.player_scores[killer] + 1 if GlobalScript.player_scores.has(killer) else 1
	GlobalScript.player_deaths[hit_player] = GlobalScript.player_deaths[hit_player] + 1 if GlobalScript.player_deaths.has(hit_player) else 1
	rpc("send_broadcast_to_client",hit_player,killer,GlobalScript.player_scores, GlobalScript.player_deaths)
	
	#print(GlobalScript.player_name[hit_player], " was killed by ",GlobalScript.player_name[killer])

@rpc("any_peer")
func send_broadcast_to_client(hit_player:int,killer:int,player_scores: Dictionary, player_deaths : Dictionary):
	pass
	
@rpc("any_peer")
func to_server_decal(decal_position : Vector3):
	rpc("to_client_decal",decal_position)

@rpc("any_peer")
func to_client_decal(decal_position : Vector3):
	pass
