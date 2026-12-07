shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;

uniform bool fractured = false;
uniform bool brittle = false;
uniform float warning_flash = 0.0;
uniform float crack_progress = 0.0;
uniform vec2 outline_half_size = vec2(0.0);
uniform float curve_radius = 0.0;
uniform float curve_center = 0.0;
uniform vec2 fracture_sites[14];
uniform vec4 ink : source_color = vec4(0.025, 0.035, 0.070, 1.0);
uniform vec4 ceramic : source_color = vec4(0.29, 0.37, 0.49, 1.0);

varying vec3 panel_position;
varying float panel_top;
varying float panel_seed;

vec2 cell_offset(vec2 cell) {
	vec2 keys = vec2(dot(cell, vec2(127.1, 311.7)), dot(cell, vec2(269.5, 183.3)));
	return fract(sin(keys) * 43758.5453);
}

float fracture_lines(vec2 field) {
	vec2 cell = floor(field);
	vec2 local = fract(field);
	float closest = 8.0;
	float second_closest = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 neighbor = vec2(float(x), float(y));
			vec2 site = neighbor + cell_offset(cell + neighbor) - local;
			float distance_squared = dot(site, site);
			if (distance_squared < closest) {
				second_closest = closest;
				closest = distance_squared;
			} else {
				second_closest = min(second_closest, distance_squared);
			}
		}
	}
	return 1.0 - smoothstep(0.002, 0.035, second_closest - closest);
}

float slab_seams(vec2 surface) {
	vec2 point = surface / (2.0 * outline_half_size) + 0.5;
	vec2 nearest = fracture_sites[0];
	float nearest_squared = dot(point - nearest, point - nearest);
	for (int i = 1; i < 14; i++) {
		vec2 offset = point - fracture_sites[i];
		float distance_squared = dot(offset, offset);
		if (distance_squared < nearest_squared) {
			nearest = fracture_sites[i];
			nearest_squared = distance_squared;
		}
	}
	float edge = 1.0;
	for (int i = 0; i < 14; i++) {
		vec2 separation = fracture_sites[i] - nearest;
		float span = length(separation);
		if (span > 0.00001) {
			edge = min(edge, dot((fracture_sites[i] + nearest) * 0.5 - point, separation) / span);
		}
	}
	float width = 0.006 + 0.005 * crack_progress;
	float feather = clamp(fwidth(edge), 0.001, 0.008);
	return 1.0 - smoothstep(max(0.0, width - feather), width + feather, edge);
}

void vertex() {
	panel_position = VERTEX;
	if (curve_radius > 0.0) {
		vec2 ring = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xy;
		float angle = atan(ring.x, -ring.y);
		panel_position.x = (mod(angle - curve_center + PI, TAU) - PI) * curve_radius;
	}
	panel_top = NORMAL.y;
	panel_seed = MODEL_MATRIX[3].z * 0.19;
	VERTEX += NORMAL * 0.004;
}

void fragment() {
	if (panel_top < 0.5) {
		discard;
	}
	vec2 surface = panel_position.xz;
	float haze = smoothstep(22.0, 91.0, -VERTEX.z);
	vec3 tint = ink.rgb;
	float coverage = haze * 0.68;
	if (fractured) {
		vec2 field = surface * vec2(1.18, 1.72) + vec2(panel_seed, -panel_seed);
		field += 0.09 * sin(field.yx * 5.3 + field * 8.0);
		float veins = fracture_lines(field * (brittle ? 1.36 : 1.0));
		float branching = 0.0;
		if (crack_progress > 0.0) {
			branching = fracture_lines(field * 2.21 + vec2(1.37, -0.72)) * crack_progress;
		}
		float seams = 0.0;
		if (brittle && outline_half_size.x > 0.0) {
			seams = slab_seams(surface);
		}
		float shading = (brittle ? 0.29 : 0.31) * veins + seams * 0.94 + branching * 0.47 + haze * 0.51;
		tint = mix(ceramic.rgb, ink.rgb, clamp(shading, 0.0, 1.0));
		tint *= 1.0 + warning_flash * 0.34;
		if (outline_half_size.x > 0.0) {
			vec2 edge = outline_half_size - abs(surface);
			float distance_to_edge = min(edge.x, edge.y);
			float feather = clamp(fwidth(distance_to_edge), 0.006, 0.045);
			float border = 1.0 - smoothstep(0.115 - feather, 0.115 + feather, distance_to_edge);
			tint = mix(tint, ink.rgb, border);
		}
		coverage = 0.97;
	}
	ALBEDO = tint;
	ALPHA = coverage;
}
