// Shared by the two pictures of a person (people_reveal.gd): the sharp one,
// drawn where the cone sees it, and the soft one over the dimming for the rest.
#include "res://systems/vision/cone_math.gdshaderinc"
#include "res://scripts/npc/villager_palette.gdshaderinc"

uniform sampler2D texture_albedo : source_color, filter_linear_mipmap, repeat_disable;
// The same picture read without blending, so key colors don't mix with others.
uniform sampler2D texture_keys : source_color, filter_nearest;
uniform bool recolor = false;
uniform vec2 feet = vec2(0.0);
uniform float half_width = 0.5;
uniform vec3 walls = vec3(1.0);
// How much of the person is there at all: 0 when too far or behind a wall.
uniform float presence = 1.0;
// Drawn sharp whatever the cone says (someone talking).
uniform bool forced = false;

varying vec3 world_position;

// "Billboard, fixed Y": face the camera, stay upright, keep the width.
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), MODEL_MATRIX[1], normalize(vec4(cross(INV_VIEW_MATRIX[0].xyz, MODEL_MATRIX[1].xyz), 0.0)), MODEL_MATRIX[3]);
	world_position = (INV_VIEW_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec4 picture(vec2 uv) {
	if (!recolor) {
		return texture(texture_albedo, uv);
	}
	vec4 pixel = texture(texture_keys, uv);
	return vec4(recolored(pixel.rgb), pixel.a);
}

float seen_amount(mat4 inv_view) {
	if (forced) {
		return 1.0;
	}
	vec3 forward = -normalize(inv_view[2].xyz);
	return picture_amount(feet, half_width, walls, world_position, forward, normalize(inv_view[0].xz), cone_range);
}

// How much of this point lies on ground that is clear though too far to make
// anyone out (far sight only).
float clear_ground_amount(mat4 inv_view) {
	if (ground_range <= cone_range + 0.01) {
		return 0.0;
	}
	vec3 forward = -normalize(inv_view[2].xyz);
	return picture_amount(feet, half_width, walls, world_position, forward, normalize(inv_view[0].xz), ground_range);
}
