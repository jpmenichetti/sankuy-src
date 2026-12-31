shader_type canvas_item;
// The clouds over the valley map. `mask` is white where the map is clear.
// The edge is warped and given round lobes; both only ever add cloud, at most
// `ragged` (a share of the picture's width) into the clear part, so nothing
// outside an area is ever uncovered. Hidden parts are fully opaque.

uniform sampler2D mask : filter_linear, repeat_disable;
uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_clouds = false;
uniform vec4 fog_color : source_color = vec4(0.62, 0.6, 0.56, 1.0);
uniform float aspect = 1.5; // the map's width / height
uniform float softness = 0.25;
uniform float ragged = 0.012;
uniform vec2 sizes = vec2(0.6, 0.43); // each layer's width, as a share of the map's
uniform vec2 speeds = vec2(0.004, 0.007); // map widths a second
uniform float drifted = 0.0; // seconds

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// `p` is measured in map widths both ways.
float open_at(vec2 p) {
	// Starts above the half value: a stretched mask reaches no further out.
	return smoothstep(0.5, 0.5 + softness, texture(mask, vec2(p.x, p.y * aspect)).r);
}

void fragment() {
	vec2 p = vec2(UV.x, UV.y / aspect);
	// A slow bend, so no edge runs straight.
	vec2 warp = vec2(noise(p * 38.0), noise(p * 38.0 + 17.0)) - 0.5;
	float open = min(open_at(p), open_at(p + warp * ragged * 1.4));
	// Round puffs of cloud, centred on hidden spots just outside the edge.
	float cell = ragged * 0.8;
	vec2 base = floor(p / cell);
	float edge = 1.0; // distance to the nearest puff, in map widths
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 at = base + vec2(float(x), float(y));
			vec2 centre = (at + vec2(hash(at), hash(at + 31.0))) * cell;
			if (open_at(centre) < 0.5) {
				edge = min(edge, distance(p, centre) - ragged * mix(0.55, 1.0, hash(at + 7.0)));
			}
		}
	}
	float pixel = fwidth(p.x);
	open *= smoothstep(-pixel, pixel, edge);
	vec3 color = fog_color.rgb;
	if (has_clouds) {
		vec3 a = texture(clouds, p / sizes.x + vec2(drifted * speeds.x / sizes.x, 0.0)).rgb;
		vec3 b = texture(clouds, p / sizes.y + vec2(0.37 + drifted * speeds.y / sizes.y, 0.61)).rgb;
		float over = dot(b - a, vec3(0.299, 0.587, 0.114));
		color = mix(a, b, smoothstep(-0.02, 0.02, over));
		// A thin darker line round the edge, as the clouds are painted.
		color *= mix(0.82, 1.0, smoothstep(0.0, 0.0025, edge));
	}
	COLOR = vec4(color, 1.0 - open);
}
