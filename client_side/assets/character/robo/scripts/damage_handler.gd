extends Node3D

@onready var hp: ProgressBar = %hp
@onready var shield: ProgressBar = %shield
@onready var crosshair: RayCast3D = %RayCast
@onready var weapon_holder: BoneAttachment3D = %weaponHolder
@onready var damage_cd: Timer = %damage_cd
@onready var decal_spawn_cd: Timer = %decal_spawn_cd
@onready var hit_mark: CenterContainer = %hit_mark
@onready var screen_crosshair: CenterContainer = %screen_crosshair
@onready var player_name_display: Label3D = %playerNameDisplay
@onready var death_message: Control = %death_message
@onready var countdown_disp: Label = %countdown_disp
@onready var reloading_icon: Control = %reloading
@onready var ammo_infi_disp: PanelContainer = %ammo_infi_disp
@onready var ammo_display: Label = %ammo_display
@onready var mag_display: Label = %mag_display
@onready var shield_cd: Timer = %shield_cd
@onready var hologram_shield: MeshInstance3D = %hologram_shield
@onready var eleminated_text: Label = %text
@onready var sound_fx_player: Node3D = %soundFxPlayer

var damage_to_me:int = 0
var explosion_particle: PackedScene = preload("res://assets/others/particle/explosion/explosion.tscn")
var decal_particle : PackedScene = preload("res://assets/others/particle/decal_particle/spark.tscn")
var bullet_decal : PackedScene = preload("res://assets/others/particle/bullet_hole/bullet_decal.tscn")
var fire_rate : float = 0.0
var total_time : int = 3
var already_broadcasted_death : bool = false

var drop_path : Node3D = null
var weapon_laser : RayCast3D = null
#var bullet_particle : GPUParticles3D = null

func _ready() -> void:
	hit_mark.visible = false
	reloading_icon.hide()
	death_message.hide()
	ammo_infi_disp.hide()
	drop_path = owner.get_parent().owner.get_node("weapon_container").get_child(0)
var shield_up_once: bool = false
func _process(delta: float) -> void:
	if !get_parent().is_multiplayer_authority():
		return
		
	if !shield_up_once:
		shield_up()
		
	if hologram_shield.visible:
		GlobalScript.HP = 100
		GlobalScript.SHIELD = 50
		
	ammo_display.text = str(GlobalScript.ammo)
	mag_display.text = str(GlobalScript.magazine)
	
	if weapon_holder.get_child_count() > 0:
		if weapon_holder.get_child(0).get_node("laser"):
			weapon_laser = weapon_holder.get_child(0).get_node("laser")
			weapon_laser.look_at(crosshair.get_collision_point(),Vector3.UP)
		#if weapon_holder.get_child(0).get_node("bullet_particle"):
			#bullet_particle = weapon_holder.get_child(0).get_node("bullet_particle")
		
	
	if total_time == 0 and GlobalScript.HP <= 0:
		GlobalScript.HP = 100
	
	if weapon_holder.get_child_count() > 0:
		fire_rate = weapon_holder.get_child(0).fire_rate
		ammo_infi_disp.show()
	else:
		ammo_infi_disp.hide()

	if !GlobalScript.isReloading and Input.is_action_just_pressed("reload") and weapon_holder.get_child_count() > 0 and GlobalScript.magazine > 0 and GlobalScript.ammo < GlobalScript.max_ammo:
		reload()
	if !GlobalScript.isReloading and GlobalScript.ammo <= 0 and GlobalScript.magazine > 0 and weapon_holder.get_child_count() > 0:
		reload()
	if GlobalScript.HP <= 0:
		rpc_id(1, "notify_server_death")
	
	hp.value = GlobalScript.HP
	shield.value = GlobalScript.SHIELD
	
	if(Input.is_action_pressed("shoot") and 
	!GlobalScript.isReloading and 
	weapon_holder.get_child_count() > 0 and 
	GlobalScript.ammo > 0 and 
	GlobalScript.active_shop == null and
	!GlobalScript.is_settingActive):
		
		if weapon_laser.get_collider():
			if (weapon_laser.get_collider().get_multiplayer_authority() != get_parent().get_multiplayer_authority()):
				#bullet_particle.show()

				if (damage_cd.is_stopped() and 
				weapon_laser.get_collider() is Player):
					damage_cd.start(fire_rate)
					rpc_id(1,"send_damage",weapon_laser.get_collider().get_multiplayer_authority(),weapon_holder.get_child(0).damage)
			
				if decal_spawn_cd.is_stopped():
					decal_spawn_cd.start(fire_rate)
					rpc_id(1,"to_server_decal",weapon_laser.get_collision_point())
					GlobalScript.ammo -= 1

					#decal.look_at(weapon_laser.get_collision_point() + weapon_laser.get_collision_normal())
					#bullet_particle.look_at(weapon_laser.get_collision_point(),Vector3.UP)
			
			#else:
				#bullet_particle.hide()
				#
		#elif !Input.is_action_just_pressed("shoot") and bullet_particle:
			#bullet_particle.hide()

func shield_up(): #call this after spawn or after respawn, then start timer for 3 seconds then hide the shield
	hologram_shield.visible = true
	if shield_cd.time_left <= 0 and !GlobalScript.is_customizing:
		shield_cd.start(3)
func _on_shield_cd_timeout() -> void:
	hologram_shield.visible = false
	shield_up_once = true
	
var reload_cd := 1
func reload():
	sound_fx_player.emit_signal("playReloadFx")
	reloading_icon.show()
	GlobalScript.isReloading = true
	var reload_timer = Timer.new()
	reload_timer.wait_time = 1.0
	reload_timer.one_shot = false
	reload_timer.autostart = false

	reload_timer.timeout.connect(func ():
		if reload_cd <= 0:
			GlobalScript.isReloading = false
			reloading_icon.hide()
			reload_timer.queue_free()
			reload_cd = 2
			GlobalScript.ammo = GlobalScript.max_ammo
			GlobalScript.magazine -= 1

		reload_cd -= 1
	)
	add_child(reload_timer)
	reload_timer.start() # Start after connection is set

var run_once: bool = false

func death():
	if run_once and !GlobalScript.game_end and get_tree():
		await get_tree().create_timer(0.5).timeout
		eleminated_text.visible_ratio += 0.008
		return
		
	start_respawn_timer()
	run_once = true
	death_message.show()
	var explode = explosion_particle.instantiate()
	explode.transform.origin = transform.origin
	add_child(explode)
	get_parent().get_node("body").visible = false
	player_name_display.hide()
	if get_tree():
		await get_tree().create_timer(0.5).timeout
		get_parent().get_node("hitbox").disabled = true


var respawn_timer
func start_respawn_timer():
	respawn_timer = Timer.new()
	respawn_timer.wait_time = 1.0
	respawn_timer.one_shot = false
	respawn_timer.autostart = true
	respawn_timer.timeout.connect(respawn_timer_timeout)
	add_child(respawn_timer)
func respawn_timer_timeout():
	if total_time <= 0:
		respawn_player()
		total_time = 3
		run_once = false
		respawn_timer.queue_free()
		shield_up()
	countdown_disp.text = str(total_time)
	total_time -= 1
	
func respawn_player():
	death_message.hide()
	get_parent().get_node("body").visible = true
	get_parent().get_node("hitbox").disabled = false
	get_parent().position = get_parent().get_parent().get_parent().get_node("spawn_points").get_children().pick_random().global_position
	
@rpc("any_peer")
func send_damage(hit_player:int,damage:int):
	pass

@rpc("any_peer")
func hit_feedback():
	hit_mark.visible = true
	await get_tree().create_timer(fire_rate).timeout
	hit_mark.visible = false


@rpc("any_peer")
func received_damage(hit_player:int,damage:int):
	damage_to_me = damage
	if damage > GlobalScript.SHIELD:
		GlobalScript.HP -= (damage - GlobalScript.SHIELD)
		GlobalScript.SHIELD = 0
	else:
		if GlobalScript.SHIELD > 0:
			GlobalScript.SHIELD -= damage_to_me
		else:
			GlobalScript.HP -= damage_to_me
	
	if GlobalScript.HP <= 0 and !already_broadcasted_death:
		rpc_id(1,"send_broadcast_to_server",hit_player,get_parent().get_multiplayer_authority())
		already_broadcasted_death = true
		print(get_parent().get_multiplayer_authority()," ",already_broadcasted_death)
		await get_tree().create_timer(2).timeout
		already_broadcasted_death = false
		
@rpc("any_peer")
func notify_server_death():
	pass
	
@rpc("any_peer")
func trigger_death():
	death()
	
@rpc("any_peer")
func send_broadcast_to_server(hit_player:int,killer:int):
	pass

@rpc("any_peer")
func send_broadcast_to_client(hit_player:int,killer:int,player_scores: Dictionary,player_deaths:Dictionary):
	#print(GlobalScript.player_name[hit_player], " was killed by ",GlobalScript.player_name[killer])
	GlobalScript.player_scores = player_scores
	GlobalScript.player_deaths = player_deaths
	#print(player_scores)
	#print(player_deaths)

@rpc("any_peer")
func to_server_decal(decal_position : Vector3):
	pass

@rpc("any_peer")
func to_client_decal(decal_position : Vector3):
	var decal = decal_particle.instantiate()
	decal.position = decal_position
	drop_path.add_child(decal)
	var bullet_hole = bullet_decal.instantiate()
	bullet_hole.position = decal_position
	drop_path.add_child(bullet_hole)
