#server
extends Control

@onready var port_field: LineEdit = %port
@onready var max_player_field: SpinBox = %max_player
@onready var max_kills_field: SpinBox = %max_kills
@onready var server_container: VBoxContainer = %server_container

#main functions ------------------------------------------------------------------------------------

func _ready() -> void:
	weapon_ready_function()
	player_ready_function()
	#start_server()

func _process(delta: float) -> void:
	weapon_process_function(delta)
	player_process_function(delta)

#player --------------------------------------------------------------------------------------------

@onready var player_containers: VBoxContainer = %player_containers


var PLAYER : PackedScene = preload("res://entities/player/player.tscn")
var set_player_name : String = ""

var port : int = 1234
var ip : String = ""
var max_player : int = 10


var peer_ids = []

func player_ready_function() -> void:
	pass

func player_process_function(_delta:float) -> void:
	pass

func reload_server():
	print("Restarting Server...")
	stop_server()
	await get_tree().create_timer(0.5).timeout
	start_server()
	print("Server Restarted")
	
func _on_confirm_pressed() -> void:
	start_server()
	#pass

func start_server():
	var peer = ENetMultiplayerPeer.new()
	port = port_field.text.to_int()
	max_player = 10 if max_player_field.value <= 0 else max_player_field.value
	GlobalScript.winning_score = 10 if max_kills_field.value <= 0 else max_kills_field.value
	
	GlobalScript.game_finished = false

	var err = peer.create_server(port,max_player)
	
	if(err != OK):
		print("error host")
		var label = Label.new()
		label.text = "Error host"
		server_container.add_child(label)
		return
	
	var ip_list = IP.get_local_addresses()
	print(ip_list)
	var current_ip : String = ""
	for ip in ip_list:
		if ip.begins_with("192."):
			current_ip += (ip + "\n")
			
	var label = Label.new()
	label.text = "IP:\n%s\nPort: %d" % [current_ip,port]
	server_container.add_child(label)
	
	
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(
		func(player_ID):
			rpc("add_new_player_character",player_ID)
			rpc_id(player_ID,'add_previous_player',peer_ids)
			add_player_character(player_ID)
			_on_player_connected(player_ID)
	)
	
	multiplayer.peer_disconnected.connect(
		func player_disconnect(pID):
			print("Disconnected: Player_%d" % pID)
			for _player in player_containers.get_children():
				if _player.name == "Player_%d" % pID:
					_player.queue_free()
					peer_ids.erase(pID)
					rpc("disconnect_player", pID)
			
			
			for player_id in GlobalScript.player_scores:
				if player_id == pID:
					GlobalScript.player_scores.erase(pID)
					
			for player_id in GlobalScript.player_color:
				if player_id == pID:
					GlobalScript.player_color.erase(pID)
					
			for player_id in GlobalScript.player_deaths:
				if player_id == pID:
					GlobalScript.player_deaths.erase(pID)
			
			for player_id in GlobalScript.player_name:
				if player_id == pID:
					GlobalScript.player_name.erase(pID)
	)

func stop_server():
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	
	for players in player_containers.get_children():
		players.queue_free()
	for weapons in drop_container.get_children():
		weapons.queue_free()
	for servers in server_container.get_children():
		servers.queue_free()
	
	peer_ids.clear()
	GlobalScript.current_items.clear()
	GlobalScript.player_color.clear()
	GlobalScript.player_deaths.clear()
	GlobalScript.player_scores.clear()
	GlobalScript.player_name.clear()
	
func add_player_character(pID):
	peer_ids.append(pID)
	var player_character = PLAYER.instantiate()
	player_character.set_multiplayer_authority(pID)
		
	player_character.name = "Player_%d" % pID
	
	player_containers.add_child(player_character)

@rpc("call_remote")
func add_new_player_character(id):
	pass

@rpc("call_remote")
func add_previous_player(peer_ids):
	pass

@rpc("any_peer")
func register_player(player_name:String):
	set_player_name = player_name
	rpc_id(multiplayer.get_remote_sender_id(),"update_player_name",player_name)
	
@rpc("any_peer")
func update_player_name(player_name:String):
	pass

@rpc("any_peer")
func disconnect_player(player_ID : int):
	pass
#weapons -------------------------------------------------------------------------------------------

@onready var drop_container: VBoxContainer = %drop_container

@export var smg_drop: PackedScene = preload("res://entities/pickable weapon/smg_drop.tscn")
@export var ar_drop: PackedScene = preload("res://entities/pickable weapon/ar_drop.tscn")

var ar_spawn_id
var smg_spawn_id

func weapon_ready_function() -> void:
	pass

func weapon_process_function(_delta: float) -> void:
	pass

func _on_spawn_gun_pressed() -> void:
	spawn_gun()
	
func spawn_gun():
	ar_spawn_id = await GlobalScript.item_unique_id()
	smg_spawn_id = await GlobalScript.item_unique_id()
	
	weapon_spawner(ar_spawn_id, GlobalScript.ar_id)
	rpc("spawn_weapon_in_world", ar_spawn_id, GlobalScript.ar_id)

	weapon_spawner(smg_spawn_id, GlobalScript.smg_id)
	rpc("spawn_weapon_in_world", smg_spawn_id, GlobalScript.smg_id)

func _on_player_connected(id: int):
	rpc_id(id, "spawn_previous_weapon", GlobalScript.current_items)

func weapon_spawner(weapon_id: int, item_variant: int):
	match item_variant:
		GlobalScript.smg_id:
			spawn_smg_drop(weapon_id, item_variant)
		GlobalScript.ar_id:
			spawn_ar_drop(weapon_id, item_variant)

func spawn_smg_drop(weapon_id: int, item_variant: int):
	GlobalScript.current_items[weapon_id] = item_variant
	var smg = smg_drop.instantiate()
	smg.name = str(weapon_id)
	smg.set_multiplayer_authority(weapon_id)
	drop_container.add_child(smg)

func spawn_ar_drop(weapon_id: int, item_variant: int):
	GlobalScript.current_items[weapon_id] = item_variant
	var ar = ar_drop.instantiate()
	ar.name = str(weapon_id)
	ar.set_multiplayer_authority(weapon_id)
	drop_container.add_child(ar)

func weapon_despawner(weapon_id: int, item_variant: int):
	match item_variant:
		GlobalScript.smg_id:
			despawn_smg_drop(weapon_id, item_variant)
		GlobalScript.ar_id:
			despawn_ar_drop(weapon_id, item_variant)

func despawn_smg_drop(weapon_id: int, item_variant: int):
	for weapon in drop_container.get_children():
		if weapon.name == str(weapon_id):
			weapon.queue_free()

func despawn_ar_drop(weapon_id: int, item_variant: int):
	for weapon in drop_container.get_children():
		if weapon.name == str(weapon_id):
			weapon.queue_free()

@rpc("any_peer")
func buy_weapon(item_variant:int, location:Vector3,player_id:int):
	var weapon_id = await GlobalScript.item_unique_id()
	if item_variant == GlobalScript.shield_id:
		rpc_id(player_id,"update_player_shield")
	else:
		weapon_spawner(weapon_id, item_variant)
		rpc("spawn_bought_weapom",location,item_variant,weapon_id)

@rpc("any_peer")
func spawn_bought_weapom(location:Vector3,item_variant:int,weapon_id:int):
	pass

@rpc("any_peer")
func update_player_shield():
	pass

@rpc("any_peer")
func update_current_items(current_items: Dictionary):
	GlobalScript.current_items = current_items
	for gun_id in current_items:
		rpc("delete_weapon_in_world", gun_id, current_items[gun_id])
		weapon_despawner(gun_id, current_items[gun_id])

@rpc("any_peer")
func spawn_weapon_in_world(weapon_id: int, item_variant: int):
	#print("Server received spawn request:", weapon_id, item_variant)
	weapon_spawner(weapon_id, item_variant)

@rpc("any_peer")
func spawn_previous_weapon(current_item_ids: Dictionary):
	GlobalScript.current_items = current_item_ids
	#print("Server restoring weapons:", current_item_ids)
	for weapon_id in current_item_ids:
		weapon_spawner(weapon_id, current_item_ids[weapon_id])

@rpc("any_peer")
func delete_weapon_in_world(weapon_id: int, item_variant: int):
	#print("Server deleting weapon:", weapon_id)
	weapon_despawner(weapon_id, item_variant)
	GlobalScript.current_items.erase(weapon_id)
	rpc("update_current_items", GlobalScript.current_items)

func _on_reload_pressed() -> void:
	reload_server()
