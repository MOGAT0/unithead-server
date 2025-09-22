#client
extends Control

@onready var domain_field: LineEdit = %domain
@onready var port_field: LineEdit = %port

#main functions ------------------------------------------------------------------------------------

func _ready() -> void:
	weapon_ready_function()
	player_ready_function()
		
	for players in player_containers.get_children():
		players.queue_free()
	
	GlobalScript.is_customizing = true
	GlobalScript.game_end = false
	GlobalScript.winner_id = 0
	GlobalScript.player_color.clear()
	

func _process(delta: float) -> void:
	weapon_process_function(delta)
	player_process_function(delta)

#player --------------------------------------------------------------------------------------------

@onready var disconnected_panel: PanelContainer = %Disconnected_Panel
@onready var screen: CanvasLayer = %screen
@onready var player_containers: Node3D = %player_containers
@onready var spawn_points: Node3D = %spawn_points
@onready var ign: LineEdit = %IGN

var peer = ENetMultiplayerPeer.new()
var PLAYER : PackedScene = preload("res://assets/character/robo/tscn/player.tscn")

var set_player_name : String = ""

var port : int = 1234
var ip : String = ""

func player_ready_function() -> void:
	pass

func player_process_function(_delta:float) -> void:
	pass
	
func _on_confirm_pressed() -> void:
	if multiplayer.has_multiplayer_peer():
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null

	
	if domain_field.text == "" and port_field.text == "":
		print("No IP or Port")
		%log.text = "No IP or Port"
		return
	
	ip = domain_field.text
	port = port_field.text.to_int()

	var res = peer.create_client(ip,port)
	if(res != OK):
		print("Error Connecting to server")
		port_field.text = ""
		domain_field.text = ""
		%log.text = "Error Connecting to server"
		return

	multiplayer.multiplayer_peer = peer
	
	multiplayer.connected_to_server.connect(
		func():
			rpc_id(1,"register_player",str(ign.text))
			screen.hide()
			disconnected_panel.hide()
	)
	
	multiplayer.server_disconnected.connect(
		func():
			disconnected_panel.show()
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			
			await get_tree().create_timer(2).timeout
			
			screen.show()
			for pl in player_containers.get_children():
				pl.queue_free()
	)

func add_player_character(pID):
	if player_containers.has_node("Player_%d" % pID):
		return
	
	var player_character = PLAYER.instantiate()
	player_character.set_multiplayer_authority(pID)
	player_character.position = spawn_points.get_children().pick_random().global_position
	player_character.name = "Player_%d" % pID
	player_containers.add_child(player_character)

@rpc
func add_new_player_character(id):
	add_player_character(id)

@rpc
func add_previous_player(peer_ids):
	for id in peer_ids:
		add_player_character(id)

@rpc("any_peer")
func register_player(player_name:String):
	pass

@rpc("any_peer")
func update_player_name(player_name:String):
	set_player_name = player_name
	
@rpc("any_peer")
func disconnect_player(player_ID : int):
	for _player in player_containers.get_children():
		if _player.get_multiplayer_authority() == player_ID:
			_player.queue_free()

#weapons -------------------------------------------------------------------------------------------

@onready var drop_container: Node3D = %drop_container
@onready var weapon_spawn_point: Node3D = %weapon_spawn_point

@export var smg_drop: PackedScene = preload("res://items/gun drop/smg/smg_drop.tscn")
@export var ar_drop: PackedScene = preload("res://items/gun drop/ar/ar_drop.tscn")

@onready var shop_container: Node3D = %shop_container

func weapon_ready_function() -> void:
	rpc_id(1, "spawn_previous_weapon", GlobalScript.current_items)
	for child in shop_container.get_children():
		if child.has_signal("done_purchase") and not child.done_purchase.is_connected(Callable(self, "_on_done_purchase").bind(child)):
			child.done_purchase.connect(Callable(self, "_on_done_purchase").bind(child))


func weapon_process_function(_delta: float) -> void:
	pass

func _on_done_purchase(purchased_id: int, player_id: int, shop_ref: Node):
	rpc_id(1,"buy_weapon", purchased_id, shop_ref.get_node("weapon_spawn").global_position, player_id)

	
#spawn shop items
func shop_weapon_spawner(location:Vector3,item_variant:int,weapon_id:int):
	match item_variant:
		GlobalScript.smg_id:
			shop_smg(location,item_variant,weapon_id)
		GlobalScript.ar_id:
			shop_ar(location,item_variant,weapon_id)

func shop_smg(location:Vector3,item_variant:int,weapon_id:int):
	GlobalScript.current_items[weapon_id] = item_variant
	var smg = smg_drop.instantiate()
	smg.name = str(weapon_id)
	smg.set_multiplayer_authority(weapon_id)
	smg.rotation.x = -90
	smg.rotation.z = 0
	smg.global_position = location
	drop_container.add_child(smg)

func shop_ar(location:Vector3,item_variant:int,weapon_id:int):
	GlobalScript.current_items[weapon_id] = item_variant
	var ar = ar_drop.instantiate()
	ar.name = str(weapon_id)
	ar.set_multiplayer_authority(weapon_id)
	ar.rotation.x = -90
	ar.rotation.z = 0
	ar.global_position = location
	drop_container.add_child(ar)

@rpc("any_peer")
func buy_weapon(weapon_variant:int, location:Vector3, player_id:int):
	pass

@rpc("any_peer")
func spawn_bought_weapom(location:Vector3,item_variant:int,weapon_id:int):
	shop_weapon_spawner(location,item_variant,weapon_id)
	
@rpc("any_peer")
func update_player_shield():
	GlobalScript.SHIELD = 50

# Spawn weapon
func spawn_smg_drop(weapon_id: int, item_variant: int):
	GlobalScript.current_items[weapon_id] = item_variant
	var smg = smg_drop.instantiate()
	smg.name = str(weapon_id)
	smg.set_multiplayer_authority(weapon_id)
	smg.rotation.x = -90
	smg.rotation.z = 0
	smg.position = weapon_spawn_point.get_children()[0].global_position
	drop_container.add_child(smg)

func spawn_ar_drop(weapon_id: int, item_variant: int):
	GlobalScript.current_items[weapon_id] = item_variant
	var ar = ar_drop.instantiate()
	ar.name = str(weapon_id)
	ar.set_multiplayer_authority(weapon_id)
	ar.rotation.x = -90
	ar.rotation.z = 0
	ar.position = weapon_spawn_point.get_children()[1].global_position
	drop_container.add_child(ar)

func weapon_spawner(weapon_id: int, item_variant: int):
	match item_variant:
		GlobalScript.smg_id:
			spawn_smg_drop(weapon_id, item_variant)
		GlobalScript.ar_id:
			spawn_ar_drop(weapon_id, item_variant)

# Despawn weapon
func despawn_smg_drop(weapon_id: int, item_variant: int):
	for weapon in drop_container.get_children():
		if weapon.name == str(weapon_id):
			weapon.queue_free()

func despawn_ar_drop(weapon_id: int, item_variant: int):
	for weapon in drop_container.get_children():
		if weapon.name == str(weapon_id):
			weapon.queue_free()

func weapon_despawner(weapon_id: int, item_variant: int):
	match item_variant:
		GlobalScript.smg_id:
			despawn_smg_drop(weapon_id, item_variant)
		GlobalScript.ar_id:
			despawn_ar_drop(weapon_id, item_variant)




@rpc
func spawn_weapon_in_world(weapon_id: int, item_variant: int):
	weapon_spawner(weapon_id, item_variant)
	#print("Client spawned weapon:", weapon_id, item_variant)

@rpc
func spawn_previous_weapon(current_item_ids: Dictionary):
	GlobalScript.current_items = current_item_ids
	#print("Client restoring previous weapons:", current_item_ids)
	for weapon_id in current_item_ids:
		weapon_spawner(weapon_id, current_item_ids[weapon_id])

@rpc
func update_current_items(current_items: Dictionary):
	GlobalScript.current_items = current_items

@rpc
func delete_weapon_in_world(weapon_id: int, item_variant: int):
	weapon_despawner(weapon_id, item_variant)
	rpc_id(1, "update_current_items", GlobalScript.current_items)
