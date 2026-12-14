shader_type canvas_item;
render_mode unshaded;

uniform vec2 surface_size = vec2(80.0);
uniform float radius = 6.0;
uniform float rim_width = 0.85;
uniform float rim_opacity = 0.65;
uniform float sheen_opacity = 0.075;
uniform vec4 rim_tint : source_color = vec4(0.88, 0.96, 0.95, 1.0);

void fragment() {
	vec2 point = (UV - vec2(0.5)) * surface_size;
	vec2 q = abs(point) - (surface_size * 0.5 - vec2(radius));
	float distance = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
	float aa = max(fwidth(distance), 0.4);
	float mask = 1.0 - smoothstep(-aa, aa, distance);
	float rim = smoothstep(-rim_width - aa, -rim_width + aa, distance) * mask;
	// A bright upper-left edge and darker lower edge imply a thin polished piece.
	float direction = clamp(0.85 - UV.y * 0.65 - UV.x * 0.18, 0.12, 0.9);
	float sweep = pow(clamp(1.0 - UV.y, 0.0, 1.0), 3.0);
	float sheen = sheen_opacity * sweep * mask;
	COLOR = vec4(rim_tint.rgb, clamp(rim * rim_opacity * direction + sheen, 0.0, 1.0));
}
