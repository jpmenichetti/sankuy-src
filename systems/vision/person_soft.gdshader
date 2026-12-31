shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// The soft picture of a person: a blurred, paler copy drawn over the dimming
// wherever the cone does not see. Its picture is already blurred.

#include "res://systems/vision/person.gdshaderinc"

uniform float opacity = 0.9;
uniform float paleness = 0.25;
uniform vec3 pale_tone : source_color = vec3(0.78, 0.8, 0.84);
uniform float dimming = 0.25;

void fragment() {
	vec4 pixel = texture(texture_albedo, UV);
	if (recolor) {
		pixel.rgb = recolored(pixel.rgb);
	}
	ALBEDO = mix(pixel.rgb * pow(COLOR.rgb, vec3(2.2)), pale_tone, paleness) * (1.0 - dimming);
	ALPHA = pixel.a * (1.0 - seen_amount(INV_VIEW_MATRIX)) * presence * COLOR.a * opacity;
}
