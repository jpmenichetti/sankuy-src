shader_type spatial;
// Water that slides slowly along `flow`: long soft bands, thin light streaks,
// and a paler rim along the banks and stones (painted in `banks`). `grey` turns
// it from its own color to a dull ash color. Opaque, like the ground.

uniform vec3 water_color : source_color = vec3(0.25, 0.45, 0.7);
uniform vec3 grey_color : source_color = vec3(0.5, 0.5, 0.48);
uniform float grey : hint_range(0.0, 1.0) = 0.0;
uniform vec2 flow = vec2(0.0, 0.25);
uniform float streaks = 0.3;
// 1 on land and stones, 0 on water, one pixel per tile.
uniform sampler2D banks : filter_linear, repeat_disable;
uniform vec2 map_size = vec2(1.0);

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

void fragment() {
	vec2 at = world_position.xz;
	float speed = length(flow);
	vec2 along = speed > 0.001 ? flow / speed : vec2(0.0, 1.0);
	vec2 across = vec2(-along.y, along.x);
	// Stretched along the flow, and carried by it.
	vec2 p = vec2(dot(at, across), dot(at, along) - TIME * speed);
	float bands = noise(vec2(p.x * 1.1, p.y * 0.35));
	float ripples = noise(vec2(p.x * 4.5 + bands * 1.5, p.y * 1.1));
	vec3 base = mix(water_color, grey_color, grey);
	vec3 color = base * (0.82 + 0.36 * bands);
	color += smoothstep(0.72, 0.9, ripples) * streaks * mix(1.0, 0.45, grey);
	float rim = texture(banks, at / map_size).r + (ripples - 0.5) * 0.18;
	color = mix(color, base * 1.35 + 0.08, smoothstep(0.3, 0.5, rim) * 0.55);
	ALBEDO = color;
	ROUGHNESS = 0.6;
}
