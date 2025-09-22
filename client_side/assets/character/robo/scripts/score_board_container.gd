extends Control

@onready var score_board: VBoxContainer = %score_board
var score_panel = preload("res://scenes/score boards/scores_panel.tscn")

var score_board_opened : bool = false

func _ready() -> void:
	hide()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("leader_board"):
		score_board_opened = !score_board_opened
		if score_board_opened and GlobalScript.HP > 0:
			show()
			_update_score_board()
		else:
			hide()
	
func _update_score_board() -> void:
	for i in score_board.get_children():
		i.queue_free()
	
	#custom header style
	var header = score_panel.instantiate()
	score_board.add_child(header)
	var separator = VSplitContainer.new()
	separator["custom_minimum_size"] = Vector2(0,30)
	score_board.add_child(separator)
	
	
	for player_id in GlobalScript.player_name:
		var player_name = GlobalScript.player_name.get(player_id, "Unknown")
		var player_score = GlobalScript.player_scores.get(player_id, 0)
		var player_death = GlobalScript.player_deaths.get(player_id, 0)

		var panel_instance = score_panel.instantiate()
		var player_name_label = panel_instance.get_child(0).get_node("player_name")
		var kills_label = panel_instance.get_child(0).get_node("kills")
		var death_label = panel_instance.get_child(0).get_node("deaths")

		player_name_label.text = str(player_name)
		kills_label.text = str(player_score)
		death_label.text = str(player_death)

		score_board.add_child(panel_instance)


#test
func sort_dit_with_reference(reference:Dictionary, arryofDicts : Array) -> Array:
	var sorted_keys = reference.keys()
	sorted_keys.sort_custom(func(a,b):return reference[a] < reference[b])
	
	var sorted_dicts : Array = []
	for d in arryofDicts:
		var sorted_d = {}
		for k in sorted_keys:
			sorted_d[k] = d[k]
		sorted_dicts.append(sorted_d)

	return sorted_dicts
