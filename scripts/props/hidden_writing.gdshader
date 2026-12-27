shader_type spatial;
// The worn wall with hidden writing. `lit` says how much gold light is on each
// strip from left to right; letters show only there. `fill` lets a whole line
// glow, from left to right. The third line is chisel marks and one eye.

const int SAMPLES = 48;
uniform float lit[SAMPLES];
uniform vec3 fill = vec3(0.0);
uniform vec2 size = vec2(10.0, 1.5);
uniform sampler2D stone : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec3 stone_color : source_color = vec3(0.6);
uniform vec3 gold : source_color = vec3(1.0, 0.8, 0.35);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float stroke(vec2 p, vec2 a, vec2 b, float wide) {
	vec2 ab = b - a;
	float t = clamp(dot(p - a, ab) / max(dot(ab, ab), 0.0001), 0.0, 1.0);
	return 1.0 - smoothstep(wide * 0.6, wide, length(p - a - ab * t));
}

float ring(vec2 p, vec2 middle, float radius, float wide) {
	return 1.0 - smoothstep(wide * 0.6, wide, abs(length(p - middle) - radius));
}

// One carved mark in a cell from (0,0) to (1,1), out of a few simple shapes.
float mark(vec2 p, vec2 cell) {
	float wide = 0.075;
	float kind = hash(cell);
	float other = hash(cell + 31.0);
	float ink = stroke(p, vec2(0.5, 0.16), vec2(0.5, 0.84), wide) * step(kind, 0.55);
	ink = max(ink, ring(p, vec2(0.5, 0.36), 0.17, wide) * step(0.35, kind) * step(kind, 0.8));
	ink = max(ink, stroke(p, vec2(0.22, 0.8), vec2(0.78, 0.8), wide) * step(0.5, other));
	ink = max(ink, stroke(p, vec2(0.22, 0.2), vec2(0.5, 0.5), wide) * step(0.72, kind));
	ink = max(ink, stroke(p, vec2(0.78, 0.2), vec2(0.5, 0.5), wide) * step(0.72, kind));
	ink = max(ink, stroke(p, vec2(0.5, 0.5), vec2(0.78, 0.62), wide) * step(other, 0.4));
	ink = max(ink, (1.0 - smoothstep(0.05, 0.08, length(p - vec2(0.24, 0.5)))) * step(other, 0.25));
	return ink;
}

float light_at(float share) {
	float at = clamp(share * float(SAMPLES) - 0.5, 0.0, float(SAMPLES) - 1.001);
	int i = int(at);
	return mix(lit[i], lit[min(i + 1, SAMPLES - 1)], fract(at));
}

void fragment() {
	vec2 at = vec2(UV.x * size.x, UV.y * size.y);
	vec3 wall = stone_color * mix(0.85, 1.1, dot(texture(stone, at * 0.25).rgb, vec3(0.333)));
	float line = min(floor(UV.x * 3.0), 2.0);
	vec2 in_line = vec2(fract(UV.x * 3.0), UV.y);
	// A plain frame around each line.
	vec2 edge = min(in_line, 1.0 - in_line) * vec2(size.x / 3.0, size.y);
	float rim = smoothstep(0.05, 0.08, min(edge.x, edge.y)) * (1.0 - smoothstep(0.10, 0.13, min(edge.x, edge.y)));
	wall *= 1.0 - rim * 0.35;
	vec2 inner = (in_line - vec2(0.09, 0.16)) / vec2(0.82, 0.68);
	bool inside = all(greaterThan(inner, vec2(0.0))) && all(lessThan(inner, vec2(1.0)));
	float ink = 0.0;
	float eye = 0.0;
	float chisel = 0.0;
	if (inside) {
		vec2 grid = inner * vec2(7.0, 2.0);
		vec2 cell = floor(grid) + vec2(line * 17.0, 3.0);
		if (line < 1.5) {
			ink = mark(fract(grid), cell);
		} else {
			// Hacked away: long, uneven cuts over what is left of the marks.
			vec2 p = inner * vec2(size.x / 3.0 * 0.82, size.y * 0.68);
			for (int i = 0; i < 16; i++) {
				float n = float(i);
				vec2 from = vec2(hash(vec2(n, 1.0)) * size.x / 3.0 * 0.8, hash(vec2(n, 2.0)) * size.y * 0.68);
				vec2 reach = vec2(0.28 + 0.3 * hash(vec2(n, 3.0)), -0.22 + 0.5 * hash(vec2(n, 4.0)));
				chisel = max(chisel, stroke(p, from - reach * 0.5, from + reach * 0.5, 0.045));
			}
			vec2 middle = p - vec2(size.x / 3.0 * 0.41, size.y * 0.34);
			float lid = abs(middle.y) - 0.17 * (1.0 - pow(middle.x / 0.36, 2.0));
			eye = (1.0 - smoothstep(0.02, 0.04, abs(lid))) * step(abs(middle.x), 0.37);
			eye = max(eye, 1.0 - smoothstep(0.07, 0.09, length(middle)));
		}
	}
	float seen = light_at(UV.x);
	float amount = line < 0.5 ? fill.x : (line < 1.5 ? fill.y : fill.z);
	float filled = 1.0 - smoothstep(amount * 1.15 - 0.15, amount * 1.15, in_line.x);
	filled *= step(0.001, amount);
	wall *= 1.0 - chisel * 0.55;
	float letters = max(ink, eye * amount) * seen;
	ALBEDO = mix(wall, gold * 0.75, letters * 0.85);
	EMISSION = gold * letters * (line < 1.5 ? mix(0.25, 1.5, filled) : 0.45);
	ROUGHNESS = 1.0;
}
