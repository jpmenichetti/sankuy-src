shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// The soft picture of a person: a blurred, paler copy drawn over the dimming
// wherever the cone does not see. In the far part of a clear daylight view it
// is only blurred, not dimmed.

#include "res://systems/vision/person.gdshaderinc"

uniform float opacity = 0.9;
uniform float paleness = 0.25;
uniform vec3 pale_tone : source_color = vec3(0.78, 0.8, 0.84);
uniform float dimming = 0.25;
uniform vec3 cone_color = vec3(0.85, 0.92, 1.0);
uniform float tint_strength = 0.25;
// The blur's radius, as a share of the picture's height.
uniform float blur_share = 0.045;

const int RINGS = 3;

// A round, bell-shaped blur. Colors count by their alpha, so the empty canvas
// around the figure adds no dark edge.
vec4 blurred(vec2 uv) {
	vec2 size = vec2(textureSize(texture_albedo, 0));
	vec2 radius = blur_share * vec2(size.y / size.x, 1.0);
	vec4 sum = vec4(0.0);
	float total = 0.0;
	for (int ring = 0; ring <= RINGS; ring++) {
		int taps = max(ring * 6, 1);
		float away = float(ring) / float(RINGS);
		float weight = exp(-2.0 * away * away);
		for (int i = 0; i < taps; i++) {
			float turn = TAU * (float(i) + 0.5 * float(ring)) / float(taps);
			// Recolored tap by tap, so blurring never mixes a key color away.
			vec4 tap = picture(uv + vec2(cos(turn), sin(turn)) * radius * away);
			sum += vec4(tap.rgb * tap.a, tap.a) * weight;
			total += weight;
		}
	}
	return vec4(sum.rgb / max(sum.a, 0.0001), sum.a / total);
}

void fragment() {
	vec4 pixel = blurred(UV);
	vec3 color = pixel.rgb * pow(COLOR.rgb, vec3(2.2));
	vec3 outside = mix(color, pale_tone, paleness) * (1.0 - dimming);
	vec3 inside = color * mix(vec3(1.0), cone_color, tint_strength);
	ALBEDO = mix(outside, inside, clear_ground_amount(INV_VIEW_MATRIX));
	ALPHA = pixel.a * (1.0 - seen_amount(INV_VIEW_MATRIX)) * presence * COLOR.a * opacity;
}
