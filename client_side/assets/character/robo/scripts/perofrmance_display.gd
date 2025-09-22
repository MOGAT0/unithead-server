extends Control


@onready var fps: Label = %fps
@onready var ping: Label = %ping

func _process(delta: float) -> void:
	fps.text = "FPS: %d" % Engine.get_frames_per_second()
	ping.text = "PING: %d ms" % 1
	
func Multiplayer_Ping():
	if multiplayer.multiplayer_peer.has_method("get_packet_peer"):
		var ping = multiplayer.get_packet_peer().get_ping()
		return ping
	return 999
