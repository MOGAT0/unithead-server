extends CharacterBody3D
class_name Player

#@export var player_id: int
#@export var player_name : String

var speed : int = 7
var normal_speed : int = 7
var sprint_speed : int = 14
var gravity : float = 10.0
var jump_force : int = 25
var jumpTimes : int = 2
var jetpack_force : int = 3
var normal_fov : float = 60.0
var sprint_fov : float = 70.0
var spring_arm_right_lenght : int = 2
var spring_arm_left_lenght : int = -spring_arm_right_lenght
var spring_arm_default : int = spring_arm_right_lenght

var fuel : float = 100.0
var fuel_consume : float = 0.5
var fuel_recovery_speed : float = 0.01

@onready var player_name_display: Label3D = %playerNameDisplay

@export var FOV : float = 60.0
@export var adsON : bool = false
@export var shootON : bool = false

@onready var spring_arm_3d: SpringArm3D = %SpringArm3D
@onready var camera: Camera3D = %Camera3D
@onready var cam_h_x: Node3D = %camH_x
@onready var cam_holder: Node3D = %cam_holder
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var body: Node3D = $body
@onready var skeleton: Skeleton3D = $body/Armature/Skeleton3D
@onready var body_bone: BoneAttachment3D = %body_bone
@onready var fuel_value: ProgressBar = %fuel_value
@onready var fuel_cd: Timer = %fuel_cd
@onready var wall_detector: RayCast3D = %wall_detector
@onready var look_cd: Timer = %look_cd
@onready var shoot_press_cd: Timer = %shoot_press_cd
@onready var limit_y: RayCast3D = %limit_y
@onready var weapon_holder: BoneAttachment3D = %weaponHolder
@onready var hud: CanvasLayer = %hud
@onready var crosshair_raycast: RayCast3D = %RayCast
@onready var wall_springarm: SpringArm3D = %wall_springarm
@onready var sound_fx_player: Node3D = %soundFxPlayer

@onready var blaster_r: GPUParticles3D = %blaster_R
@onready var blaster_l: GPUParticles3D = %blaster_L
@onready var blaster_back: GPUParticles3D = %blaster_Back
#@onready var leg_blaster_l: GPUParticles3D = %legBlaster_L
#@onready var leg_blaster_r: GPUParticles3D = %legBlaster_R

var normal_aim_distance : float = 8.0
var aim_distance : float = 3.0
var zoom_speed : float = 10.0
var SA_current_lenght : float = normal_aim_distance

var normal_sensitivity : float = 0.3
var aim_sensitivity : float = 0.05
var sensitivity : float = normal_sensitivity
var camRotVal_Y = 0
var camRotVal_X = 0

enum air_state {
	jumping,
	jetpack,
	falling,
}

var current_air_state = air_state.falling

var public_delta : float = 0.0

func _ready() -> void:
	hud.hide()
	#debug_hold_gun()
	blaster_back.emitting = false
	camRotVal_Y = (160)
	
	GlobalScript.player_color.clear()
	normal_sensitivity = GlobalScript.normal_sensitivity
	aim_sensitivity = GlobalScript.ads_sensitivity
	
	shoot_press_cd.wait_time = 0.5
	shoot_press_cd.one_shot = true
	SA_current_lenght = spring_arm_3d.spring_length
	if is_multiplayer_authority():
		GlobalScript.player_info_id = get_multiplayer_authority()
		player_name_display.hide()


#for debug only ----------------------------------------------------------------
@onready var smg_gun = preload("res://assets/weapons/smg/smg.tscn")
@onready var ar_gun = preload("res://assets/weapons/AR/ar.tscn")
func debug_hold_gun():
	var gun = ar_gun.instantiate()
	weapon_holder.add_child(gun)
#for debug only ----------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if !is_multiplayer_authority() or GlobalScript.is_customizing:
		return

	
	
	if !GlobalScript.is_customizing:
		hud.show()
	else:
		hud.hide()
	
	fuel_value.value = fuel
	fuel_value.step = fuel_consume
	public_delta = _delta
	
	handle_movements(_delta)
	jet_pack(_delta)
	handle_camera_rotations()
	unfocus_mouse()
	send_info()
	handle_fuel()
	handle_aim(_delta)
	move_and_slide()

func send_info():
	GlobalScript.adsON = adsON
	GlobalScript.shooting = shootON
	GlobalScript.notMoving = (velocity == Vector3.ZERO)

func handle_aim(delta):
	var target_length = aim_distance if adsON else normal_aim_distance
	SA_current_lenght = lerp(SA_current_lenght,target_length, delta * zoom_speed)
	spring_arm_3d.spring_length = SA_current_lenght
	
	sensitivity = aim_sensitivity if adsON else normal_sensitivity
	
	if Input.is_action_just_pressed("left_cam"):
		spring_arm_default = spring_arm_left_lenght
	elif Input.is_action_just_pressed("right_cam"):
		spring_arm_default = spring_arm_right_lenght
		
	wall_springarm.spring_length = spring_arm_default
	
	

func jet_pack(delta):
	if(current_air_state == air_state.jetpack):
		blaster_l.emitting = true
		blaster_r.emitting = true
	else:
		blaster_l.emitting = false
		blaster_r.emitting = false

	if Input.is_action_just_pressed("jump") and jumpTimes >= 1:
		velocity.y = jump_force
		current_air_state = air_state.jumping
		jumpTimes -= 1
	elif is_on_floor():
		jumpTimes = 2
		current_air_state = air_state.jumping
	elif Input.is_action_pressed("jump") and fuel >= 0.5 and jumpTimes == 0:
		current_air_state = air_state.jetpack
		if limit_y.is_colliding():
			velocity.y = min(velocity.y + jetpack_force * delta * 60, jetpack_force * 10)
		else:
			velocity.y = max(velocity.y + jetpack_force * delta * 60 - gravity * delta * 60, -gravity * 10 * delta)
	else:
		current_air_state = air_state.falling
		
	if current_air_state != air_state.jetpack and current_air_state == air_state.falling:
		velocity.y -= (gravity*(lerp(gravity,gravity*1.5,delta * 5))) * delta


func handle_fuel():
	if(current_air_state == air_state.jetpack or Input.is_action_pressed("sprint")):
		fuel -= fuel_consume
	elif(jumpTimes >= 1):
		if(fuel_cd.time_left <= 0):
			fuel_cd.start(fuel_recovery_speed)
			fuel += 0.5
			fuel = clamp(fuel,0,100)

func unfocus_mouse():
	if Input.is_action_pressed("unfocus") or GlobalScript.is_customizing or GlobalScript.active_shop != null or GlobalScript.is_settingActive:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func handle_camera_rotations():
	cam_holder.rotate_y(camRotVal_Y)
	cam_h_x.rotate_x(camRotVal_X)
	cam_h_x.rotation.x = clamp(cam_h_x.rotation.x, deg_to_rad(-90),deg_to_rad(90))
	camRotVal_Y = 0
	camRotVal_X = 0


#add screen drag without messing with the mouse motion logic, like convert the screen drag to mouse motion
func _unhandled_input(event: InputEvent) -> void:
	
	if(event is InputEventMouseMotion):
		if(Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED): return
		camRotVal_X = -event.relative.y * (sensitivity * public_delta)
		camRotVal_Y = -event.relative.x * (sensitivity * public_delta)
		
	elif(event is InputEventScreenDrag):
		camRotVal_X = -event.relative.y * (sensitivity * public_delta)
		camRotVal_Y = -event.relative.x * (sensitivity * public_delta)

func handle_movements(d):
	body_bone.rotation = lerp(body_bone.rotation, -cam_h_x.rotation, d * 10)
	
	if Input.is_action_pressed("sprint") and fuel >= 0.5:
		speed = sprint_speed
		FOV = sprint_fov
		blaster_back.emitting = true
	else:
		speed = normal_speed
		FOV = normal_fov
		blaster_back.emitting = false
	
	var movements = Input.get_vector("a", "d", "w", "s")
	var dir = (cam_holder.basis * Vector3(movements.x, 0, movements.y)).normalized()
	
	# Shooting mechanics
	if Input.is_action_just_pressed("ads"):
		adsON = !adsON
		shootON = false
	elif Input.is_action_pressed("shoot") and !GlobalScript.isReloading:
		shootON = true
		shoot_press_cd.start()
	elif shoot_press_cd.time_left <= 0:
		shootON = false
	
	
	#fps
	#body.rotation.y = lerp_angle(body.rotation.y, atan2(-cam_holder.basis["z"].x, -cam_holder.basis["z"].z), d * 10)
	#if adsON or shootON:
		#%arms.hide()
	#else:
		#%arms.show()
		
	if adsON or shootON:
		body.rotation.y = lerp_angle(body.rotation.y, atan2(-cam_holder.basis["z"].x, -cam_holder.basis["z"].z), d * 10)
		#%body_bone.override_pose = true
	elif velocity.x != 0.0 or velocity.z != 0.0:
		#%body_bone.override_pose = false
		body.rotation.y = lerp_angle(body.rotation.y, atan2(velocity.x, velocity.z), d * 10)
		camera.fov = lerp(camera.fov, FOV, d * 20)
	else:
		#%body_bone.override_pose = false
		camera.fov = lerp(camera.fov, FOV, d * 20)

	if dir:
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

func _on_fuel_cd_timeout() -> void:
	fuel_cd.stop()

func _on_look_cd_timeout() -> void:
	look_cd.stop()
	shootON = false


@rpc("any_peer")
func player_adsON(adsON : bool = false):
	pass

@rpc("any_peer")
func player_shooting(shooting : bool = false):
	pass
	
@rpc("any_peer")
func player_weapon_count(weapon_cnt : int = 0):
	pass
