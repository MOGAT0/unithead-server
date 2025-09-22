extends Control


@onready var loading: TextureRect = %loading
@onready var ammo: TextureRect = %ammo

var rotation_speed : float = 400

func _process(delta: float) -> void:
	loading.rotation_degrees += rotation_speed * delta
