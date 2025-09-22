extends Node


#setting (save ni sunod sa file)
var normal_scope : float = 20.0
var sniper : float = 5.0

#player actions
var adsON : bool = false
var shooting : bool = false
var notMoving : bool = false
var key_press : String = ""
var player_vel : Vector3 = Vector3.ZERO
var player_is_on_floor : bool = false

#weapon variant
var smg_id : int = 53447
var ar_id : int = 4152
var shield_id : int = 48327

#ang gina uyatan sang mga players
var player_holding : Dictionary = {}
var player_color : Dictionary = {}
var player_name : Dictionary = {}
var player_scores : Dictionary = {}
var player_deaths : Dictionary = {}
var winning_score : int = 2
var game_finished : bool = false
var current_items : Dictionary = {}

#items info
#var next_id: int = 1
#var items :Dictionary = {}
#var weapon_hold_count : int = 0

#generator sang unique ID
func item_unique_id() -> int:
	await get_tree().create_timer(0.1).timeout
	var session_id := str(Time.get_ticks_msec()) + str(randi() % 9)
	var now = Time.get_datetime_dict_from_system()
	
	var timestamp := "%02d%02d%02d%02d%02d%02d" % [
		now["month"], now["day"], now["year"] % 100,
		now["hour"], now["minute"], now["second"]
	]
	var result_string = "%s%s" % [timestamp, session_id]
	
	var res = result_string.hash()
	var final_result = abs(res) % 2_000_000_000
	
	return final_result
	
	
#timer
var gameplay_timer : float = 0.0
var comence_play : bool = false
var is_game_complete : bool = false
var elapse : float = 0.0

func game_timer(delta:float,max_time:int) -> Dictionary:
	var current_minutes = 0.0
	var current_seconds = 0.0
	if comence_play and not is_game_complete:
		elapse += delta
		current_minutes = int(elapse / 60)
		current_seconds = int(elapse) % 60
		if elapse >= max_time * 60:
			comence_play = false
			is_game_complete = true
		return {"minutes":current_minutes,"seconds":current_seconds}
	return {"minutes":current_minutes,"seconds":current_seconds}
	
func get_elapse() -> float:
	return elapse

func update_elapse(new_elapse:float):
	elapse = new_elapse
