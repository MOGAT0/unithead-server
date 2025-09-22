extends Node3D

@onready var smg_drop_scene = preload("res://items/gun drop/smg/smg_drop.tscn")
@onready var ar_drop_scene = preload("res://items/gun drop/ar/ar_drop.tscn")

@onready var smg_scene = preload("res://assets/weapons/smg/smg.tscn")
@onready var ar_scene = preload("res://assets/weapons/AR/ar.tscn")

@onready var weapon_holder: BoneAttachment3D = %weaponHolder

var equiped_weapon : Dictionary = {}
var detected_weapon : Dictionary = {}
var drop_path : Node3D = null

func _ready() -> void:
	drop_path = owner.get_parent().owner.get_node("weapon_container").get_child(0)

func _process(delta: float) -> void:
	if !get_parent().is_multiplayer_authority():
		return
	
	if(Input.is_action_just_pressed("pick_up") and not Input.is_action_pressed("shoot")):
		if equiped_weapon: #e drop danay
			var drop_id : int = equiped_weapon.keys()[0]
			var drop_variant : int = equiped_weapon[drop_id]
			rpc_id(1,"drop_weapon_request",drop_id,drop_variant)
		
		if !detected_weapon:
			print("No detected weapon")
			return
		#pick up
		var detected_id : int = detected_weapon.keys()[0]
		var detected_variant : int = detected_weapon[detected_id]
		rpc_id(1,"pick_up_weapon", detected_id, detected_variant)

func weapon_equiper(weapon_id : int ,weapon_variant : int) -> void:
	for weapon in drop_path.get_children():
		if weapon.get_multiplayer_authority() == weapon_id:
			#print(weapon.ammo," : ",weapon.mag)
			GlobalScript.ammo = weapon.ammo
			GlobalScript.magazine = weapon.mag
			weapon.queue_free()
			
	match weapon_variant:
		GlobalScript.smg_id:
			equip_smg(weapon_id)
		GlobalScript.ar_id:
			equip_ar(weapon_id)
	GlobalScript.current_items.erase(weapon_id)

func equip_smg(weapon_id : int):
	var smg = smg_scene.instantiate()
	smg.set_multiplayer_authority(weapon_id)
	weapon_holder.add_child(smg)
	
func equip_ar(weapon_id : int):
	var ar = ar_scene.instantiate()
	ar.set_multiplayer_authority(weapon_id)
	weapon_holder.add_child(ar)

func weapon_dropper(weapon_id : int ,weapon_variant : int):
	for weapon in weapon_holder.get_children():
		weapon.queue_free()
		
	if !drop_path:
		print("Can't Drop, Path doesn't exist")
		return
		
	match weapon_variant:
		GlobalScript.smg_id:
			drop_smg(weapon_id)
		GlobalScript.ar_id:
			drop_ar(weapon_id)
	GlobalScript.current_items[weapon_id] = weapon_variant

func drop_smg(weapon_id : int):
	var smg_dropper := smg_drop_scene.instantiate()
	smg_dropper.set_multiplayer_authority(weapon_id)
	smg_dropper.mag = GlobalScript.magazine
	smg_dropper.ammo = GlobalScript.ammo
	smg_dropper.transform = weapon_holder.global_transform
	smg_dropper.rotation.x = -90
	smg_dropper.rotation.z = 0
	drop_path.add_child(smg_dropper)

func drop_ar(weapon_id : int):
	var ar_dropper := ar_drop_scene.instantiate()
	ar_dropper.set_multiplayer_authority(weapon_id)
	ar_dropper.mag = GlobalScript.magazine
	ar_dropper.ammo = GlobalScript.ammo
	ar_dropper.transform = weapon_holder.global_transform
	ar_dropper.rotation.x = -90
	ar_dropper.rotation.z = 0
	drop_path.add_child(ar_dropper)

func _on_weapon_drop_detector_body_entered(body: RigidBody3D) -> void:
	var weapon_id : int = body.get_multiplayer_authority()
	var weapon_variant : int = GlobalScript.current_items[weapon_id]
	detected_weapon[weapon_id] = weapon_variant
	
func _on_weapon_drop_detector_body_exited(body: RigidBody3D) -> void:
	detected_weapon.clear()

@rpc("any_peer")
func pick_up_weapon(weapon_id : int ,weapon_variant : int): #send signal sa server nga ma pickup
	pass

@rpc("any_peer")
func drop_weapon_request(weapon_id : int ,weapon_variant : int): #send signal sa server nga ma drop
	pass

@rpc("any_peer")
func equip_weapon(weapon_id : int ,weapon_variant : int): #response sang server kung ano ang e equip nga weapon
	equiped_weapon[weapon_id] = weapon_variant
	weapon_equiper(weapon_id, weapon_variant)

@rpc("any_peer")
func update_player_ammo():
	await get_tree().create_timer(0.1).timeout
	#GlobalScript.ammo = weapon_holder.get_child(0).ammo
	#GlobalScript.magazine = weapon_holder.get_child(0).magazine
	GlobalScript.max_ammo = weapon_holder.get_child(0).ammo
	GlobalScript.max_mag = weapon_holder.get_child(0).magazine

@rpc("any_peer")
func drop_weapon(weapon_id : int ,weapon_variant : int): #response sang server kung ano ang e drop nga weapon
	weapon_dropper(weapon_id,weapon_variant)
	equiped_weapon.clear()
	
