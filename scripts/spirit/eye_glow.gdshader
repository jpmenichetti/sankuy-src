shader_type spatial;
// The soft light in the sword's eye while Kalunuyki speaks. It adds light on
// top of the dimming (its material has a higher draw priority), so it looks the
// same inside and outside the cone.
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 glow_color : source_color = vec4(1.0, 0.8, 0.35, 1.0);
uniform float strength = 0.0;
// 1: only a ring, around the edge of a stone seen from behind.
uniform float ring = 0.0;

void fragment() {
	float middle = clamp(1.0 - distance(UV, vec2(0.5)) * 2.0, 0.0, 1.0);
	ALBEDO = glow_color.rgb;
	float around = clamp(1.0 - abs(middle - 0.45) * 3.0, 0.0, 1.0);
	float shape = mix(middle * middle, around * around, ring);
	ALPHA = clamp(shape * strength, 0.0, 1.0);
}
