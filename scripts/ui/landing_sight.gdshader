shader_type canvas_item;
// Redraws what is behind it: sharp and tinted inside the cone from `apex`,
// blurred, paler and a little less colorful outside. Values are pushed in by
// landing_sight.gd from config/title.tres.

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec2 area = vec2(1280.0, 720.0);
uniform vec2 apex = vec2(320.0, 470.0);
uniform float direction = 0.0;
uniform float half_angle = 0.17;
uniform float edge_angle = 0.09;
uniform float blur_level = 1.8;
uniform float desaturation = 0.15;
uniform float paleness = 0.12;
uniform vec3 pale_tone : source_color = vec3(0.6, 0.65, 0.78);
uniform vec3 tint : source_color = vec3(0.55, 0.78, 1.0);
uniform float tint_strength = 0.2;
uniform float lift = 0.07;

vec3 blurred(vec2 uv, vec2 pixel, float level) {
	vec2 reach = pixel * exp2(level) * 0.5;
	vec3 sum = textureLod(screen_texture, uv, level).rgb * 2.0;
	sum += textureLod(screen_texture, uv + reach, level).rgb;
	sum += textureLod(screen_texture, uv - reach, level).rgb;
	sum += textureLod(screen_texture, uv + vec2(reach.x, -reach.y), level).rgb;
	sum += textureLod(screen_texture, uv + vec2(-reach.x, reach.y), level).rgb;
	return sum / 6.0;
}

void fragment() {
	vec2 rel = UV * area - apex;
	float off = atan(rel.y, rel.x) - direction;
	off = mod(off + PI, TAU) - PI;
	float seen = 1.0 - smoothstep(half_angle - edge_angle, half_angle + edge_angle, abs(off));
	vec3 soft = blurred(SCREEN_UV, SCREEN_PIXEL_SIZE, blur_level);
	float light = dot(soft, vec3(0.299, 0.587, 0.114));
	vec3 outside = mix(mix(soft, vec3(light), desaturation), pale_tone, paleness);
	vec3 sharp = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;
	vec3 inside = sharp * mix(vec3(1.0), tint, tint_strength) + tint * lift;
	COLOR = vec4(mix(outside, inside, seen), 1.0);
}
