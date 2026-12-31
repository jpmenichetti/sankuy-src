shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
// The sharp picture of a person: only the pixels the cone sees are drawn,
// dithered across its soft edge.

#include "res://systems/vision/person.gdshaderinc"

void fragment() {
	vec4 pixel = picture(UV);
	if (pixel.a < 0.5) {
		discard;
	}
	float keep = presence * COLOR.a;
	if (!IN_SHADOW_PASS) {
		keep *= seen_amount(INV_VIEW_MATRIX);
	}
	// Interleaved gradient noise: an even, still dither.
	float noise = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (keep <= (IN_SHADOW_PASS ? 0.5 : noise)) {
		discard;
	}
	ALBEDO = pixel.rgb * pow(COLOR.rgb, vec3(2.2));
}
