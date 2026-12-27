shader_type spatial;
// The stone serpent's skin: overlapping scales cut in stone very long ago, with a
// darker diamond pattern along the back. Rain has worn some of it smooth, scales
// have broken off, cracks run across it, and moss and lichen grow on it. UV is in tiles: x around the body from the
// middle of the back, y along it.

#include "stone_relief.gdshaderinc"

uniform sampler2D stone : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float stone_tiling = 0.25;
uniform vec3 color : source_color = vec3(0.6);
uniform float scale_size = 0.34;
uniform float pattern = 0.4;
uniform float pattern_tiles = 1.9;
uniform float age = 0.8;
uniform float moss = 0.5;
uniform vec3 moss_color : source_color = vec3(0.3, 0.36, 0.2);

varying vec3 world;
varying vec3 world_normal;
varying flat float world_seed;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_seed = scale_size * 20.0 + NODE_POSITION_WORLD.y;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// No longer a smooth shape: dents and lumps.
	VERTEX += NORMAL * (rough(world.xz * 1.3 + world.y * vec2(1.1, -0.8)) - 0.55) * 0.14 * age;
}

// 1 in the middle of a long, wandering crack, 0 away from it.
float crack_at(vec2 p, float wide) {
	float bend = rough(p * 0.55 + 3.0) + (noise(p * 5.0) - 0.5) * 0.09;
	float line = 1.0 - smoothstep(0.0, wide, abs(bend - 0.5));
	// Cracks start and stop.
	return line * smoothstep(0.45, 0.6, noise(p * 0.6 + 20.0));
}

// Height of the scale at `p`, and a number that differs from scale to scale.
vec2 scale_at(vec2 p) {
	vec2 best = vec2(0.0);
	for (int i = 0; i < 2; i++) {
		vec2 q = p + vec2(0.5, 0.5) * float(i);
		vec2 cell = floor(q);
		vec2 f = fract(q) - 0.5;
		// A pointed leaf: rounded where it grows, a tip where it ends.
		float reach = 1.0 - (abs(f.x) * 1.25 + abs(f.y) * 0.95) * 1.32;
		float up = smoothstep(0.0, 0.3, reach) * (0.75 + 0.5 * (f.y + 0.5)) + 0.18 * (1.0 - smoothstep(0.0, 0.09, abs(f.x)));
		if (reach > 0.0 && up > best.x) {
			best = vec2(up, hash(cell + float(i) * 31.0));
		}
	}
	return best;
}

void fragment() {
	// A place on the skin; each part of the body starts somewhere else.
	vec2 place = UV + floor(world_seed) * 7.0;
	float broad = rough(place * 0.55 + 11.0);
	float fine = rough(place * 3.1);
	vec2 leaf = scale_at((UV + (vec2(noise(UV * 5.0), noise(UV * 5.0 + 9.0)) - 0.5) * 0.035 * age) / vec2(scale_size, scale_size * 1.35));

	// Rubbed smooth in patches, and here and there a scale has come off whole.
	float smooth_part = smoothstep(0.55, 0.7, broad * 0.75 + fine * 0.25) * age;
	float lost = step(leaf.y, 0.07 * age) * smoothstep(0.1, 0.3, leaf.x);
	float chipped = smoothstep(0.7, 0.78, noise(place * 7.0 + 30.0)) * age;
	float up = leaf.x * mix(1.0, 0.72, smooth_part);
	up = mix(up, 0.12 + fine * 0.2, lost);
	up -= chipped * 0.35 * (1.0 - lost);
	float crack = crack_at(place * 1.1, 0.02) * age;
	float height = up * scale_size * 0.45 + fine * 0.06 - crack * 0.1;

	vec3 grain = from_three_sides(stone, world * stone_tiling * 1.6, world_normal);
	float bright = mix(0.75, 1.15, dot(grain, vec3(0.333)));
	// Diamonds down the back, faded where the stone is worn.
	float along = abs(fract(UV.y / pattern_tiles) - 0.5) * 2.0;
	float diamond = abs(UV.x) / pattern_tiles * 2.4 + along + (fine - 0.5) * 0.25 * age;
	float dark = 1.0 - smoothstep(0.78, 0.86, diamond);
	float rim = smoothstep(0.78, 0.86, diamond) * (1.0 - smoothstep(1.02, 1.1, diamond));
	float left = pattern * (1.0 - 0.5 * smooth_part) * mix(1.0, 0.45 + 0.55 * smoothstep(0.3, 0.6, noise(place * 1.7)), age);
	vec3 skin = color * mix(1.0 - 0.22 * age, 1.0 + 0.16 * age, leaf.y) * bright;
	skin *= 1.0 - left * dark + left * 0.55 * rim;
	// Large stains, brown and grey, and black streaks where the rain runs down.
	skin *= mix(vec3(1.0), mix(vec3(0.66, 0.61, 0.54), vec3(1.12, 1.08, 1.0), smoothstep(0.36, 0.64, broad)), age);
	float steep = 1.0 - smoothstep(0.35, 0.8, world_normal.y);
	float streak = smoothstep(0.52, 0.72, noise(vec2((world.x - world.z) * 4.5, world.y * 0.5))) * steep;
	skin *= 1.0 - 0.28 * streak * age;
	// Dirt and shadow between the scales; bare, paler stone where one broke off.
	vec3 albedo = skin * mix(0.16, 1.14, smoothstep(0.0, 1.05, up + 0.08 * smooth_part));
	// The cut around each scale stays, however worn it is.
	albedo *= mix(0.42, 1.0, smoothstep(0.0, 0.22, leaf.x));
	albedo = mix(albedo, color * bright * 0.62 * mix(0.8, 1.15, fine), lost * 0.85);
	albedo *= 1.0 - 0.8 * crack;
	// Pale lichen in round spots.
	float lichen = smoothstep(0.66, 0.72, noise(place * 3.7 + 50.0) * 0.8 + noise(place * 17.0) * 0.2) * smoothstep(0.45, 0.6, noise(place * 0.8 + 70.0));
	albedo = mix(albedo, vec3(0.62, 0.64, 0.5) * bright * mix(0.85, 1.1, noise(place * 25.0)), lichen * 0.75 * age);
	// Moss: on top, and first in the gaps and the cracks.
	float grows = rough(place * 1.1 + 90.0) + 0.16 * smoothstep(0.1, 0.8, world_normal.y) - 0.42 * min(up, 0.9) + 0.2 * crack + (moss - 0.5) * 0.7;
	float green = smoothstep(0.47, 0.56, grows + (noise(place * 24.0) - 0.5) * 0.12) * step(0.001, moss);
	albedo = mix(albedo, moss_color * mix(0.65, 1.3, noise(place * 19.0)), green * 0.85);
	height += green * (0.03 + 0.02 * noise(place * 26.0));

	NORMAL = bent_normal(VERTEX, NORMAL, height);
	ALBEDO = albedo;
	ROUGHNESS = 1.0;
}
