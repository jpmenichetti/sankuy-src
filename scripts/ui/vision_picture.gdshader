shader_type canvas_item;
// The valley from above, seen with the sight of the scale. Green light grows
// from the scale until it fills the screen, a slit like a serpent's pupil opens
// onto the valley, and at the end it closes and the green sinks back. The long
// ridge of hills swells and sinks, threads of grey water run down into the
// valley, and the river turns grey downstream from where they reach it. Lines
// are in shares of the picture (config/pictures.tres).

const int MOST = 16;
uniform sampler2D picture : source_color, filter_linear_mipmap, repeat_disable;
uniform float picture_shape = 1.777; // width / height
uniform vec2 screen_size = vec2(1600.0, 900.0);
uniform vec2 origin = vec2(0.5); // where the scale is on the screen
uniform float grow = 1.0; // the green light
uniform float open = 1.0; // the slit
uniform vec4 green : source_color = vec4(0.35, 0.95, 0.6, 1.0);
uniform vec2 ridge[MOST];
uniform int ridge_count = 0;
uniform float breath_seconds = 6.0;
uniform float breath_size = 0.05;
uniform float ridge_width = 0.09;
const int STREAM_MOST = 32;
uniform vec2 streams[96]; // three lines of STREAM_MOST points
uniform int stream_counts[3];
uniform vec4 stream_color : source_color = vec4(0.5, 0.5, 0.48, 1.0);
uniform float stream_width = 0.005;
uniform float stream_seconds = 4.0; // how long a stream takes to arrive
uniform float stream_stagger_seconds = 0.5; // each starts this long after the last
uniform sampler2D river_mask : hint_default_black, filter_linear, repeat_disable;
const int RIVER_MOST = 32;
uniform vec2 river[RIVER_MOST];
uniform int river_count = 0;
uniform float river_joins[3]; // how far down the river each stream reaches it
uniform float river_arrivals[3]; // when it does
uniform float river_speed = 0.3; // how fast the grey runs downstream
uniform float river_turn_seconds = 0.6;
uniform float seconds = 0.0; // since the slit opened

// The nearest point on a line, and how far along it (0 to 1).
vec3 nearest_ridge(vec2 at) {
	vec3 best = vec3(0.0);
	float least = 1e9;
	for (int i = 0; i < ridge_count - 1; i++) {
		vec2 a = ridge[i];
		vec2 b = ridge[i + 1];
		float t = clamp(dot(at - a, b - a) / max(dot(b - a, b - a), 1e-6), 0.0, 1.0);
		vec2 p = mix(a, b, t);
		float d = distance(at, p);
		if (d < least) {
			least = d;
			best = vec3(p, (float(i) + t) / float(ridge_count - 1));
		}
	}
	return best;
}

// How far down the river a point is, in picture heights.
float down_river(vec2 at) {
	float best = 0.0;
	float least = 1e9;
	float before = 0.0;
	for (int i = 0; i < river_count - 1; i++) {
		vec2 a = river[i];
		vec2 b = river[i + 1];
		float t = clamp(dot(at - a, b - a) / max(dot(b - a, b - a), 1e-6), 0.0, 1.0);
		float d = distance(at, mix(a, b, t));
		if (d < least) {
			least = d;
			best = before + t * distance(a, b);
		}
		before += distance(a, b);
	}
	return best;
}

void fragment() {
	// Fill the screen without stretching the picture.
	float shape = screen_size.x / screen_size.y;
	vec2 uv = UV - 0.5;
	if (shape > picture_shape) { uv.y *= picture_shape / shape; } else { uv.x *= shape / picture_shape; }
	uv *= 1.0 - 0.03 * smoothstep(0.0, 14.0, seconds); // drifting closer
	uv += 0.5;
	vec2 tall = vec2(picture_shape, 1.0);
	vec3 near = nearest_ridge(uv * tall);
	float off = distance(uv * tall, near.xy) / ridge_width;
	float breath = 0.5 - 0.5 * cos((seconds / breath_seconds - near.z * 0.18) * TAU);
	float swell = breath_size * breath * exp(-off * off);
	vec2 at = near.xy / tall + (uv - near.xy / tall) * (1.0 - swell * 3.0) + vec2(0.0, swell * 0.35);
	vec3 color = texture(picture, at).rgb;
	color *= 1.0 + 1.1 * swell;
	float water = texture(river_mask, at).r;
	if (water > 0.01) {
		float along = down_river(at * tall);
		float from = 1e9;
		for (int s = 0; s < 3; s++) {
			if (along >= river_joins[s]) {
				from = min(from, river_arrivals[s] + (along - river_joins[s]) / river_speed);
			}
		}
		float light = dot(color, vec3(0.299, 0.587, 0.114));
		vec3 grey = stream_color.rgb * (0.45 + 1.3 * light);
		color = mix(color, grey, water * smoothstep(from, from + river_turn_seconds, seconds));
	}
	for (int s = 0; s < 3; s++) {
		int count = stream_counts[s];
		float least = 1e9;
		float along = 0.0;
		for (int i = 0; i < count - 1; i++) {
			vec2 a = streams[s * STREAM_MOST + i] * tall;
			vec2 b = streams[s * STREAM_MOST + i + 1] * tall;
			float t = clamp(dot(uv * tall - a, b - a) / max(dot(b - a, b - a), 1e-6), 0.0, 1.0);
			float d = distance(uv * tall, mix(a, b, t));
			if (d < least) {
				least = d;
				along = (float(i) + t) / float(count - 1);
			}
		}
		if (count > 1) {
			float reached = smoothstep(0.0, 1.0, (seconds - float(s) * stream_stagger_seconds) / stream_seconds) * 1.07;
			float ragged = sin(along * 63.0 + float(s)) + 0.6 * sin(along * 141.0 + float(s) * 3.0);
			float wide = stream_width * (0.45 + 0.6 * along) * (1.0 + 0.16 * ragged);
			float there = 1.0 - smoothstep(reached - 0.06, reached, along);
			float here = smoothstep(wide, wide * 0.35, least) * there;
			float bank = smoothstep(wide * 1.7, wide * 0.8, least) * there * (1.0 - water);
			float flow = smoothstep(0.2, 1.0, sin(along * 55.0 - seconds * 3.0 + least * 900.0 + float(s) * 2.0));
			color = mix(color, color * 0.55, bank * 0.7);
			color = mix(color, stream_color.rgb * (0.9 + 0.18 * flow), here * stream_color.a);
		}
	}
	vec2 from_scale = (UV - origin) * vec2(shape, 1.0);
	float radius = grow * (shape + 1.0);
	float lit = grow <= 0.0 ? 0.0 : smoothstep(radius, radius - 0.12, length(from_scale));
	vec2 p = (UV - 0.5) * vec2(shape, 1.0);
	float half_high = mix(0.42, 3.0, open * open * open);
	float half_wide = 3.0 * open * open * max(1.0 - pow(p.y / half_high, 2.0), 0.0);
	float inside = half_wide - abs(p.x);
	float seen = open <= 0.0 ? 0.0 : smoothstep(0.0, 0.015, inside);
	float rim = open <= 0.0 || open >= 1.0 ? 0.0 : exp(-abs(inside) * 40.0) * step(abs(p.y), half_high);
	vec3 glow = green.rgb * (0.75 + 0.2 * exp(-dot(from_scale, from_scale)));
	color = mix(glow, color, seen) + vec3(0.5) * rim;
	COLOR = vec4(color, COLOR.a * lit);
}
