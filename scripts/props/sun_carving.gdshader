shader_type spatial;
render_mode unshaded, cull_disabled;
#include "dark_shade.gdshaderinc"
// The sun carving's medallion. The pictures are grey stone; the game adds the
// gold. `fill` (0 to 1) spreads gold from the middle outward over the rays,
// and `eye_open` (0 to 1) swaps in the open-eye picture and lets the eye glow.
// Without pictures, a grey disc with a closed or open eye stands in.

uniform sampler2D closed_tex : source_color, filter_linear_mipmap;
uniform sampler2D open_tex : source_color, filter_linear_mipmap;
uniform bool has_art = false;
uniform float fill : hint_range(0.0, 1.0) = 0.0;
uniform float eye_open : hint_range(0.0, 1.0) = 0.0;
uniform vec3 gold : source_color = vec3(1.0, 0.78, 0.3);
uniform float glow = 2.5;
// How bright the room lets it be (0 to 1), and how much gold an opened eye
// keeps in the dark.
uniform float shade : hint_range(0.0, 1.0) = 1.0;
uniform float eye_keep : hint_range(0.0, 1.0) = 0.35;
// The brightness of a picture Ulun's light does not reach.
uniform float dim : hint_range(0.0, 1.0) = 0.06;

vec4 stand_in(vec2 uv, float open) {
	float d = length(uv - vec2(0.5));
	float disc = 1.0 - smoothstep(0.44, 0.46, d);
	float ring = smoothstep(0.30, 0.32, d) * (1.0 - smoothstep(0.34, 0.36, d));
	float rays = (1.0 - smoothstep(0.0, 0.03, abs(d - (0.33 + 0.07 * sin(atan(uv.y - 0.5, uv.x - 0.5) * 8.0)))));
	vec3 stone = vec3(0.62, 0.60, 0.56) - 0.12 * ring - 0.10 * rays;
	float eye = 1.0 - smoothstep(0.11, 0.12, d);
	float slit = 1.0 - smoothstep(0.015, 0.02, abs(uv.x - 0.5));
	vec3 eye_color = mix(vec3(0.45, 0.43, 0.40), vec3(0.85, 0.83, 0.78), open);
	stone = mix(stone, eye_color, eye);
	stone = mix(stone, vec3(0.2), eye * slit * open);
	return vec4(stone, disc);
}

void fragment() {
	vec2 uv = UV;
	vec4 art;
	if (has_art) {
		art = mix(texture(closed_tex, uv), texture(open_tex, uv), eye_open);
	} else {
		art = stand_in(uv, eye_open);
	}
	float d = length(uv - vec2(0.5)) / 0.5;
	float reach = fill * 1.15;
	float gold_mask = 1.0 - smoothstep(reach - 0.15, reach, d);
	float luma = dot(art.rgb, vec3(0.299, 0.587, 0.114));
	vec3 lit = gold * (0.45 + luma * 1.1);
	vec3 color = mix(art.rgb, lit, gold_mask * step(0.001, fill));
	float eye_zone = 1.0 - smoothstep(0.12, 0.26, d);
	color += gold * glow * 0.25 * eye_zone * eye_open * smoothstep(0.7, 1.0, fill);
	float room = raw_light(shade);
	color *= room;
	// The faint eye is seen only as far as Ulun's light reaches.
	color += gold * raw_light(eye_keep) * within_reach(shade, dim) * (1.0 - room) * eye_zone * eye_open * smoothstep(0.7, 1.0, fill);
	ALBEDO = color;
	ALPHA = art.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
