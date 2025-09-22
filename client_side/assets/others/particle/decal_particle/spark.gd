extends Node3D

@onready var debris: GPUParticles3D = %debris
@onready var fire: GPUParticles3D = %fire
@onready var smoke: GPUParticles3D = %smoke

func _ready() -> void:
	debris.emitting = true
	#fire.emitting = true
	smoke.emitting = true
	
func _process(delta: float) -> void:
	await get_tree().create_timer(3).timeout
	queue_free()
