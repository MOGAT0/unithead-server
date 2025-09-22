extends CanvasLayer

@onready var gameplay_cd: Timer = %gameplay_cd
@onready var timer_disp: Label = %timer_disp
@onready var player_containers: Node3D = %player_containers
@onready var drop_container: Node3D = %drop_container

var current_timer : String = "00:00"
var victory_scene = preload("res://scenes/victory scene/victory_scene.tscn")

func _ready() -> void:
	hide()
	

func _process(delta: float) -> void:
	if GlobalScript.player_name:
		timer_disp.text = current_timer
		#show()	
		
@rpc("any_peer")
func update_time_for_clients(new_current_timer:String):
	current_timer = new_current_timer

@rpc("any_peer")
func to_victory_scene(is_draw:bool, winner_id:int):
	GlobalScript.winner_id = winner_id
	GlobalScript.game_end = true

	if victory_scene and get_tree():
		
		#GlobalScript.player_color.clear()
		#GlobalScript.player_name.clear()
		#GlobalScript.player_scores.clear()
		#GlobalScript.player_deaths.clear()
		#GlobalScript.game_end = false
		
		
		get_tree().change_scene_to_packed(victory_scene)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		push_error("can't change scene")
