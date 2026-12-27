shader_type spatial;
// Old stone with moss growing on it: thick on top, creeping down the sides in
// uneven tongues. Both have the pictures the ground and the walls use.

#include "stone_relief.gdshaderinc"

uniform sampler2D stone : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 stone_color : source_color = vec3(0.86);
uniform vec3 moss_color : source_color = vec3(0.58, 0.9, 0.42);
uniform float stone_tiling = 0.45;
// How much is covered (0 to 1), and how high the top is, in tiles.
uniform float moss = 0.5;
uniform float top = 0.35;

varying vec3 world;
varying vec3 world_normal;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 flat_at = world.xz + world.y * vec2(0.7, -0.6);
	float patches = rough(flat_at * 3.6 + 5.0);
	float below = max(top - world.y, 0.0);
	float tongues = noise(vec2((world.x - world.z) * 9.0, 2.0)) * 0.3;
	float cover = patches + (moss - 0.5) - max(below - tongues * 0.6, 0.0) * 2.2 * (1.0 - step(0.7, world_normal.y));
	float edge = noise(flat_at * 34.0) * 0.12;
	float green = smoothstep(0.47, 0.53, cover + edge - 0.06);
	float rim = green * (1.0 - smoothstep(0.53, 0.63, cover + edge - 0.06));
	vec3 rock = from_three_sides(stone, world * stone_tiling, world_normal) * stone_color * mix(0.85, 1.1, rough(flat_at * 6.0));
	vec3 leaf = from_three_sides(grass, world * 0.8, world_normal) * moss_color * mix(0.75, 1.25, noise(flat_at * 22.0));
	NORMAL = bent_normal(VERTEX, NORMAL, green * 0.02 + green * noise(flat_at * 30.0) * 0.012);
	ALBEDO = mix(rock * (1.0 - 0.25 * smoothstep(0.4, 0.5, cover)), leaf * (1.0 - 0.35 * rim), green);
	ROUGHNESS = 1.0;
}
