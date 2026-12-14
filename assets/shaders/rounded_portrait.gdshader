shader_type canvas_item;
render_mode unshaded;
uniform vec2 atlas_offset = vec2(0.0);
uniform vec2 atlas_size = vec2(1.0);
uniform float corner_ratio : hint_range(0.0, 0.45) = 0.095;
uniform float softness : hint_range(0.0, 1.0) = 0.12;
uniform float opacity : hint_range(0.5, 1.0) = 1.0;
uniform float edge_light : hint_range(0.0, 0.5) = 0.08;
uniform float brightness : hint_range(0.75, 1.5) = 1.18;
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
void fragment() {
 vec2 uv = (UV - atlas_offset) / atlas_size;
 vec2 p = abs(uv - vec2(0.5)) - vec2(0.5 - corner_ratio);
 float distance = length(max(p, vec2(0.0))) + min(max(p.x,p.y),0.0) - corner_ratio;
 float aa = max(fwidth(distance), 0.001);
 COLOR.rgb = mix(COLOR.rgb, COLOR.rgb * 0.86 + vec3(0.09), softness);
 // Lift midtones while preserving highlights; no landscape bleeds through the art.
 COLOR.rgb = pow(max(COLOR.rgb, vec3(0.0)), vec3(1.0 / brightness));
 // A narrow directional reflection suggests a thin transparent tile.
 float rim = 1.0 - smoothstep(0.0, 0.018, abs(distance));
 float light = mix(0.18, 1.0, clamp(1.0 - uv.y, 0.0, 1.0));
 COLOR.rgb = mix(COLOR.rgb, vec3(0.92, 0.98, 1.0), rim * edge_light * light);
 COLOR.rgb = mix(COLOR.rgb, vec3(1.0, 0.98, 0.88), hit_flash);
 COLOR.a *= opacity * (1.0 - smoothstep(-aa,aa,distance));
}
