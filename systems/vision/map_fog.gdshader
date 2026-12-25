shader_type canvas_item;
// The fog over the valley map. `mask` is a small picture, white where the
// map is clear. Its stretched edges are softened a little so a lifted area
// looks like cloud pulled back, not a cut-out.

uniform sampler2D mask : filter_linear, repeat_disable;
uniform vec4 fog_color : source_color = vec4(0.62, 0.6, 0.56, 1.0);
uniform float softness = 0.25;

void fragment() {
	float clear = smoothstep(0.5 - softness, 0.5 + softness, texture(mask, UV).r);
	COLOR = vec4(fog_color.rgb, fog_color.a * (1.0 - clear));
}
