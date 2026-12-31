shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
// Swaps a villager's flat key green (#4E9A4A) and key blue (#3D6FB6) for a
// palette, keeping the shading. The sprite hands its picture in as
// `texture_albedo`. Mirrors crowd_recolor.gd.

uniform sampler2D texture_albedo : source_color, filter_nearest;
#include "res://scripts/npc/villager_palette.gdshaderinc"

// A sprite with its own shader does not turn to face the camera by itself, so
// do what "billboard, fixed Y" does: face the camera, stay upright, and keep
// the sprite's own width.
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), MODEL_MATRIX[1], normalize(vec4(cross(INV_VIEW_MATRIX[0].xyz, MODEL_MATRIX[1].xyz), 0.0)), MODEL_MATRIX[3]);
}

void fragment() {
	vec4 pixel = texture(texture_albedo, UV);
	ALBEDO = recolored(pixel.rgb);
	ALPHA = pixel.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
