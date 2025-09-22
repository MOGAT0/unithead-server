extends Node

class_name ANIMATIONS

@onready var animation_tree: AnimationTree = %AnimationTree

func run_rifle(active:bool, has_gun:bool, weapon_type:String, gun_state : String, movement_type:float = -1.0):
	var holder_value : int = 1 if has_gun else 0
	
	animation_tree["parameters/conditions/backward_rifle"] = !active
	animation_tree["parameters/conditions/float_rifle"] = !active
	animation_tree["parameters/conditions/idle_ads"] = !active
	animation_tree["parameters/conditions/rifle_idle"] = !active
	animation_tree["parameters/conditions/run_rifle"] = active
	
	animation_tree["parameters/run_rifle/weapon_holding/blend_amount"] = holder_value
	animation_tree["parameters/run_rifle/weapon_type/rifle_idle/movement/blend_position"] = movement_type
	
	if gun_state == "Adsing":
		# Enable ADS blend, disable others
		animation_tree["parameters/run_rifle/weapon_type/conditions/adsing"] = true
		
		animation_tree["parameters/run_rifle/weapon_type/conditions/ar_idle"] = false
		animation_tree["parameters/run_rifle/weapon_type/conditions/smg_idle"] = false
		
	else:
		# Disable ADS and enable correct weapon idle
		animation_tree["parameters/run_rifle/weapon_type/conditions/adsing"] = false
		if weapon_type.to_upper() == "AR":
			animation_tree["parameters/run_rifle/weapon_type/conditions/smg_idle"] = false
			animation_tree["parameters/run_rifle/weapon_type/conditions/ar_idle"] = true
		elif weapon_type.to_upper() == "SMG":
			animation_tree["parameters/run_rifle/weapon_type/conditions/smg_idle"] = true
			animation_tree["parameters/run_rifle/weapon_type/conditions/ar_idle"] = false
			
			
			
func backward_rifle(active:bool, has_gun:bool, weapon_type:String, gun_state : String):
	var holder_value : int = 1 if has_gun else 0
	
	animation_tree["parameters/conditions/backward_rifle"] = active
	animation_tree["parameters/conditions/float_rifle"] = !active
	animation_tree["parameters/conditions/idle_ads"] = !active
	animation_tree["parameters/conditions/idle_ads"] = !active
	animation_tree["parameters/conditions/rifle_idle"] = !active
	animation_tree["parameters/conditions/run_rifle"] = !active
	
	animation_tree["parameters/backward_rifle/weapon_holding/blend_amount"] = holder_value
	
	if gun_state == "Adsing":
		# Enable ADS blend, disable others
		animation_tree["parameters/backward_rifle/weapon_type/conditions/adsing"] = true
		
		animation_tree["parameters/backward_rifle/weapon_type/conditions/ar_idle"] = false
		animation_tree["parameters/backward_rifle/weapon_type/conditions/smg_idle"] = false
		
	else:
		# Disable ADS and enable correct weapon idle
		animation_tree["parameters/backward_rifle/weapon_type/conditions/adsing"] = false
		if weapon_type.to_upper() == "AR":
			animation_tree["parameters/backward_rifle/weapon_type/conditions/smg_idle"] = false
			animation_tree["parameters/backward_rifle/weapon_type/conditions/ar_idle"] = true
		elif weapon_type.to_upper() == "SMG":
			animation_tree["parameters/backward_rifle/weapon_type/conditions/smg_idle"] = true
			animation_tree["parameters/backward_rifle/weapon_type/conditions/ar_idle"] = false
			
func float_rifle(active:bool, has_gun:bool, weapon_type:String, gun_state : String):
	var holder_value : int = 1 if has_gun else 0
	
	animation_tree["parameters/conditions/backward_rifle"] = !active
	animation_tree["parameters/conditions/float_rifle"] = active
	animation_tree["parameters/conditions/idle_ads"] = !active
	animation_tree["parameters/conditions/rifle_idle"] = !active
	animation_tree["parameters/conditions/run_rifle"] = !active
	
	animation_tree["parameters/float_rifle/weapon_holding/blend_amount"] = holder_value
	
	if gun_state == "Adsing":
		# Enable ADS blend, disable others
		animation_tree["parameters/float_rifle/weapon_type/conditions/adsing"] = true
		
		animation_tree["parameters/float_rifle/weapon_type/conditions/ar_idle"] = false
		animation_tree["parameters/float_rifle/weapon_type/conditions/smg_idle"] = false
		
	else:
		# Disable ADS and enable correct weapon idle
		animation_tree["parameters/float_rifle/weapon_type/conditions/adsing"] = false
		if weapon_type.to_upper() == "AR":
			animation_tree["parameters/float_rifle/weapon_type/conditions/smg_idle"] = false
			animation_tree["parameters/float_rifle/weapon_type/conditions/ar_idle"] = true
		elif weapon_type.to_upper() == "SMG":
			animation_tree["parameters/float_rifle/weapon_type/conditions/smg_idle"] = true
			animation_tree["parameters/float_rifle/weapon_type/conditions/ar_idle"] = false
			
func idle_ads(active:bool, has_gun:bool):
	var holder_value : int = 1 if has_gun else 0
	
	animation_tree["parameters/conditions/backward_rifle"] = !active
	animation_tree["parameters/conditions/float_rifle"] = !active
	animation_tree["parameters/conditions/idle_ads"] = active
	animation_tree["parameters/conditions/rifle_idle"] = !active
	animation_tree["parameters/conditions/run_rifle"] = !active
	
	animation_tree["parameters/idle_ads/weapon_holding/blend_amount"] = holder_value
	
func rifle_idle(active:bool, has_gun:bool):
	var holder_value : int = 1 if has_gun else 0
	
	animation_tree["parameters/conditions/backward_rifle"] = !active
	animation_tree["parameters/conditions/float_rifle"] = !active
	animation_tree["parameters/conditions/idle_ads"] = !active
	animation_tree["parameters/conditions/rifle_idle"] = active
	animation_tree["parameters/conditions/run_rifle"] = !active
	
	animation_tree["parameters/rifle_idle/weapon_holding/blend_amount"] = holder_value
