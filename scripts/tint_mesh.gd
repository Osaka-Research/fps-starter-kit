extends Node3D

@export var tint_color: Color = Color.WHITE

func _ready() -> void:
	for mesh in find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var mat := StandardMaterial3D.new()
			mat.albedo_color = tint_color
			mesh.set_surface_override_material(i, mat)
