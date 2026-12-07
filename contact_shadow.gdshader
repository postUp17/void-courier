shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

void fragment() {
	float distance_from_center = length((UV - vec2(0.5)) * 2.0);
	ALBEDO = vec3(0.04, 0.025, 0.065);
	ALPHA = 0.33 * (1.0 - smoothstep(0.1, 1.0, distance_from_center));
}
