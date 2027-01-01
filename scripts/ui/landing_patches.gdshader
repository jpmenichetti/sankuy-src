shader_type canvas_item;
// Drains the color from soft patches of the village painting, with uneven
// edges. Places are shares of the painting, pushed in by landing_picture.gd.

const int MOST = 8;

uniform int count = 0;
// Middle (x, y) and half-size (z, w) of each patch.
uniform vec4 patches[8];
uniform vec3 grey : source_color = vec3(0.62, 0.62, 0.6);
uniform float strength = 0.9;
uniform float unevenness = 0.45;

float noise_at(vec2 at) {
	vec2 cell = floor(at);
	vec2 part = fract(at);
	part = part * part * (3.0 - 2.0 * part);
	vec4 corners = fract(sin(vec4(
			dot(cell, vec2(12.9898, 78.233)), dot(cell + vec2(1.0, 0.0), vec2(12.9898, 78.233)),
			dot(cell + vec2(0.0, 1.0), vec2(12.9898, 78.233)), dot(cell + vec2(1.0, 1.0), vec2(12.9898, 78.233)))) * 43758.5453);
	return mix(mix(corners.x, corners.y, part.x), mix(corners.z, corners.w, part.x), part.y);
}

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	float ragged = (noise_at(UV * vec2(48.0, 27.0)) + 0.5 * noise_at(UV * vec2(110.0, 62.0)) - 0.75) * unevenness;
	float sick = 0.0;
	for (int i = 0; i < min(count, MOST); i++) {
		float away = length((UV - patches[i].xy) / patches[i].zw) + ragged;
		sick = max(sick, 1.0 - smoothstep(0.65, 1.1, away));
	}
	float light = dot(color.rgb, vec3(0.299, 0.587, 0.114));
	color.rgb = mix(color.rgb, grey * (light * 1.6), sick * strength);
	COLOR = color;
}
