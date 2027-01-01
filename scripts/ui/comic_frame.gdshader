shader_type canvas_item;
// One painted frame of the comic: cropped to fill its shape, drifting, its
// colour drained by the grey and its lamp put out.

#include "res://scripts/ui/comic_edge.gdshaderinc"

uniform sampler2D picture : source_color, filter_linear_mipmap, repeat_disable;
// The share of the picture the frame shows, before the zoom.
uniform vec2 cover = vec2(1.0);
uniform float zoom = 1.0;
uniform vec2 pan = vec2(0.0);
uniform float alpha = 1.0;
// In page units.
uniform vec2 origin = vec2(0.0);
uniform vec2 size = vec2(100.0);
uniform float border = 5.0;
uniform float wobble = 3.0;
uniform vec3 ink : source_color = vec3(0.02);
uniform float seed = 1.0;
uniform vec2 drain_from = vec2(0.0);
uniform float drain_radius = 0.0;
// Corners of the lamp's window, in shares of the picture.
uniform vec4 lamp = vec4(0.0);
uniform float lamp_out = 0.0;

void fragment() {
	vec2 shown = cover / zoom;
	vec2 room = (vec2(1.0) - shown) * 0.5;
	vec2 uv = (UV - 0.5) * shown + 0.5 + clamp(pan, -room, room);
	vec3 rgb = texture(picture, uv).rgb;
	if (lamp_out > 0.0) {
		vec2 inside = smoothstep(lamp.xy - 0.0012, lamp.xy, uv) * (1.0 - smoothstep(lamp.zw, lamp.zw + 0.0012, uv));
		rgb = mix(rgb, rgb * vec3(0.2, 0.17, 0.28), inside.x * inside.y * lamp_out);
	}
	if (drain_radius > 0.0) {
		vec2 at = origin + UV * size;
		float d = distance(at, drain_from) + (comic_noise(at / 45.0) - 0.5) * 110.0 + (comic_noise(at / 11.0) - 0.5) * 30.0;
		float grey = 1.0 - smoothstep(drain_radius - 45.0, drain_radius, d);
		float light = dot(rgb, vec3(0.299, 0.587, 0.114));
		rgb = mix(rgb, vec3(light) * vec3(1.06, 1.05, 1.02), grey);
	}
	vec4 edged = comic_edge(rgb, UV, size, border, wobble, ink, seed);
	COLOR = vec4(edged.rgb, edged.a * alpha);
}
