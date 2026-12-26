shader_type spatial;
render_mode cull_disabled;
// A tree crown: the leaf picture (or a flat color) seen from above, lit like
// any surface, with a small sway that grows with height. `tint` varies each
// tree's green; `sway` is 0 for a tree that does not move.

uniform sampler2D leaves : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_picture = false;
uniform vec3 tint : source_color = vec3(0.25, 0.5, 0.25);
uniform float tiling = 1.0;
uniform float sway = 0.03;
uniform float sway_speed = 1.2;
// How faded the crown is (0 to 1), by dithering: set by fadeable.gd.
uniform float fade = 0.0;

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float phase = world.x * 0.7 + world.z * 0.9;
	VERTEX.x += sin(TIME * sway_speed + phase) * sway * (VERTEX.y + 0.5);
	VERTEX.z += cos(TIME * sway_speed * 0.8 + phase) * sway * 0.6 * (VERTEX.y + 0.5);
}

void fragment() {
	// Loose leaves are seen from both sides and lit the same way from each.
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	vec3 color = tint;
	if (has_picture) {
		vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		color = texture(leaves, world.xz * tiling + vec2(world.y * 0.5)).rgb * tint * 1.8;
	}
	ALBEDO = color * COLOR.rgb;
	ROUGHNESS = 1.0;
	ALPHA = 1.0 - fade;
	ALPHA_HASH_SCALE = 1.0;
}
