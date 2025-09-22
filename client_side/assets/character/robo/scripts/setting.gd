extends Control

@onready var norm_slider: HSlider = %norm_slider
@onready var norm_val: SpinBox = %norm_val
@onready var ads_slider: HSlider = %ads_slider
@onready var ads_val: SpinBox = %ads_val

func _ready() -> void:
	hide()

func _process(delta: float) -> void:
	if !is_multiplayer_authority():
		return
	
	if Input.is_action_just_pressed("setting"):
		GlobalScript.is_settingActive = !GlobalScript.is_settingActive
	
	GlobalScript.normal_sensitivity = norm_val.value
	GlobalScript.ads_sensitivity = ads_val.value
	
	if GlobalScript.is_settingActive:
		show()
	else:
		hide()
	
func _on_norm_slider_value_changed(value: float) -> void:
	norm_val.value = value
func _on_norm_val_value_changed(value: float) -> void:
	norm_slider.value = value

func _on_ads_slider_value_changed(value: float) -> void:
	ads_val.value = value
func _on_ads_val_value_changed(value: float) -> void:
	ads_slider.value = value


func _on_reset_pressed() -> void:
	GlobalScript.normal_sensitivity = GlobalScript.default_norm
	GlobalScript.ads_sensitivity = GlobalScript.default_ads
	norm_val.value = GlobalScript.normal_sensitivity
	norm_slider.value = GlobalScript.normal_sensitivity
	ads_val.value = GlobalScript.ads_sensitivity
	ads_slider.value = GlobalScript.ads_sensitivity
