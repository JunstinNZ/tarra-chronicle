shader_type canvas_item;
render_mode unshaded;

uniform float alpha_curve : hint_range(0.2, 1.0) = 0.45;
varying vec4 vertex_tint;

void vertex() {
	vertex_tint = COLOR;
}

void fragment() {
	vec4 flame = texture(TEXTURE, UV);
	// Preserve the source's soft wisps on a bright battlefield.
	COLOR = vec4(flame.rgb * vertex_tint.rgb, pow(flame.a, alpha_curve) * vertex_tint.a);
}
