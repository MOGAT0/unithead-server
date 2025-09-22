extends Label

func _ready() -> void:
	text = str(get_multiplayer_authority())
