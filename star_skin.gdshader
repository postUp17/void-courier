shader_type spatial;

varying vec3 model_position;

void vertex() {
	model_position = VERTEX;
}

void fragment() {
	vec3 grid = model_position * 69.0;
	vec3 cell = floor(grid);
	float random_star = fract(sin(dot(cell, vec3(13.7, 51.3, 77.1))) * 43758.5453);
	float dot_shape = 1.0 - smoothstep(0.10, 0.245, length(fract(grid) - vec3(0.5)));
	float star = dot_shape * step(0.86, random_star);
	ALBEDO = mix(vec3(0.025, 0.034, 0.076), vec3(0.75, 0.88, 1.0), star);
	EMISSION = vec3(0.33, 0.52, 0.90) * star;
	ROUGHNESS = 0.52;
}
