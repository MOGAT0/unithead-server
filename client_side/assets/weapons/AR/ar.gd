extends Node
class_name ASSAULT

@onready var muzle_flash: GPUParticles3D = %muzle_flash
@onready var target_detector: RayCast3D = %target_detector
@onready var firing_cdfx: Timer = %firing_cdfx

@onready var firing_fx: AudioStreamPlayer3D = %firingFx
@onready var reload_fx: AudioStreamPlayer3D = %reloadFx
@onready var equip_drop_fx: AudioStreamPlayer3D = %"equip&dropFx"

@export var magazine : int = 30
@export var ammo : int = 30

@export var damage : int = 20
@export var fire_rate : float = 0.15

func _ready() -> void:
	name = str(get_multiplayer_authority())
	muzle_flash.emitting = false
	muzle_flash.lifetime = fire_rate

func _process(delta: float) -> void:
	if(!get_parent().owner.is_multiplayer_authority()):
		return
		
	if(Input.is_action_pressed("shoot") and !GlobalScript.isReloading and GlobalScript.ammo > 0 and GlobalScript.active_shop == null and !GlobalScript.is_settingActive):
		if firing_cdfx.is_stopped():
			firing_cdfx.start(fire_rate)
			firing_fx.play()
		
	if(Input.is_action_pressed("shoot") and !GlobalScript.isReloading and GlobalScript.ammo > 0 and GlobalScript.active_shop == null and !GlobalScript.is_settingActive):
		rpc_id(1,"to_server",true)
	else:
		rpc_id(1,"to_server",false)
	
@rpc("any_peer")
func to_server(value:bool):
	pass

@rpc("any_peer")
func to_client(value:bool):
	muzle_flash.emitting = value
