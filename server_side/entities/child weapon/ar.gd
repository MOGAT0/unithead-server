extends Node

func _ready() -> void:
	name = str(get_multiplayer_authority())
	
@rpc("any_peer")
func to_server(value:bool):
	rpc("to_client",value)

@rpc("any_peer")
func to_client(value:bool):
	pass
