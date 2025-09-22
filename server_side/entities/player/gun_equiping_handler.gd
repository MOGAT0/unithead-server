extends Node

@onready var smg_drop_scene = preload("res://entities/pickable weapon/smg_drop.tscn")
@onready var ar_drop_scene = preload("res://entities/pickable weapon/ar_drop.tscn")

@onready var smg_scene = preload("res://entities/child weapon/smg.tscn")
@onready var ar_scene = preload("res://entities/child weapon/ar.tscn")

@onready var weapon_holder: Node = %weaponHolder

var drop_path : VBoxContainer = null

func _ready() -> void:
	drop_path = owner.get_parent().owner.get_node("weapon_container").get_child(0)

func add_to_holder(weapon_id : int ,weapon_variant : int) -> void:
	for weapon in drop_path.get_children():
		if weapon.get_multiplayer_authority() == weapon_id:
			weapon.queue_free()
			
	match weapon_variant:
		GlobalScript.ar_id:
			equip_ar(weapon_id)
		GlobalScript.smg_id:
			equip_smg(weapon_id)
	
func equip_ar(weapon_id : int) -> void:
	var ar = ar_scene.instantiate()
	ar.set_multiplayer_authority(weapon_id)
	weapon_holder.add_child(ar)

func equip_smg(weapon_id : int) -> void:
	var smg = smg_scene.instantiate()
	smg.set_multiplayer_authority(weapon_id)
	weapon_holder.add_child(smg)

func add_to_dropped_container(weapon_id : int ,weapon_variant : int) -> void:
	for weapon in weapon_holder.get_children():
		weapon.queue_free()
	match weapon_variant:
		GlobalScript.ar_id:
			drop_ar(weapon_id)
		GlobalScript.smg_id:
			drop_smg(weapon_id)
			
func drop_ar(weapon_id : int) -> void:
	var ar = ar_drop_scene.instantiate()
	ar.set_multiplayer_authority(weapon_id)
	drop_path.add_child(ar)

func drop_smg(weapon_id : int) -> void:
	var smg = smg_drop_scene.instantiate()
	smg.set_multiplayer_authority(weapon_id)
	drop_path.add_child(smg)

@rpc("any_peer")
func pick_up_weapon(weapon_id : int ,weapon_variant : int): #send signal sa server nga ma pickup
	var sender_id : int = multiplayer.get_remote_sender_id()
	rpc("equip_weapon",weapon_id,weapon_variant)
	add_to_holder(weapon_id,weapon_variant)
	GlobalScript.current_items.erase(weapon_id)
	rpc_id(multiplayer.get_remote_sender_id(),"update_player_ammo")
	
@rpc("any_peer")
func drop_weapon_request(weapon_id : int ,weapon_variant : int): #send signal sa server nga ma drop
	var sender_id : int = multiplayer.get_remote_sender_id()
	rpc("drop_weapon",weapon_id,weapon_variant)
	add_to_dropped_container(weapon_id,weapon_variant)
	GlobalScript.current_items[weapon_id] = weapon_variant

@rpc("any_peer")
func equip_weapon(weapon_id : int ,weapon_variant : int): #response sang server kung ano ang e equip nga weapon
	pass

@rpc("any_peer")
func update_player_ammo():
	pass

@rpc("any_peer")
func drop_weapon(weapon_id : int ,weapon_variant : int): #response sang server kung ano ang e drop nga weapon
	pass
