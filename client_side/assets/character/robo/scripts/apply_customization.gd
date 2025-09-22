extends Node3D

@export var ambient_material : StandardMaterial3D
@onready var player_name_display: Label3D = %playerNameDisplay

@onready var meshes: Array[MeshInstance3D] =[
	%head,%arms,%legs,%Cube_004, %Cube_007,%Cube_008,%Cube_009,%Cube_011,%waist,%Retopo_Cube_006
]

func _process(delta: float) -> void:
	if !get_parent().is_multiplayer_authority():
		enemy_material()
		enemy_blaster()
		pass
	
	for playerID in GlobalScript.player_name:
		if playerID == get_parent().get_multiplayer_authority():
			player_name_display.text = GlobalScript.player_name[get_parent().get_multiplayer_authority()]
		
	if !GlobalScript.is_customizing:
		for mesh in meshes:
			if mesh.mesh and mesh.mesh.get_surface_count() > 0:
				var og_mesh := mesh.mesh.surface_get_material(0)
				
				if og_mesh is StandardMaterial3D:
					var new_mat := og_mesh.duplicate() as StandardMaterial3D
					for cl in GlobalScript.player_color:
						if cl == get_parent().get_multiplayer_authority():
							new_mat.albedo_color = GlobalScript.player_color[get_parent().get_multiplayer_authority()]
					mesh.set_surface_override_material(0,new_mat)

@onready var enemy_meshes: Array[MeshInstance3D] =[
	%head,%arms,%Cube_004, %Cube_007,%Cube_008,%Cube_009,%Cube_011,%waist,%Retopo_Cube_006
]

@export var blaster_ambient : Array[GPUParticles3D]

func enemy_material():
	for mesh in enemy_meshes:
		if not mesh.mesh:
			continue
		var surface_count := mesh.mesh.get_surface_count()

		if surface_count > 2:
			mesh.set_surface_override_material(2, ambient_material)
		elif surface_count > 1:
			mesh.set_surface_override_material(1, ambient_material)
		else:
			continue

func enemy_blaster():
	for blaster in blaster_ambient:
		blaster.material_override = ambient_material
