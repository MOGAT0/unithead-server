extends Node3D
class_name WEAPONSHOP

signal done_purchase(purchased_id,player_id)

@onready var screen: CanvasLayer = %screen
@export var purchased_spawn_point : NodePath
@onready var beam: MeshInstance3D = %beam
@onready var buydisp: Label3D = %buydisp

@onready var items : Array[Button] = [
	%buy_smg, %buy_ar, %buy_shield
]

var items_id = {
	"buy_smg":GlobalScript.smg_id,
	"buy_ar":GlobalScript.ar_id,
	"buy_shield":GlobalScript.shield_id,
}

var player_detected: bool = false
var showing_screen:bool = false
var detected_player : Player = null

func _ready() -> void:
	screen.hide()
	buydisp.hide()
	
func _process(delta: float) -> void:
	beam.rotation.y += delta
	if player_detected and Input.is_action_just_pressed("buy"):
		showing_screen = !showing_screen
		
	if showing_screen:
		screen.show()
		buydisp.hide()
		GlobalScript.active_shop = self
	else:
		if GlobalScript.active_shop == self:
			screen.hide()
			GlobalScript.active_shop = null


func _on_detect_player_body_entered(body: Node3D) -> void:
	if body is Player and body.get_multiplayer_authority() == multiplayer.get_unique_id():
		buydisp.show()
		player_detected = true
		detected_player = body

func _on_detect_player_body_exited(body: Node3D) -> void:
	if body is Player and body.get_multiplayer_authority() == multiplayer.get_unique_id():
		screen.hide()
		buydisp.hide()
		player_detected = false
		showing_screen = false
		detected_player = null

func _on_pruchase_pressed() -> void:
	showing_screen = !showing_screen
	for i in items:
		if i.button_pressed:
			for item_name in items_id:
				if i.name == item_name:
					if detected_player:
						emit_signal("done_purchase",items_id[item_name], detected_player.get_multiplayer_authority())
