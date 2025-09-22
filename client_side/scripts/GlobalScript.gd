extends Node

var normal_scope : float = 20.0
var sniper : float = 5.0

#setting
var default_norm: float = 0.3
var default_ads: float = 0.05

var normal_sensitivity: float = 0.3
var ads_sensitivity: float = 0.05

#actions
var adsON : bool = false
var shooting : bool = false
var notMoving : bool = false
var key_press : String = ""
var is_customizing : bool = true
var active_shop = null
var is_settingActive : bool = false

#weapon variant
var smg_id : int = 53447
var ar_id : int = 4152
var shield_id : int = 48327

#mga nasa drop or pickable
var next_id: int = 1
var items :Dictionary = {}
var current_items : Dictionary = {}

#player info
var HP : float = 100.0
var SHIELD : float =0.0
var isReloading : bool = false
var ammo : int = 0
var magazine : int = 0

var point : Vector3 = Vector3.ZERO
var max_ammo : int = 0
var max_mag : int = 0

var player_color : Dictionary = {}
var player_name : Dictionary = {}
var player_scores : Dictionary = {}
var player_deaths : Dictionary = {}

var player_info_name:String
var player_info_id : int
var player_info_score:int
var winner_id : int

var game_end:bool = false
