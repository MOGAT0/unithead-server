extends CanvasLayer

@onready var color_picker: ColorPickerButton = %colorPicker #pick color here
@export var material_base_color : StandardMaterial3D #my material
@onready var ign: LineEdit = %IGN
@onready var save: Button = %save

func _ready() -> void:
	color_picker.color_changed.connect(_on_change_color)
	
func _on_change_color(color:Color):
	apply_color(color)
	rpc_id(1,"to_server_send",color,ign.text)

func apply_color(color:Color):
	material_base_color.albedo_color = color

@rpc("any_peer")
func to_server_send(color: Color, new_name:String):
	pass

@rpc("any_peer")
func to_client_send(player_colors : Dictionary, player_names: Dictionary):
	GlobalScript.player_color = player_colors
	GlobalScript.player_name = player_names
	

func _on_save_pressed() -> void:
	GlobalScript.is_customizing = false
	_on_change_color(color_picker.color)
	hide()
