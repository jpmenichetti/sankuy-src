shader_type spatial;
// Light that comes out of a crack in stone: a jagged bright line with a soft
// halo. It adds light on top of the dimming when its draw priority is higher.
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 glow_color : source_color = vec4(0.85, 1.0, 0.95, 1.0);
uniform float strength = 1.0;
// The line and the halo, as shares of the picture's width.
uniform float line_width = 0.07;
uniform float halo = 0.5;

float zigzag(float y) {
	float a = abs(fract(y * 2.3 + 0.2) - 0.5) * 2.0;
	float b = abs(fract(y * 6.1) - 0.5) * 2.0;
	return (a - 0.5) * 0.26 + (b - 0.5) * 0.10;
}

void fragment() {
	float away = abs(UV.x - 0.5 - zigzag(UV.y));
	float ends = smoothstep(0.0, 0.18, UV.y) * smoothstep(1.0, 0.82, UV.y);
	float core = smoothstep(line_width * ends, 0.0, away);
	float soft = pow(clamp(1.0 - distance(UV, vec2(0.5)) * 2.0, 0.0, 1.0), 2.0) * halo;
	ALBEDO = glow_color.rgb;
	ALPHA = clamp((core + soft) * strength, 0.0, 1.0);
}
