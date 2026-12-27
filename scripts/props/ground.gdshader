shader_type spatial;
// The floor: grass with large soft tints, and over it the paths, trails, worn
// earth and soil painted in the map's mask (see ground.gd), their edges made
// wavy. Opaque and lit like any surface.

uniform sampler2D mask : filter_linear, repeat_disable;
uniform sampler2D grass_picture : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_picture : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D soil_picture : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec3 grass_color : source_color = vec3(1.0);
uniform vec3 path_color : source_color = vec3(1.0);
uniform vec3 soil_color : source_color = vec3(1.0);
uniform vec3 grey_soil_color : source_color = vec3(0.58, 0.56, 0.52);
uniform vec2 map_size = vec2(1.0);
uniform float tiling = 0.25;
uniform float waviness = 0.12;
uniform float softness = 0.12;
uniform float tint_strength = 0.12;
uniform float tint_size = 6.0;
// How much drier or greener this map's grass is (0 to 1).
uniform float dryness = 0.0;
uniform float greenness = 0.0;
// The grey ground around the old stones; strength 0 means none.
uniform vec2 grey_centre = vec2(0.0);
// Half the size of a grey rectangle; zero for a circle.
uniform vec2 grey_half = vec2(0.0);
uniform float grey_radius = 0.0;
uniform float grey_falloff = 1.0;
uniform float grey_dry_reach = 8.0;
uniform vec3 grey_color : source_color = vec3(0.6, 0.58, 0.53);
uniform float grey_strength = 0.0;
// How clearly dead grass and dust show on the grey; 0 is one flat color.
uniform float grey_texture = 0.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

// How light a picture is here compared with its own average (1 = average).
float relief(sampler2D picture, vec2 uv) {
	const vec3 weights = vec3(0.299, 0.587, 0.114);
	return dot(texture(picture, uv).rgb, weights) / max(dot(textureLod(picture, uv, 12.0).rgb, weights), 0.01);
}

// Cracks of dried earth: 1 on a crack, 0 on the plates between them.
float cracks(vec2 p, float width) {
	vec2 cell = floor(p);
	vec2 f = p - cell;
	vec2 to_nearest = vec2(0.0);
	float best = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 step_to = vec2(float(x), float(y));
			vec2 to = step_to + vec2(hash(cell + step_to), hash(cell + step_to + 57.0)) * 0.8 + 0.1 - f;
			if (dot(to, to) < best) {
				best = dot(to, to);
				to_nearest = to;
			}
		}
	}
	float border = 8.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 step_to = vec2(float(x), float(y));
			vec2 to = step_to + vec2(hash(cell + step_to), hash(cell + step_to + 57.0)) * 0.8 + 0.1 - f;
			vec2 between = to - to_nearest;
			if (dot(between, between) > 0.0001) {
				border = min(border, dot(0.5 * (to + to_nearest), normalize(between)));
			}
		}
	}
	return 1.0 - smoothstep(width * 0.4, width, border);
}

// Small fans of dead grass, drawn as strokes that point up on the screen.
float straw(vec2 p) {
	vec2 cell = floor(p);
	float ink = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 here = cell + vec2(float(x), float(y));
			if (hash(here + 91.0) < 0.25) {
				continue;
			}
			vec2 foot = here + 0.2 + 0.6 * vec2(hash(here + 5.0), hash(here + 13.0));
			float tall = mix(0.28, 0.5, hash(here + 29.0));
			for (int k = -1; k <= 1; k++) {
				float turn = -2.356 + float(k) * 0.55 + (hash(here + 41.0) - 0.5) * 0.4;
				vec2 along = vec2(cos(turn), sin(turn));
				vec2 from_foot = p - foot;
				float up = clamp(dot(from_foot, along) / tall, 0.0, 1.0);
				float off = length(from_foot - along * up * tall);
				float wide = mix(0.05, 0.015, up);
				ink = max(ink, 1.0 - smoothstep(wide * 0.6, wide, off));
			}
		}
	}
	return ink;
}

float edge(float value) {
	return smoothstep(0.5 - softness, 0.5 + softness, value);
}

void fragment() {
	vec2 at = world_position.xz;
	vec2 uv = at * tiling;
	vec2 wave = vec2(noise(at * 3.1), noise(at * 3.1 + 17.0)) - 0.5;
	wave += (vec2(noise(at * 9.0 + 5.0), noise(at * 9.0 + 31.0)) - 0.5) * 0.4;
	vec4 painted = texture(mask, (at + wave * waviness * 2.0) / map_size);

	float light = noise(at / tint_size) - 0.5;
	float dry = smoothstep(0.5, 0.85, noise(at / tint_size * 1.7 + 40.0));
	vec3 color = texture(grass_picture, uv).rgb * grass_color;
	color *= 1.0 + light * 2.0 * tint_strength;
	// Drier toward the old stones, until the grass meets the grey.
	float away = length(max(abs(at - grey_centre) - grey_half, 0.0));
	float grey_edge = grey_radius + max(grey_falloff, 0.01);
	float toward_grey = grey_strength > 0.0 ? 1.0 - smoothstep(grey_edge, grey_edge + grey_dry_reach, away) : 0.0;
	float parched = dry * tint_strength * 4.0 + dryness * (0.6 + 0.8 * noise(at * 0.9 + 7.0)) + toward_grey * 0.7;
	color = mix(color, color * vec3(1.18, 1.04, 0.72), clamp(parched, 0.0, 1.0));
	color = mix(color, color * vec3(0.84, 1.14, 0.82), greenness);

	vec3 earth = texture(soil_picture, uv).rgb * soil_color;
	float value = dot(earth, vec3(0.299, 0.587, 0.114));
	vec3 ash = mix(vec3(value) * vec3(1.12, 1.02, 0.86), grey_soil_color, 0.45);
	color = mix(color, mix(earth, ash, painted.a), edge(painted.b));
	// The grey lies over grass and soil, and under paths and trails.
	float grey = (1.0 - smoothstep(grey_radius, grey_edge, away)) * grey_strength;
	// One grey, but never one surface: cracked earth in big and small plates,
	// rippled silt and dead grass, each fading into the next.
	if (grey > 0.0) {
		float ragged = (noise(at * 2.7 + 3.0) - 0.5) * 0.3;
		float dust = smoothstep(0.40, 0.54, noise(at * 0.45 + 23.0) + ragged);
		float silt = smoothstep(0.38, 0.54, noise(at * 0.38 + 71.0) - ragged) * (1.0 - dust);
		float small = smoothstep(0.45, 0.6, noise(at * 0.3 + 131.0) + ragged);
		float mottle = (noise(at * 1.6 + 9.0) - 0.5) * 0.10 + (noise(at * 6.0 + 2.0) - 0.5) * 0.07;
		// Soft painted blotches, dark and pale, with a clear side to them.
		mottle -= smoothstep(0.55, 0.62, noise(at * vec2(1.1, 1.5) + wave * 0.6 + 47.0)) * 0.10;
		mottle += smoothstep(0.6, 0.66, noise(at * vec2(1.5, 1.0) + wave * 0.6 + 83.0)) * 0.08;
		float thin = 0.02 + 0.055 * noise(at * 1.9 + 11.0);
		float lines = mix(cracks(at * 1.1 + wave * 0.35, thin), cracks(at * 2.3 + wave * 0.5, thin * 1.6), small) * smoothstep(0.25, 0.8, dust);
		float earthy = (relief(path_picture, uv) - 1.0) * 1.6 + 0.07 - lines * 0.24;
		float rippled = (relief(soil_picture, vec2(uv.y, -uv.x) * 0.8 + wave * 0.02) - 1.0) * 0.95;
		float grassy = (relief(grass_picture, uv * 1.5) - 1.0) * 2.4;
		// Pale and dark strokes, so the grass shows on any grey around it.
		float strokes = straw(at * 2.1) * (noise(at * 1.3 + 61.0) > 0.5 ? 0.26 : -0.3) * (1.0 - dust) * (1.0 - silt * 0.75);
		float surface = mix(mix(grassy, rippled, silt), earthy, dust) + strokes + mottle;
		vec3 dead = grey_color * max(1.0 + (surface + light * 0.2) * grey_texture, 0.2);
		vec3 warmth = mix(vec3(0.97, 1.0, 1.0), vec3(1.07, 1.0, 0.88), clamp(dust * 0.7 + strokes * 2.0 + noise(at * 0.21 + 3.0) * 0.5, 0.0, 1.0));
		dead *= mix(vec3(1.0), warmth, min(grey_texture, 1.0));
		color = mix(color, dead, grey);
	}
	color = mix(color, earth * 1.08, edge(painted.g) * (1.0 - edge(painted.b)));
	color = mix(color, texture(path_picture, uv).rgb * path_color, edge(painted.r));
	ALBEDO = color;
	ROUGHNESS = 1.0;
}
