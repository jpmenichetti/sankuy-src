shader_type spatial;
// The stone serpent's skin: overlapping scales cut in stone, with a darker
// diamond pattern along the back. UV is in tiles: x around the body from the
// middle of the back, y along it.

#include "stone_relief.gdshaderinc"

uniform sampler2D stone : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float stone_tiling = 0.25;
uniform vec3 color : source_color = vec3(0.6);
uniform float scale_size = 0.34;
uniform float pattern = 0.4;
uniform float pattern_tiles = 1.9;

varying vec3 world;
varying vec3 world_normal;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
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
	vec2 leaf = scale_at(UV / vec2(scale_size, scale_size * 1.35));
	float worn = rough(world.xz * 2.3 + world.y * 1.9);
	float height = leaf.x * scale_size * 0.45 * mix(0.75, 1.1, worn) + worn * 0.03;
	NORMAL = bent_normal(VERTEX, NORMAL, height);
	vec3 grain = from_three_sides(stone, world * stone_tiling * 1.6, world_normal);
	float bright = mix(0.75, 1.15, dot(grain, vec3(0.333)));
	// Diamonds down the back.
	float along = abs(fract(UV.y / pattern_tiles) - 0.5) * 2.0;
	float diamond = abs(UV.x) / pattern_tiles * 2.4 + along;
	float dark = 1.0 - smoothstep(0.78, 0.86, diamond);
	float rim = smoothstep(0.78, 0.86, diamond) * (1.0 - smoothstep(1.02, 1.1, diamond));
	vec3 skin = color * mix(0.9, 1.1, leaf.y) * bright;
	skin *= 1.0 - pattern * dark + pattern * 0.55 * rim;
	// Dirt and shadow between the scales.
	ALBEDO = skin * mix(0.22, 1.12, smoothstep(0.0, 1.15, leaf.x));
	ROUGHNESS = 1.0;
}
