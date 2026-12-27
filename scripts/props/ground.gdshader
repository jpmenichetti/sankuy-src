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
// Cracks, dead grass and noise (see tools/make_grey_ground.gd).
uniform sampler2D grey_picture : hint_default_white, filter_linear_mipmap, repeat_enable;
// How light the grass, path and soil pictures are on average.
uniform vec3 picture_averages = vec3(1.0);

// Patches that are still green, around resting stones.
const int MAX_GREEN_SPOTS = 4;
uniform vec2 green_spots[MAX_GREEN_SPOTS];
uniform int green_count = 0;
uniform float green_radius = 1.7;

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
float relief(sampler2D picture, vec2 uv, float average) {
	return dot(texture(picture, uv).rgb, vec3(0.299, 0.587, 0.114)) / max(average, 0.01);
}

// Soft noise like `noise`, read from the picture.
float spots(vec2 p) {
	return texture(grey_picture, p / 32.0).b;
}

// Cracks of dried earth: 1 on a crack, 0 on the plates between them.
float cracks(vec2 p, float width) {
	return 1.0 - smoothstep(width * 0.4, width, texture(grey_picture, p / 12.0).r * 0.5);
}

// How far a point is from the nearest green patch's middle, as a share of its
// size. Big and small bends keep it from being a circle.
float green_distance(vec2 at, vec2 wave) {
	float nearest = 1000.0;
	for (int i = 0; i < green_count; i++) {
		nearest = min(nearest, distance(at, green_spots[i]));
	}
	if (nearest > green_radius * 2.0) {
		return 2.0;
	}
	return nearest / max(green_radius, 0.01) + (noise(at * 1.1 + 19.0) - 0.5) * 0.7 + wave.x * 0.35;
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
	// Green in the middle, then a rim of dry grass, then the grey.
	float from_green = green_distance(at, wave);
	float green = 1.0 - smoothstep(0.6, 0.95, from_green);
	color = mix(color, color * vec3(1.18, 1.04, 0.72), clamp(parched, 0.0, 1.0) * (1.0 - green));
	color = mix(color, color * vec3(0.84, 1.14, 0.82), max(greenness, green));

	vec3 earth = texture(soil_picture, uv).rgb * soil_color;
	float value = dot(earth, vec3(0.299, 0.587, 0.114));
	vec3 ash = mix(vec3(value) * vec3(1.12, 1.02, 0.86), grey_soil_color, 0.45);
	color = mix(color, mix(earth, ash, painted.a), edge(painted.b));
	// The grey lies over grass and soil, and under paths and trails.
	float grey = (1.0 - smoothstep(grey_radius, grey_edge, away)) * grey_strength * smoothstep(0.85, 1.15, from_green);
	// One grey, but never one surface: cracked earth in big and small plates,
	// rippled silt and dead grass, each fading into the next.
	if (grey > 0.0) {
		float ragged = (spots(at * 2.7 + 3.0) - 0.5) * 0.3;
		float dust = smoothstep(0.40, 0.54, spots(at * 0.45 + 23.0) + ragged);
		float silt = smoothstep(0.38, 0.54, spots(at * 0.38 + 71.0) - ragged) * (1.0 - dust);
		float small = smoothstep(0.45, 0.6, spots(at * 0.3 + 131.0) + ragged);
		float mottle = (spots(at * 1.6 + 9.0) - 0.5) * 0.10 + (spots(at * 6.0 + 2.0) - 0.5) * 0.07;
		// Soft painted blotches, dark and pale, with a clear side to them.
		mottle -= smoothstep(0.55, 0.62, spots(at * vec2(1.1, 1.5) + wave * 0.6 + 47.0)) * 0.10;
		mottle += smoothstep(0.6, 0.66, spots(at * vec2(1.5, 1.0) + wave * 0.6 + 83.0)) * 0.08;
		float thin = 0.02 + 0.055 * spots(at * 1.9 + 11.0);
		float lines = mix(cracks(at * 1.1 + wave * 0.35, thin), cracks(at * 2.3 + wave * 0.5, thin * 1.6), small) * smoothstep(0.25, 0.8, dust);
		float earthy = (relief(path_picture, uv, picture_averages.y) - 1.0) * 0.8 + 0.07 - lines * 0.24;
		float rippled = (relief(soil_picture, vec2(uv.y, -uv.x) * 0.8 + wave * 0.02, picture_averages.z) - 1.0) * 0.4;
		float grassy = (relief(grass_picture, uv * 1.5, picture_averages.x) - 1.0) * 0.9;
		// Pale and dark strokes, so the grass shows on any grey around it.
		float strokes = texture(grey_picture, at * 2.1 / 16.0).g * (spots(at * 1.3 + 61.0) > 0.5 ? 0.26 : -0.3) * (1.0 - dust) * (1.0 - silt * 0.75);
		float surface = mix(mix(grassy, rippled, silt), earthy, dust) + strokes + mottle;
		vec3 dead = grey_color * max(1.0 + (surface + light * 0.2) * grey_texture, 0.2);
		vec3 warmth = mix(vec3(0.97, 1.0, 1.0), vec3(1.07, 1.0, 0.88), clamp(dust * 0.7 + strokes * 2.0 + spots(at * 0.21 + 3.0) * 0.5, 0.0, 1.0));
		dead *= mix(vec3(1.0), warmth, min(grey_texture, 1.0));
		color = mix(color, dead, grey);
	}
	color = mix(color, earth * 1.08, edge(painted.g) * (1.0 - edge(painted.b)));
	color = mix(color, texture(path_picture, uv).rgb * path_color, edge(painted.r));
	ALBEDO = color;
	ROUGHNESS = 1.0;
}
