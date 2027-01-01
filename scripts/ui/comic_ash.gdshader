shader_type canvas_item;
// The grey leaking across the gaps between the frames.

#include "res://scripts/ui/comic_edge.gdshaderinc"

uniform vec2 size = vec2(1600.0, 900.0);
uniform vec2 from = vec2(800.0, 450.0);
uniform float radius = 0.0;
uniform float alpha = 1.0;

void fragment() {
	vec2 p = UV * size;
	float veins = comic_noise(p / 60.0) * 0.6 + comic_noise(p / 17.0) * 0.4;
	float d = distance(p, from) + (veins - 0.5) * 220.0;
	float reached = radius <= 0.0 ? 0.0 : 1.0 - smoothstep(radius - 80.0, radius, d);
	// Fades out before the edge of the page, so no rectangle shows.
	vec2 near = min(p, size - p);
	float inside = smoothstep(0.0, 60.0, min(near.x, near.y));
	COLOR = vec4(vec3(0.5, 0.49, 0.47), reached * inside * smoothstep(0.3, 0.8, veins) * 0.55 * alpha);
}
