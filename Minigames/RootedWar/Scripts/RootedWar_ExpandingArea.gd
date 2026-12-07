class_name RootedWar_AoE
extends Sprite2D

func _ready() -> void:
	var mat := material as ShaderMaterial
	mat.set_shader_parameter("sprite_size", texture.get_size())
	mat.set_shader_parameter("radius", 0.0)


func grow_grass(origin_global: Vector2, duration := 2.0) -> void:
	var mat := material as ShaderMaterial

	# Convertir el punto global a UV (0..1) del sprite
	var local := to_local(origin_global)
	var tex_size := texture.get_size()
	if not centered:
		local -= offset
	else:
		local += tex_size * 0.5
	var origin_uv := local / tex_size
	mat.set_shader_parameter("origin", origin_uv)

	# Radio necesario para cubrir toda la zona: distancia a la esquina más lejana
	var corners := [Vector2(0,0), Vector2(1,0), Vector2(0,1), Vector2(1,1)]
	var max_dist := 0.0
	for c in corners:
		max_dist = max(max_dist, ((c - origin_uv) * tex_size).length())
	var target_radius = max_dist / max(tex_size.x, tex_size.y) + 0.05

	create_tween().tween_property(mat, "shader_parameter/radius", target_radius, duration).set_trans(Tween.TRANS_LINEAR)
