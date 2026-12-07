shader_type spatial;

varying vec3 surface_position;

float cloud_noise(vec3 point) {
	vec3 cell = floor(point);
	vec3 part = fract(point);
	vec3 blend = part * part * (3.0 - 2.0 * part);
	float base = dot(cell, vec3(1.0, 57.0, 113.0));
	vec4 low = fract(sin(base + vec4(0.0, 1.0, 57.0, 58.0)) * 43758.5453);
	vec4 high = fract(sin(base + vec4(113.0, 114.0, 170.0, 171.0)) * 43758.5453);
	vec4 layers = mix(low, high, blend.z);
	return mix(mix(layers.x, layers.y, blend.x), mix(layers.z, layers.w, blend.x), blend.y);
}

void vertex() {
	surface_position = VERTEX;
}

void fragment() {
	vec3 globe = normalize(surface_position);
	float turbulence = cloud_noise(globe * vec3(5.0, 13.0, 5.0));
	float wisps = cloud_noise(globe * vec3(11.0, 38.0, 11.0));
	float stripe = sin(globe.y * 49.0 + turbulence * 4.0 + wisps);
	float clouds = clamp(stripe * 0.22 + turbulence * 0.56 + wisps * 0.22, 0.0, 1.0);
	vec3 rust = vec3(0.41, 0.16, 0.088);
	vec3 cream = vec3(0.78, 0.53, 0.31);
	ALBEDO = mix(rust, cream, clouds);
	float rim = pow(1.0 - max(dot(normalize(NORMAL), normalize(VIEW)), 0.0), 4.0);
	EMISSION = vec3(0.27, 0.13, 0.052) * rim;
	ROUGHNESS = 0.88;
}
