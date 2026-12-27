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
	color = mix(color, grey_color, grey);
	color = mix(color, earth * 1.08, edge(painted.g) * (1.0 - edge(painted.b)));
	color = mix(color, texture(path_picture, uv).rgb * path_color, edge(painted.r));
	ALBEDO = color;
	ROUGHNESS = 1.0;
}
