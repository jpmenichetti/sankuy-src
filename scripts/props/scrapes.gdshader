shader_type spatial;
render_mode cull_disabled;
// Marks torn into stone, on a strip: UV.x runs along it (0 to 1), UV.y across.
// `long` and `wide` are its size in tiles. Dragged: many uneven scratches that
// start, stop and wander, in a trail of rubbed-off dust. Cut (`blade` 1): one
// deep, sharp slash with chipped edges. Drawn as solid grains, not see-through:
// the dimming would paint over see-through things.

#include "stone_relief.gdshaderinc"

uniform float long = 4.0;
uniform float wide = 0.8;
uniform float blade = 0.0;
uniform float seed = 0.0;
uniform vec3 dark : source_color = vec3(0.16, 0.14, 0.13);
uniform vec3 dust : source_color = vec3(0.62, 0.58, 0.52);

void fragment() {
	float x = UV.x * long;
	float y = (UV.y - 0.5) * wide;
	// The whole trail sways, as something heavy pulled in jerks.
	y += (noise(vec2(x * 0.9 + seed, 3.0)) - 0.5) * wide * 0.3;
	float ends = smoothstep(0.0, 0.12, UV.x) * (1.0 - smoothstep(0.8, 1.0, UV.x));
	float side = 1.0 - smoothstep(0.2, 0.48, abs(y) / wide);
	float cutting = 0.0;
	float bright = 0.0;
	float shown = 0.0;
	if (blade < 0.5) {
		for (int i = 0; i < 11; i++) {
			float n = float(i) + seed * 13.0;
			float at = (hash(vec2(n, 1.0)) - 0.5) * wide * 0.62;
			at += (noise(vec2(x * (0.7 + hash(vec2(n, 2.0))), n * 5.0)) - 0.5) * 0.16;
			at += (noise(vec2(x * 7.0, n * 3.0)) - 0.5) * 0.02;
			float heavy = noise(vec2(x * 1.3 + n * 7.0, n));
			float half_wide = mix(0.004, 0.026, heavy * hash(vec2(n, 4.0)) * 1.6);
			float here = smoothstep(0.38, 0.55, heavy);
			float d = abs(y - at);
			cutting = max(cutting, (1.0 - smoothstep(half_wide * 0.5, half_wide + 0.006, d)) * here * mix(0.5, 1.0, hash(vec2(n, 6.0))));
			bright = max(bright, (1.0 - smoothstep(0.0, 0.014, abs(y - at - half_wide - 0.012))) * here);
		}
		float rubbed = smoothstep(0.42, 0.72, rough(vec2(x * 2.2 + seed, y * 6.0)));
		float trail = rubbed * side * ends * 0.38;
		cutting *= ends * smoothstep(0.2, 0.42, noise(vec2(x * 11.0, y * 30.0)) + 0.18);
		bright *= ends * 0.45;
		float cover = max(cutting * 0.9, max(bright, trail));
		ALBEDO = mix(dust, dark, clamp(cutting * 1.4, 0.0, 1.0));
		shown = cover;
	} else {
		float thin = sin(clamp(UV.x, 0.0, 1.0) * PI);
		float chip = (noise(vec2(x * 14.0 + seed, 1.0)) - 0.5) * 0.02;
		float half_wide = (0.03 + chip) * thin;
		float d = y;
		cutting = 1.0 - smoothstep(half_wide * 0.6, half_wide + 0.008, abs(d));
		bright = 1.0 - smoothstep(0.0, 0.022, abs(d - half_wide - 0.012));
		ALBEDO = mix(dust * 1.15, dark * 0.7, cutting);
		shown = max(cutting * 0.95, bright * 0.7 * thin);
	}
	float grit = noise(vec2(x, y) * 80.0) * 0.6 + noise(vec2(x, y) * 160.0 + 9.0) * 0.4;
	if (shown < 0.12 + grit * 0.7) {
		discard;
	}
	ROUGHNESS = 1.0;
}
