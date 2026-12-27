shader_type spatial;
// The old wall with hidden writing: dressed stone blocks with the marks cut
// into them. `lit` says how much gold light is on each strip from left to
// right; the marks show only there. `fill` lets a whole line glow, from left to
// right. The third line is hacked away, except for one eye. Everything is a
// height, so the cuts catch light on one side and lie in shadow on the other.

#include "stone_relief.gdshaderinc"

const int SAMPLES = 48;
uniform float lit[SAMPLES];
uniform vec3 fill = vec3(0.0);
uniform vec2 size = vec2(10.0, 1.5);
uniform sampler2D stone : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float stone_tiling = 0.25;
uniform vec3 stone_color : source_color = vec3(0.6);
uniform vec3 gold : source_color = vec3(1.0, 0.8, 0.35);

// How deep a stroke `d` away from its middle is cut: a V with a worn edge.
float cut(float d, float wide) {
	return 1.0 - smoothstep(wide * 0.15, wide, d);
}

float to_line(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	return length(p - a - ab * clamp(dot(p - a, ab) / max(dot(ab, ab), 0.0001), 0.0, 1.0));
}

float to_box(vec2 p, vec2 half_size) {
	vec2 d = abs(p) - half_size;
	return abs(length(max(d, 0.0)) + min(max(d.x, d.y), 0.0));
}

// How far `p` (-1 to 1) is from the strokes of picture `kind`: shapes the
// priests cut everywhere, not letters.
float picture(vec2 p, int kind) {
	float d = 9.0;
	if (kind == 0) { // A square spiral, as on the guardians.
		d = min(to_line(p, vec2(-0.7, -0.7), vec2(-0.7, 0.7)), to_line(p, vec2(-0.7, 0.7), vec2(0.7, 0.7)));
		d = min(d, min(to_line(p, vec2(0.7, 0.7), vec2(0.7, -0.45)), to_line(p, vec2(0.7, -0.45), vec2(-0.2, -0.45))));
		d = min(d, min(to_line(p, vec2(-0.2, -0.45), vec2(-0.2, 0.2)), to_line(p, vec2(-0.2, 0.2), vec2(0.25, 0.2))));
	} else if (kind == 1) { // The sun.
		d = abs(length(p) - 0.36);
		float turn = 0.7853982;
		float a = mod(atan(p.y, p.x) + turn * 0.5, turn) - turn * 0.5;
		d = min(d, to_line(length(p) * vec2(cos(a), sin(a)), vec2(0.58, 0.0), vec2(0.88, 0.0)));
	} else if (kind == 2) { // A serpent.
		d = abs(p.y - 0.42 * sin(p.x * 5.2)) * 0.62;
		d = max(d, abs(p.x) - 0.8);
		d = min(d, length(p - vec2(0.82, -0.28)) - 0.1);
	} else if (kind == 3) { // Stairs up to a temple.
		d = min(to_line(p, vec2(-0.85, -0.7), vec2(0.85, -0.7)), to_line(vec2(abs(p.x), p.y), vec2(0.85, -0.7), vec2(0.85, -0.25)));
		d = min(d, min(to_line(vec2(abs(p.x), p.y), vec2(0.85, -0.25), vec2(0.5, -0.25)), to_line(vec2(abs(p.x), p.y), vec2(0.5, -0.25), vec2(0.5, 0.2))));
		d = min(d, min(to_line(vec2(abs(p.x), p.y), vec2(0.5, 0.2), vec2(0.2, 0.2)), to_line(vec2(abs(p.x), p.y), vec2(0.2, 0.2), vec2(0.2, 0.7))));
		d = min(d, to_line(p, vec2(-0.2, 0.7), vec2(0.2, 0.7)));
	} else if (kind == 4) { // Water: three waves.
		float y = p.y + 0.12 * sin(p.x * 9.0);
		d = min(abs(y), min(abs(y - 0.5), abs(y + 0.5))) * 0.8;
		d = max(d, abs(p.x) - 0.8);
	} else if (kind == 5) { // A scale inside a scale.
		vec2 q = vec2(p.x + p.y, p.x - p.y) * 0.7071;
		d = min(to_box(q, vec2(0.55)), to_box(q, vec2(0.24)));
	} else { // A moon over a seed.
		d = max(abs(length(p - vec2(0.0, 0.1)) - 0.62), -(p.y + 0.05));
		d = min(d, abs(length(p + vec2(0.0, 0.4)) - 0.2));
	}
	return d;
}

float light_at(float share) {
	float at = clamp(share * float(SAMPLES) - 0.5, 0.0, float(SAMPLES) - 1.001);
	int i = int(at);
	return mix(lit[i], lit[min(i + 1, SAMPLES - 1)], fract(at));
}

// The wall at `at` (tiles from its lower left corner): x is how deep the stone
// itself is cut there, y how deep the hidden marks are, z how deep the eye is.
vec3 depth_at(vec2 at) {
	float part = size.x / 3.0;
	float line = clamp(floor(at.x / part), 0.0, 2.0);
	vec2 p = vec2(at.x - line * part, at.y);
	// The hand that held the chisel was not steady.
	vec2 wobble = vec2(noise(at * 9.0), noise(at * 9.0 + 40.0)) - 0.5;
	vec2 q = p + wobble * 0.035;
	float wear = rough(at * 5.0);
	float depth = (wear - 0.5) * 0.35;
	// Pits and chips.
	depth += smoothstep(0.7, 0.82, noise(at * 11.0 + 3.0)) * 0.5;
	// The joints between the blocks: one under each line's edge, and a long one.
	float joint = min(abs(q.x), abs(part - q.x));
	joint = min(joint, abs(q.y - 0.115));
	depth += cut(joint, 0.035 + 0.03 * wear) * 1.3;
	// A groove all around the line, broken where the edge has chipped off.
	vec2 middle = vec2(part * 0.5, size.y * 0.54);
	vec2 field = vec2(part * 0.5 - 0.17, size.y * 0.46 - 0.15);
	float frame = cut(to_box(q - middle, field), 0.035) * smoothstep(0.24, 0.36, noise(at * 3.1 + 11.0));
	depth += frame * 0.9;
	// A crack across.
	float crack = abs(at.x - 0.62 * size.x + (at.y - 0.6) * 0.5 + (noise(at * 6.0) - 0.5) * 0.3 + (noise(at * 21.0) - 0.5) * 0.07);
	depth += cut(crack, 0.022) * 0.9;

	float marks = 0.0;
	vec2 cells = vec2(5.0, 2.0);
	vec2 inner = (q - middle + field * 0.93) / (field * 1.86);
	if (all(greaterThan(inner, vec2(0.0))) && all(lessThan(inner, vec2(1.0)))) {
		vec2 cell = floor(inner * cells);
		vec2 spot = (fract(inner * cells) - 0.5) * field * 1.86 / cells;
		int kind = int(mod(cell.x * 3.0 + cell.y * 5.0 + line * 2.0, 7.0));
		// 0.2 tiles is half a picture.
		marks = cut(picture(spot / 0.2, kind) * 0.2, 0.034);
	}
	float eye = 0.0;
	if (line > 1.5) {
		// Hacked away: blows of a chisel, close together and mostly one way.
		float gouge = 0.0;
		vec2 grid = p * vec2(4.2, 5.0);
		for (int i = 0; i < 9; i++) {
			vec2 cell = floor(grid) + vec2(float(i % 3) - 1.0, float(i / 3) - 1.0);
			vec2 blow = (cell + 0.2 + 0.6 * vec2(hash(cell), hash(cell + 9.0))) / vec2(4.2, 5.0);
			float turn = -0.75 + 0.9 * (hash(cell + 17.0) - 0.5) + step(0.8, hash(cell + 5.0)) * 1.5;
			vec2 r = mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * (q - blow);
			// Deep and wide where the blow landed, running out to a point.
			float reach = 0.13 + 0.12 * hash(cell + 23.0);
			float wide = 0.05 * (1.0 - smoothstep(-0.6, 1.0, r.x / reach));
			float hit = cut(abs(r.y), max(wide, 0.001)) * step(abs(r.x), reach);
			gouge = max(gouge, hit * (0.7 + 0.6 * hash(cell + 3.0)));
		}
		vec2 room = field - abs(p - middle);
		gouge *= smoothstep(-0.02, 0.05, min(room.x, room.y));
		depth += gouge * 1.7;
		vec2 e = q - middle;
		float lid = abs(e.y) - 0.2 * (1.0 - pow(e.x / 0.42, 2.0));
		eye = cut(abs(lid), 0.035) * step(abs(e.x), 0.43);
		eye = max(eye, cut(abs(length(e) - 0.09), 0.035));
		marks *= 0.3 * (1.0 - min(gouge, 1.0));
	}
	return vec3(depth, marks, eye);
}

void fragment() {
	vec2 at = vec2(UV.x, 1.0 - UV.y) * size;
	float line = min(floor(UV.x * 3.0), 2.0);
	float along = fract(UV.x * 3.0);
	float seen = light_at(UV.x);
	float amount = line < 0.5 ? fill.x : (line < 1.5 ? fill.y : fill.z);
	vec3 weight = vec3(1.0, 1.5 * seen, 1.6 * seen * amount);
	const float STEP = 0.012;
	vec3 here = depth_at(at);
	float depth = dot(here, weight);
	vec2 slope = vec2(dot(depth_at(at + vec2(STEP, 0.0)), weight), dot(depth_at(at + vec2(0.0, STEP)), weight)) - depth;
	// Light from the upper left, as in the game's drawings.
	float shade = clamp(dot(slope, vec2(-0.6, 0.8)) * 1.1, -0.55, 0.6);
	vec3 grain = texture(stone, vec2(at.x, -at.y) * stone_tiling * 0.45).rgb;
	// Each block has its own tone.
	float tone = 0.94 + 0.12 * hash(vec2(line, step(0.115, at.y)));
	vec3 wall = stone_color * tone * mix(0.62, 1.12, dot(grain, vec3(0.333))) * mix(0.82, 1.1, rough(at * 2.0));
	wall *= (1.0 + shade) * (1.0 - 0.5 * clamp(depth, 0.0, 1.4));
	float filled = 1.0 - smoothstep(amount * 1.15 - 0.15, amount * 1.15, along);
	filled *= step(0.001, amount);
	float letters = max(here.y, here.z * amount) * seen;
	// The gold gathers at the bottom of the cuts.
	float deep = smoothstep(0.35, 1.0, letters);
	ALBEDO = mix(wall, gold * 0.6, deep * 0.7);
	EMISSION = gold * deep * (line < 1.5 ? mix(0.5, 1.6, filled) : 0.5);
	ROUGHNESS = 1.0;
}
