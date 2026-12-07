shader_type canvas_item;

uniform vec2 origin = vec2(0.5, 0.5);   // punto de origen en UV (0..1)
uniform float radius : hint_range(0.0, 2.0) = 0.0; // radio actual en UV
uniform float softness : hint_range(0.0, 0.2) = 0.05; // borde suave
uniform vec2 sprite_size = vec2(512.0, 256.0); // tamaño en píxeles (corrige aspecto)

void fragment() {
	vec4 tex = texture(TEXTURE, UV);

	vec2 diff = (UV - origin) * sprite_size;
	float dist = length(diff) / max(sprite_size.x, sprite_size.y);

	float mask = 1.0 - smoothstep(radius - softness, radius, dist);
	COLOR = vec4(tex.rgb, tex.a * mask);
}