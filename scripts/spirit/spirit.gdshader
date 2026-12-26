shader_type spatial;
// Kalunuyki's spirit: always see-through, dissolving into drifting mist at the
// bottom. Unlit and without fog, so he looks the same in every light, and his
// material has a draw priority above the dimming's, so the cone never touches
// him. The depth test stays on: Ulun is always in front of him.
render_mode unshaded, fog_disabled, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform sampler2D picture : source_color, filter_linear_mipmap, repeat_disable;
uniform float opacity = 0.0;
uniform float mist_share = 0.38;
uniform float mist_speed = 0.25;
uniform bool flipped = false;

// Faces the camera and stays upright, keeping the node's own width and height.
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), MODEL_MATRIX[1], normalize(vec4(cross(INV_VIEW_MATRIX[0].xyz, MODEL_MATRIX[1].xyz), 0.0)), MODEL_MATRIX[3]);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x), mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 at = vec2(flipped ? 1.0 - UV.x : UV.x, UV.y);
	// 0 at the bottom edge, 1 where the mist ends.
	float up = clamp((1.0 - UV.y) / max(mist_share, 0.001), 0.0, 1.0);
	float drift = noise(vec2(UV.x * 7.0, UV.y * 7.0 + TIME * mist_speed * 7.0));
	// The robe sways a little inside the mist.
	at.x += (drift - 0.5) * 0.06 * (1.0 - up);
	vec4 pixel = texture(picture, at);
	float mist = smoothstep(0.0, 1.0, up + (drift - 0.5) * 0.7 * (1.0 - up));
	ALBEDO = pixel.rgb;
	// Blending happens in linear light, where a pale figure over dark ground
	// looks far more solid than its number. The power makes 0.5 look like half.
	ALPHA = pixel.a * mist * pow(opacity, 1.5);
}
