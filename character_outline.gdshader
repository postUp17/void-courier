shader_type spatial;
render_mode unshaded, cull_front;

void vertex() {
	VERTEX += NORMAL * 0.023;
}

void fragment() {
	ALBEDO = vec3(0.025, 0.025, 0.045);
}
