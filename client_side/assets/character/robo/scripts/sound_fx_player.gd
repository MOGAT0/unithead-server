extends Node3D

var player : Player
@onready var step_sound_fx: AudioStreamPlayer3D = $step_soundFX
@onready var step_timer: Timer = %step_timer
@onready var reload_Fx: AudioStreamPlayer3D = %reload
@onready var jetpack_fx: AudioStreamPlayer3D = %jetpackFx

signal playReloadFx
signal playJetpackFx

func _ready() -> void:
	player = get_parent()
	playReloadFx.connect(play_reloadFX)
	playJetpackFx.connect(play_jetpackFx)

func _process(delta: float) -> void:
	if player.velocity != Vector3.ZERO and player.is_on_floor():
		if step_timer.is_stopped():
			step_timer.start(0.38)
			step_sound_fx.play()

func play_reloadFX():
	reload_Fx.play()

func play_jetpackFx():
	jetpack_fx.play()
