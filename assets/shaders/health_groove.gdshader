shader_type canvas_item;
render_mode unshaded;

uniform vec2 groove_size = vec2(72.0, 8.0);
uniform vec4 well_tint : source_color = vec4(0.025, 0.035, 0.035, 1.0);
uniform vec4 lip_tint : source_color = vec4(0.82, 0.79, 0.68, 0.9);

float capsule_distance(vec2 point, vec2 extent, float radius) {
	vec2 q = abs(point) - (extent * 0.5 - vec2(radius));
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
	vec2 point = (UV - vec2(0.5)) * groove_size;
	float radius = groove_size.y * 0.5;
	float distance = capsule_distance(point, groove_size, radius);
	float aa = max(fwidth(distance), 0.35);
	float mask = 1.0 - smoothstep(-aa, aa, distance);
	float inside = 1.0 - smoothstep(-aa, aa, capsule_distance(point, groove_size - vec2(2.6), max(0.5, radius - 1.3)));
	// A dark upper cut and a lit lower lip make the track look recessed.
	vec3 rim = mix(vec3(0.015, 0.025, 0.025), lip_tint.rgb, smoothstep(0.2, 0.95, UV.y));
	vec3 well = well_tint.rgb * mix(0.6, 1.0, UV.y);
	COLOR = vec4(mix(rim, well, inside), mask * mix(lip_tint.a, well_tint.a, inside));
}
