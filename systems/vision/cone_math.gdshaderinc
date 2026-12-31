// The cone as characters' pictures see it, shared by the dimming pass and the
// people shaders. The same math as Visibility.card_amount.
uniform vec2 player_position = vec2(0.0);
uniform float facing = 0.0;
uniform float half_angle = 0.785;
uniform float cone_range = 8.0;
// How far the ground is clear: past cone_range only in daylight's far sight.
uniform float ground_range = 8.0;
uniform float near_radius = 1.0;
uniform float edge_softness = 0.3;
uniform float angle_softness = 0.07;
uniform float card_angle_softness = 0.21;
uniform float card_edge_softness = 0.9;
uniform float card_edge_curve = 1.4;

// How lit a point of an upright picture is. `walls` says whether walls leave
// its left, middle and right in sight.
float picture_amount(vec2 feet, float half_width, vec3 walls, vec3 world, vec3 view_dir, vec2 right, float reach) {
	float near_visible = 1.0 - smoothstep(max(near_radius - edge_softness, 0.0), near_radius, length(feet - player_position));
	vec2 behind = world.xz + view_dir.xz * (world.y / max(-view_dir.y, 0.001));
	vec2 rel = behind - player_position;
	float a = atan(rel.y, rel.x) - facing;
	a = abs(mod(a + PI, TAU) - PI);
	float middle_a = half_angle - angle_softness * 0.5;
	float in_angle = 1.0 - smoothstep(middle_a - card_angle_softness * 0.5, middle_a + card_angle_softness * 0.5 + 0.0001, a);
	float middle_d = reach - edge_softness * 0.5;
	float in_range = 1.0 - smoothstep(middle_d - card_edge_softness * 0.5, middle_d + card_edge_softness * 0.5 + 0.0001, length(rel));
	float side = clamp(dot(world.xz - feet, right) / max(half_width, 0.001), -1.0, 1.0);
	float wall = side < 0.0 ? mix(walls.y, walls.x, -side) : mix(walls.y, walls.z, side);
	return max(pow(in_angle * in_range, card_edge_curve) * wall, near_visible);
}
