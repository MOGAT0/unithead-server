extends Control

var current_timer:String

var commenced : bool = false

var is_draw: bool = false
var winner_id : int = 0
var max_score : int = 0

func reset_game_state():
	is_draw = false
	winner_id = 0
	max_score = 0
	commenced = false
	current_timer = ""
	GlobalScript.comence_play = false
	GlobalScript.game_finished = false
	GlobalScript.player_scores.clear()


func _process(delta: float) -> void:
	if GlobalScript.player_name and not GlobalScript.comence_play:
		GlobalScript.comence_play = true

	if not GlobalScript.game_finished and GlobalScript.player_scores:
		for ids in GlobalScript.player_scores:
			if GlobalScript.player_scores[ids] >= GlobalScript.winning_score:
				if GlobalScript.player_scores[ids] > max_score:
					max_score = GlobalScript.player_scores[ids]
					winner_id = ids

				GlobalScript.game_finished = true
				await get_tree().create_timer(1).timeout
				rpc("to_victory_scene", is_draw, winner_id)

				await get_tree().create_timer(2).timeout
				if get_tree():
					await get_tree().create_timer(2).timeout
					var main_scene = get_tree().get_root().get_node("main") # or whatever your server node is
					main_scene.reload_server()
					reset_game_state()
	
	rpc("update_time_for_clients", current_timer)

@rpc("any_peer")
func update_time_for_clients(current_timer:String):
	pass

@rpc("any_peer")
func to_victory_scene(is_draw:bool, winner_id:int):
	pass




#extends Control
#
#@onready var max_kills: SpinBox = %max_kills
#var current_timer:String
#
#var commenced : bool = false
#
#var is_draw: bool = false
#var winner_id : int = 0
#var max_score : int = 0
#
#func _process(delta: float) -> void:
	#GlobalScript.winning_score = max_kills.value
	#
	#if GlobalScript.player_name and not GlobalScript.comence_play:
		#GlobalScript.comence_play = true
	#
	#if GlobalScript.player_scores: #game ends
		#for ids in GlobalScript.player_scores:
			#if GlobalScript.player_scores[ids] >= GlobalScript.winning_score:
				#if GlobalScript.player_scores[ids] > max_score:
					#max_score = GlobalScript.player_scores[ids]
					#winner_id = ids
				#await get_tree().create_timer(1).timeout
				#rpc("to_victory_scene",is_draw,winner_id)
					#
				#if get_tree():
					#await get_tree().create_timer(2).timeout
					#var main_scene = get_tree().get_root().get_node("main") # or whatever your server node is
					#main_scene.reload_server() # call your server reset
#
		#
	#rpc("update_time_for_clients",current_timer)
#
#
#
#@rpc("any_peer")
#func update_time_for_clients(current_timer:String):
	#pass
#
#@rpc("any_peer")
#func to_victory_scene(is_draw:bool, winner_id:int):
	#pass
