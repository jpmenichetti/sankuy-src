shader_type canvas_item;
// The last frame: the game itself, seen small. The same scale both ways, cut
// around the middle of the screen, so nothing is stretched and a frame that
// fills the screen shows the game exactly as it is.

#include "res://scripts/ui/comic_edge.gdshaderinc"

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
// The frame's middle and its size, in shares of the screen.
uniform vec2 middle = vec2(0.5);
uniform vec2 share = vec2(1.0);
// In screen units.
uniform vec2 size = vec2(100.0);
uniform float border = 5.0;
uniform float wobble = 3.0;
uniform vec3 ink : source_color = vec3(0.02);
uniform float alpha = 1.0;

void fragment() {
	float scale = max(share.x, share.y);
	vec2 at = (SCREEN_UV - middle) / scale + 0.5;
	vec4 edged = comic_edge(texture(screen, at).rgb, UV, size, border, wobble, ink, 12.0);
	COLOR = vec4(edged.rgb, edged.a * alpha);
}
