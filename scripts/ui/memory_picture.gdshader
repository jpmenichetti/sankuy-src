shader_type canvas_item;
// A memory seen through somebody's eyes. The faces stay smudges of color and
// drift out of focus; the edges fade into pale light. Without its picture,
// warm soft shapes stand in.

const int MOST = 16;
uniform sampler2D picture : source_color, filter_linear_mipmap, repeat_disable;
uniform bool has_picture = true;
uniform float picture_shape = 1.777;
uniform vec2 screen_size = vec2(1600.0, 900.0);
uniform vec3 faces[MOST]; // x, y and radius, in shares of the picture's height for the radius
uniform int face_count = 0;
uniform float face_blur = 0.05;
uniform float drift = 0.004;
uniform vec4 light : source_color = vec4(1.0, 0.95, 0.83, 1.0);
uniform float seconds = 0.0;

vec3 soft(vec2 at, float reach) {
	vec3 sum = texture(picture, at).rgb;
	float n = 1.0;
	for (int i = 0; i < 28; i++) {
		float turn = float(i) * 2.39996;
		float far = sqrt((float(i) + 0.5) / 28.0);
		sum += texture(picture, at + vec2(cos(turn) / picture_shape, sin(turn)) * far * reach, reach > 0.0 ? 3.0 : 0.0).rgb;
		n += 1.0;
	}
	return sum / n;
}

vec3 stand_in(vec2 uv) {
	vec3 color = mix(vec3(0.93, 0.8, 0.6), vec3(0.62, 0.5, 0.4), uv.y);
	for (int i = 0; i < 9; i++) {
		vec2 at = vec2(0.1 + 0.1 * float(i), 0.36 + 0.1 * float(i % 2) + 0.006 * sin(seconds + float(i) * 2.0));
		float d = length((uv - at) * vec2(picture_shape, 1.0));
		color = mix(color, vec3(0.8, 0.56, 0.4), smoothstep(0.1, 0.03, d));
		color = mix(color, vec3(0.5, 0.42, 0.33), smoothstep(0.13, 0.05, length((uv - at - vec2(0.0, 0.17)) * vec2(picture_shape, 0.8))));
	}
	return color;
}

void fragment() {
	float shape = screen_size.x / screen_size.y;
	vec2 uv = UV - 0.5;
	if (shape > picture_shape) { uv.y *= picture_shape / shape; } else { uv.x *= shape / picture_shape; }
	uv = uv * (1.0 - 0.02 * smoothstep(0.0, 12.0, seconds)) + 0.5;
	vec3 color;
	if (has_picture) {
		float crowd = smoothstep(0.62, 0.45, uv.y);
		vec2 at = uv + crowd * drift * vec2(sin(seconds * 0.9 + uv.y * 7.0), cos(seconds * 0.7 + uv.x * 9.0));
		float face = 0.0;
		for (int i = 0; i < face_count; i++) {
			float d = length((at - faces[i].xy) * vec2(picture_shape, 1.0)) / faces[i].z;
			face = max(face, smoothstep(1.0, 0.72, d));
		}
		color = soft(at, 0.0035 * crowd * (1.0 + 0.6 * sin(seconds * 0.8)));
		if (face > 0.0) { color = mix(color, soft(at, face_blur), face); }
	} else {
		color = stand_in(uv);
	}
	vec2 edge = abs(UV - 0.5) * 2.0;
	float pale = smoothstep(0.62, 1.12, length(edge * vec2(0.85, 0.85)));
	color = mix(color, light.rgb, clamp(pale + 0.06 + 0.03 * sin(seconds * 0.6), 0.0, 1.0));
	COLOR = vec4(color, COLOR.a);
}
