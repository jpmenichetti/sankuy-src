shader_type spatial;
// The scale in its basin: the grey burns off in uneven patches from the middle,
// with a bright edge, and the clean scale shows behind it.
render_mode unshaded, cull_disabled, shadows_disabled;
#include "dark_shade.gdshaderinc"

uniform sampler2D clouded : source_color, filter_linear_mipmap;
uniform sampler2D bright : source_color, filter_linear_mipmap;
uniform float clean : hint_range(0.0, 1.0) = 0.0;
// How bright the room lets it be.
uniform float shade : hint_range(0.0, 1.0) = 1.0;
uniform vec4 edge_color : source_color = vec4(0.85, 1.0, 0.8, 1.0);

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec4 grey = texture(clouded, UV);
	vec4 jade = texture(bright, UV);
	float place = noise(UV * 7.0) * 0.45 + noise(UV * 19.0) * 0.15 + distance(UV, vec2(0.5)) * 0.6;
	float burnt = clean * 1.25 - 0.08 - place;
	float gone = smoothstep(0.0, 0.03, burnt);
	vec4 color = mix(grey, jade, clean >= 1.0 ? 1.0 : gone);
	float edge = clean > 0.0 && clean < 1.0 ? smoothstep(0.07, 0.0, abs(burnt)) : 0.0;
	ALBEDO = mix(color.rgb * raw_light(shade), edge_color.rgb, edge);
	ALPHA = color.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
