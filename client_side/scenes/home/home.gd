extends Control

var multiplayer_scene = preload("res://scenes/main/main.tscn")
@onready var windows: VBoxContainer = %windows
@onready var mobile: VBoxContainer = %mobile

func _on_solo_pressed() -> void:
	pass # Replace with function body.
	
func _on_play_pressed() -> void:
	get_tree().change_scene_to_packed(multiplayer_scene)

func _on_exit_pressed() -> void:
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()
