extends Node3D

@onready var defeat_tag: Panel = %defeat_tag
@onready var victory_tag: Panel = %victory_tag
@onready var score_board: VBoxContainer = %scores_holder
@onready var player_name: Label3D = %player_name
@onready var returnbtn: Button = %returnbtn

var score_panel : PackedScene = preload("res://scenes/score boards/scores_panel.tscn")

@onready var meshes: Array[MeshInstance3D] =[
	%Cube, %Cube_001, %Cube_003, %Cube_004, %Cube_007, %Cube_008, %Cube_009, %Cube_011, %Retopo_Cube_002, %Retopo_Cube_006
]

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	apply_player_customization()
	returnbtn.hide()
	
func _process(delta: float) -> void:
	var max_score = 0
	
	for i in score_board.get_children():
		i.queue_free()
	
	if GlobalScript.player_scores:
		for new_max in GlobalScript.player_scores.values():
			if new_max > max_score:
				max_score = new_max

		var my_id = GlobalScript.player_info_id
		if my_id == GlobalScript.winner_id:
			victory_tag.visible = true
			defeat_tag.visible = false
		else:
			defeat_tag.visible = true
			victory_tag.visible = false
	
	if GlobalScript.player_name:
		var header = score_panel.instantiate()
		var separator : VSplitContainer = VSplitContainer.new()
		separator.custom_minimum_size.y = 50
		
		player_name.text = GlobalScript.player_name.get(GlobalScript.player_info_id,"")
		
		score_board.add_child(header)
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

func apply_player_customization():
	for mesh in meshes:
		if mesh.mesh and mesh.mesh.get_surface_count() > 0:
			var og_mesh := mesh.mesh.surface_get_material(0)
			
			if og_mesh is StandardMaterial3D:
				var new_mat := og_mesh.duplicate() as StandardMaterial3D
				for cl in GlobalScript.player_color:
					if cl == get_parent().get_multiplayer_authority():
						new_mat.albedo_color = GlobalScript.player_color[get_parent().get_multiplayer_authority()]
				mesh.set_surface_override_material(0,new_mat)

func _on_returnbtn_pressed() -> void:
	GlobalScript.player_color.clear()
	GlobalScript.player_name.clear()
	GlobalScript.player_scores.clear()
	GlobalScript.player_deaths.clear()
	GlobalScript.game_end = false
	get_tree().change_scene_to_file("res://scenes/home/home.tscn")
	
func _on_timer_to_return_timeout() -> void:
	returnbtn.show()
