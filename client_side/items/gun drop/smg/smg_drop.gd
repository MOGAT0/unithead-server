extends RigidBody3D
class_name SMG_DROP

@export var weaon_icon = preload("res://assets/others/weapon icons/smg_icon.png")

@export var weapon_scene = preload("res://assets/weapons/smg/smg.tscn")

@onready var display: CanvasLayer = %display
@onready var icon: TextureRect = %icon
@onready var weapon_label: Label = %weapon_label

@export var mag : int
@export var ammo : int

func _ready() -> void:
	display.hide()
	icon.texture = weaon_icon
	weapon_label.text = "[F]"
	#print(mag," : ", ammo)
	
func _on_player_detector_body_entered(body: Node3D) -> void:
	if body is Player and body.get_multiplayer_authority() == multiplayer.get_unique_id():
		display.show()

func _on_player_detector_body_exited(body: Node3D) -> void:
	if body is Player and body.get_multiplayer_authority() == multiplayer.get_unique_id():
		display.hide()


func _on_f_pressed() -> void:
	Input.action_press("pick_up")
