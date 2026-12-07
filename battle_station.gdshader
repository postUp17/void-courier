shader_type spatial;
render_mode unshaded;

const vec3 dish_axis = vec3(0.07, 0.30, 0.951);

varying vec3 sphere_direction;

float cell_hash(vec2 point) {
	return fract(sin(dot(point, vec2(31.47, 173.19))) * 43758.5453);
}

void vertex() {
	sphere_direction = normalize(VERTEX);
	float dish_distance = distance(sphere_direction, dish_axis);
	float dish = 1.0 - smoothstep(0.065, 0.275, dish_distance);
	float trench = 1.0 - smoothstep(0.019, 0.035, abs(sphere_direction.y + 0.05));
	VERTEX *= 1.0 - dish * 0.109 - trench * 0.027;
}

void fragment() {
	vec3 sphere = normalize(sphere_direction);
	float dish_distance = distance(sphere, dish_axis);
	float dish = 1.0 - smoothstep(0.225, 0.272, dish_distance);
	float rim = smoothstep(0.244, 0.263, dish_distance) *
		(1.0 - smoothstep(0.264, 0.280, dish_distance));
	float equator = abs(sphere.y + 0.05);
	float trench = 1.0 - smoothstep(0.022, 0.034, equator);
	float longitude = atan(sphere.x, sphere.z);
	vec2 plates = vec2(longitude * 10.5, sphere.y * 17.0);
	plates.x += 0.5 * mod(floor(plates.y), 2.0);
	vec2 cell = fract(plates);
	float joints = 1.0 - step(0.094, min(cell.x, cell.y));
	float panel = cell_hash(floor(plates));
	float light = max(dot(sphere, normalize(vec3(-0.64, 0.67, 0.54))), 0.0);
	float hull_light = 0.31 + light * 0.57;
	vec3 steel = vec3(0.39, 0.44, 0.50) * (0.82 + 0.26 * panel);
	steel *= hull_light * (1.0 - joints * 0.33) * (1.0 - trench * 0.79);
	float windows = step(0.77, fract(longitude * 145.0)) * trench;
	float focus = 1.0 - smoothstep(0.012, 0.029, dish_distance);
	vec3 dish_color = vec3(0.07, 0.09, 0.11) +
		vec3(0.15, 0.18, 0.20) * dish_distance;
	ALBEDO = mix(steel, dish_color, dish) + vec3(0.22, 0.25, 0.29) * rim * hull_light;
	ALBEDO += vec3(0.43, 0.58, 0.69) * windows * 0.32;
	ALBEDO += vec3(0.25, 0.68, 0.35) * focus;
}
