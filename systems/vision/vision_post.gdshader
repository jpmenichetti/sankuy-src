shader_type spatial;
render_mode unshaded, fog_disabled;
// Full-screen dimming. A quad parented to the camera covers the view. For
// each pixel the shader finds its spot on the ground from the depth texture
// and decides whether that spot is inside the clear area (the cone cut by
// obstacles, plus a small circle around the player). Inside it tints the
// scene; outside it blurs, dims, pales and drains the color. All values are pushed in by
// vision_system.gd from config/vision.tres; the defaults here are fallbacks.

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec2 player_position = vec2(0.0);
uniform float facing = 0.0;
uniform float half_angle = 0.785;
uniform float cone_range = 8.0;
uniform float near_radius = 1.0;
uniform float wall_bleed = 0.75;
uniform float edge_softness = 0.3;
uniform float angle_softness = 0.07;
uniform float dimming = 0.6;
uniform float desaturation = 0.6;
// How far out of focus the unseen world is, as a mip level of the screen (0 =
// sharp). Close to Ulun it is a share of that, so no bright halo forms around
// him, and it grows to the full level over blur_near_tiles.
uniform float blur_level = 2.0;
uniform float blur_near_share = 0.35;
uniform float blur_near_tiles = 3.0;
// Focus is lost over a wider band than the tint's edge.
uniform float blur_edge_tiles = 1.5;
uniform float blur_edge_angle = 0.21;
// How far the unseen world is lifted toward a pale tone.
uniform float paleness = 0.0;
uniform vec3 pale_tone : source_color = vec3(0.78, 0.8, 0.84);
uniform vec3 cone_color = vec3(0.85, 0.92, 1.0);
uniform float tint_strength = 0.25;
uniform int ray_count = 3;
// Anything higher than this above the floor is a solid (wall, rock, tree).
// Its visibility is decided once per tile so a whole face is lit or dimmed
// together instead of splitting at the cone's edge.
uniform float solid_height = 0.08;
// How far a side face's point is pushed into the solid before finding its tile.
uniform float face_nudge = 0.3;
// When on, a solid is lit or dimmed a whole tile at a time; when off, the
// cone cuts across it at its true angle (the side faces still use the point
// inside the solid so they agree with the top).
uniform bool snap_solids = false;
uniform float distances[256];
// Characters: feet (xyz) and half width of each card; in card_walls, whether
// walls leave its left, middle and right in sight, and its height (below zero:
// always lit).
uniform int card_count = 0;
uniform vec4 card_feet[32];
uniform vec4 card_walls[32];
uniform float card_angle_softness = 0.21;
uniform float card_edge_softness = 0.9;
uniform float card_edge_curve = 1.4;
// How far off its upright plane a pixel may be and still belong to a card.
const float CARD_THICKNESS = 0.08;
const float CARD_FLOOR = 0.02;

void vertex() {
	// Cover the whole screen at the near plane (reverse-Z).
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

// How much of the ground point is seen. `extra_tiles` and `extra_angle` move
// the edges outward and soften them by as much.
float visible_amount(vec2 ground, float extra_tiles, float extra_angle) {
	vec2 rel = ground - player_position;
	float d = length(rel);
	float near_visible = 1.0 - smoothstep(max(near_radius - edge_softness, 0.0), near_radius + extra_tiles + 0.0001, d);
	float a = atan(rel.y, rel.x) - facing;
	a = mod(a + PI, TAU) - PI;
	float in_angle = 1.0 - smoothstep(max(half_angle - angle_softness, 0.0), half_angle + extra_angle + 0.0001, abs(a));
	float t = clamp((a + half_angle) / (2.0 * half_angle), 0.0, 1.0) * float(ray_count - 1);
	int i0 = int(floor(t));
	int i1 = min(i0 + 1, ray_count - 1);
	float ray_distance = mix(distances[i0], distances[i1], t - float(i0));
	if (ray_distance < cone_range - 0.001) {
		ray_distance += wall_bleed;
	}
	float edge = min(ray_distance, cone_range + wall_bleed);
	float in_range = 1.0 - smoothstep(max(edge - edge_softness, 0.0), edge + extra_tiles + 0.0001, d);
	return max(in_angle * in_range, near_visible);
}

// The card the surface point belongs to, or -1.
int card_at(vec3 world, vec2 right, vec2 toward_camera) {
	for (int i = 0; i < card_count; i++) {
		vec2 off = world.xz - card_feet[i].xz;
		float up = world.y - card_feet[i].y;
		if (abs(dot(off, toward_camera)) < CARD_THICKNESS && abs(dot(off, right)) <= card_feet[i].w + CARD_THICKNESS && up > CARD_FLOOR && up <= abs(card_walls[i].w) + CARD_THICKNESS) {
			return i;
		}
	}
	return -1;
}

// The same math as Visibility.card_amount.
float card_amount(int i, vec3 world, vec3 view_dir, vec2 right) {
	if (card_walls[i].w < 0.0) {
		return 1.0;
	}
	vec2 feet = card_feet[i].xz;
	float near_visible = 1.0 - smoothstep(max(near_radius - edge_softness, 0.0), near_radius, length(feet - player_position));
	vec2 behind = world.xz + view_dir.xz * (world.y / max(-view_dir.y, 0.001));
	vec2 rel = behind - player_position;
	float a = atan(rel.y, rel.x) - facing;
	a = abs(mod(a + PI, TAU) - PI);
	float middle_a = half_angle - angle_softness * 0.5;
	float in_angle = 1.0 - smoothstep(middle_a - card_angle_softness * 0.5, middle_a + card_angle_softness * 0.5 + 0.0001, a);
	float middle_d = cone_range - edge_softness * 0.5;
	float in_range = 1.0 - smoothstep(middle_d - card_edge_softness * 0.5, middle_d + card_edge_softness * 0.5 + 0.0001, length(rel));
	float side = clamp(dot(world.xz - feet, right) / max(card_feet[i].w, 0.001), -1.0, 1.0);
	float wall = side < 0.0 ? mix(card_walls[i].y, card_walls[i].x, -side) : mix(card_walls[i].y, card_walls[i].z, side);
	return max(pow(in_angle * in_range, card_edge_curve) * wall, near_visible);
}

// The screen at a mip level, with four taps around the pixel so the low
// levels don't show as blocks.
vec3 blurred(vec2 uv, vec2 pixel, float level) {
	if (level <= 0.0) {
		return textureLod(screen_texture, uv, 0.0).rgb;
	}
	vec2 reach = pixel * exp2(level) * 0.5;
	vec3 sum = textureLod(screen_texture, uv, level).rgb * 2.0;
	sum += textureLod(screen_texture, uv + reach, level).rgb;
	sum += textureLod(screen_texture, uv - reach, level).rgb;
	sum += textureLod(screen_texture, uv + vec2(reach.x, -reach.y), level).rgb;
	sum += textureLod(screen_texture, uv + vec2(-reach.x, reach.y), level).rgb;
	return sum / 6.0;
}

void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).x;
	float visible = 0.0;
	float focus = 0.0;
	float away = 1.0;
	// The camera looks along its own -z.
	vec3 forward = -normalize(INV_VIEW_MATRIX[2].xyz);
	if (depth > 0.0) {
		vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
		vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
		view.xyz /= view.w;
		vec3 world = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
		vec2 ground = world.xz;
		vec2 right = normalize(INV_VIEW_MATRIX[0].xz);
		int card = world.y > CARD_FLOOR ? card_at(world, right, -normalize(forward.xz)) : -1;
		if (card < 0 && world.y > solid_height) {
			// The surface's direction, from how the position changes across the screen.
			vec3 normal = normalize(cross(dFdx(world), dFdy(world)));
			if (dot(normal, CAMERA_DIRECTION_WORLD) > 0.0) {
				normal = -normal; // face the camera
			}
			vec2 inside = world.xz;
			if (abs(normal.y) < 0.5) {
				inside -= normalize(normal.xz + vec2(0.0001)) * face_nudge;
			}
			ground = snap_solids ? floor(inside) + 0.5 : inside;
		}
		if (card < 0) {
			visible = visible_amount(ground, 0.0, 0.0);
			focus = visible_amount(ground, blur_edge_tiles, blur_edge_angle);
		} else {
			visible = card_amount(card, world, forward, right);
			focus = visible;
		}
		away = smoothstep(near_radius, near_radius + blur_near_tiles + 0.0001, length(ground - player_position));
	}
	float level = blur_level * (1.0 - focus) * mix(blur_near_share, 1.0, away);
	vec3 color = blurred(SCREEN_UV, 1.0 / VIEWPORT_SIZE, level);
	vec3 sharp = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;
	float luminance = dot(color, vec3(0.299, 0.587, 0.114));
	vec3 outside = mix(color, vec3(luminance), desaturation) * (1.0 - dimming);
	outside = mix(outside, pale_tone, paleness);
	vec3 inside = sharp * mix(vec3(1.0), cone_color, tint_strength);
	ALBEDO = mix(outside, inside, visible);
}
