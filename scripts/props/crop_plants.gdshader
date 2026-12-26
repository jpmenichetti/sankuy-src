shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
// Upright crop plants: one picture per plant, standing on a raised row, facing
// the camera. Each instance's color tints the picture (green to yellowish) and
// its alpha hides it. Its custom data says how broken up it is: a
// ragged line comes down from the top and nothing above it is drawn. The plants sway a little and lean away from Ulun when he
// walks close. Cut out by ALPHA_SCISSOR (blended alpha is not drawn here).

uniform sampler2D picture : source_color, filter_linear_mipmap;
uniform bool has_picture = false;
uniform vec3 stand_in : source_color = vec3(0.3, 0.6, 0.25);
uniform float sway = 0.03;
uniform float sway_speed = 1.4;
uniform vec3 ulun = vec3(-100.0, 0.0, -100.0);
uniform float push_radius = 0.7;
uniform float push_strength = 0.25;

varying vec4 instance_color;
varying float broken;

void vertex() {
	instance_color = COLOR;
	broken = INSTANCE_CUSTOM.r;
	vec3 base = MODEL_MATRIX[3].xyz;
	float height = 1.0 - UV.y;
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float phase = base.x * 1.7 + base.z * 2.3;
	vec3 offset = vec3(sin(TIME * sway_speed + phase), 0.0, cos(TIME * sway_speed * 0.8 + phase) * 0.6) * sway * height;
	vec2 away = base.xz - ulun.xz;
	float distance_to_ulun = length(away);
	if (distance_to_ulun < push_radius && distance_to_ulun > 0.001) {
		float push = (1.0 - distance_to_ulun / push_radius) * push_strength * height;
		offset.xz += normalize(away) * push;
	}
	world += offset;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	vec4 pixel = has_picture ? texture(picture, UV) : vec4(stand_in, 1.0);
	ALBEDO = pixel.rgb * instance_color.rgb;
	ROUGHNESS = 1.0;
	float ragged = fract(sin(dot(floor(UV * 16.0), vec2(127.1, 311.7))) * 43758.5453) - 0.5;
	if (broken > 0.0 && (1.0 - UV.y) + ragged * 0.3 > 1.15 - broken * 1.3) {
		discard;
	}
	ALPHA = pixel.a * instance_color.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
