shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;

uniform vec4 blade_color : source_color = vec4(0.33, 0.58, 1.0, 1.0);

void fragment() {
	float center = max(dot(normalize(NORMAL), normalize(VIEW)), 0.0);
	ALBEDO = blade_color.rgb;
	ALPHA = pow(center, 1.35) * 0.38;
}
