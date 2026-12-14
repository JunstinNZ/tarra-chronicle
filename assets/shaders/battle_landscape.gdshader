shader_type canvas_item;
render_mode unshaded;
uniform vec4 board_rect = vec4(0.03,0.19,0.94,0.70);
uniform float outside_brightness : hint_range(0.1,1.0) = 0.32;
uniform float battlefield_brightness : hint_range(0.5,1.2) = 0.94;
void fragment() {
	vec4 art = texture(TEXTURE, UV);
	vec2 end = board_rect.xy + board_rect.zw;
	float inside = step(board_rect.x,SCREEN_UV.x)*step(board_rect.y,SCREEN_UV.y)*step(SCREEN_UV.x,end.x)*step(SCREEN_UV.y,end.y);
	float light = mix(outside_brightness,battlefield_brightness,inside);
	COLOR = vec4(art.rgb * light,art.a);
}
