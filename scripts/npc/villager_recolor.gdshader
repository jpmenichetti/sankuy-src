shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
// Swaps a villager's flat key green (#4E9A4A) and key blue (#3D6FB6) for a
// palette, keeping the shading. The sprite hands its picture in as
// `texture_albedo`. Mirrors crowd_recolor.gd.

uniform sampler2D texture_albedo : source_color, filter_nearest;
uniform vec4 palette_green : source_color = vec4(0.3, 0.6, 0.3, 1.0);
uniform vec4 palette_blue : source_color = vec4(0.25, 0.43, 0.7, 1.0);
uniform float tolerance = 0.18;

const vec3 KEY_GREEN = vec3(0.3059, 0.6039, 0.2902);
const vec3 KEY_BLUE = vec3(0.2392, 0.4353, 0.7137);

// A sprite with its own shader does not turn to face the camera by itself, so
// do what "billboard, fixed Y" does: face the camera, stay upright, and keep
// the sprite's own width.
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), MODEL_MATRIX[1], normalize(vec4(cross(INV_VIEW_MATRIX[0].xyz, MODEL_MATRIX[1].xyz), 0.0)), MODEL_MATRIX[3]);
}

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

float saturation(vec3 c) {
	float high = max(c.r, max(c.g, c.b));
	return high <= 0.0 ? 0.0 : (high - min(c.r, min(c.g, c.b))) / high;
}

float hue(vec3 c) {
	float high = max(c.r, max(c.g, c.b));
	float span = high - min(c.r, min(c.g, c.b));
	if (span < 0.0001) {
		return 0.0;
	}
	float h;
	if (high == c.r) {
		h = mod((c.g - c.b) / span, 6.0);
	} else if (high == c.g) {
		h = (c.b - c.r) / span + 2.0;
	} else {
		h = (c.r - c.g) / span + 4.0;
	}
	return h / 6.0;
}

float hue_apart(float a, float b) {
	float apart = abs(a - b);
	return min(apart, 1.0 - apart);
}

void fragment() {
	vec4 pixel = texture(texture_albedo, UV);
	vec3 color = pixel.rgb;
	// The pictures are stored in sRGB; compare in the same space as the keys.
	vec3 srgb = pow(color, vec3(1.0 / 2.2));
	// Every shade of the key green or blue (by hue) takes the palette color.
	if (saturation(srgb) >= 0.25) {
		float h = hue(srgb);
		if (hue_apart(h, hue(KEY_GREEN)) <= tolerance) {
			srgb = clamp(palette_green.rgb * (luma(srgb) / luma(KEY_GREEN)), 0.0, 1.0);
			color = pow(srgb, vec3(2.2));
		} else if (hue_apart(h, hue(KEY_BLUE)) <= tolerance) {
			srgb = clamp(palette_blue.rgb * (luma(srgb) / luma(KEY_BLUE)), 0.0, 1.0);
			color = pow(srgb, vec3(2.2));
		}
	}
	ALBEDO = color;
	ALPHA = pixel.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
