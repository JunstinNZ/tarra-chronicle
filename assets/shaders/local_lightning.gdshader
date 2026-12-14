shader_type canvas_item;
render_mode unshaded;
varying vec4 vertex_tint;
void vertex() {
	vertex_tint = COLOR;
}
void fragment() {
	vec4 arc = texture(TEXTURE, UV);
	// The unchanged original frames have a black background.
	float coverage = max(arc.r,max(arc.g,arc.b));
	COLOR = vec4(arc.rgb / max(coverage,0.001) * vertex_tint.rgb, coverage * vertex_tint.a);
}
