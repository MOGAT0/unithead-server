extends CenterContainer

@export var dot_radius : float = 2.0
@export var line_width : float = 2.0
@export var color : Color = Color.RED

@export var line_lenght : float = 20.0
@export var line_space : float = 35.0

@onready var top: Line2D = %top
@onready var bottom: Line2D = %bottom
@onready var right: Line2D = %right
@onready var left: Line2D = %left

func _ready() -> void:
	queue_redraw()
	GlobalScript.isReloading = false

func _process(delta: float) -> void:
	crosshair_sway(delta)
	line()
	
	if !GlobalScript.isReloading:
		show()
	else:
		hide()

func line():
	top.width = line_width
	bottom.width = line_width
	right.width = line_width
	left.width = line_width
	
	top.default_color = color
	bottom.default_color = color
	right.default_color = color
	left.default_color = color
	
	left['points'][0].x = -line_lenght
	left['points'][1].x = -line_space
	
	right['points'][0].x = line_lenght
	right['points'][1].x = line_space
	
	top['points'][0].y = line_lenght
	top['points'][1].y = line_space
	
	bottom['points'][0].y = -line_lenght
	bottom['points'][1].y = -line_space
	
func crosshair_sway(delta):
	if (!GlobalScript.notMoving and GlobalScript.adsON):
		line_lenght = lerp(line_lenght,10.0,delta * 10)
		line_space = lerp(line_space,25.0,delta * 10)
	elif(GlobalScript.adsON):
		line_lenght = lerp(line_lenght,5.0,delta * 10)
		line_space = lerp(line_space,15.0,delta * 10)
	elif (GlobalScript.notMoving):
		line_lenght = lerp(line_lenght,10.0,delta * 10)
		line_space = lerp(line_space,25.0,delta * 10)
	else:
		line_lenght = lerp(line_lenght,20.0,delta * 10)
		line_space = lerp(line_space,35.0,delta * 10)

func _draw():
	draw_circle(Vector2(0,0),dot_radius,color)
