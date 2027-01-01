shader_type canvas_item;
// Black. A drop falls, hits dark water and spreads a few rings, slightly grey.

#include "res://scripts/ui/comic_edge.gdshaderinc"

uniform float t = 0.0;
uniform float period = 4.0;
uniform float fall = 0.9;
uniform float alpha = 1.0;
uniform vec2 size = vec2(340.0, 850.0);
uniform float border = 5.0;
uniform float wobble = 3.0;
uniform vec3 ink : source_color = vec3(0.02);

const vec3 GREY = vec3(0.56, 0.58, 0.6);

void fragment() {
	vec2 p = UV * size;
	float water = size.y * 0.72;
	vec2 hit = vec2(size.x * 0.5, water);
	float since = mod(t, period) - fall;
	vec3 rgb = mix(vec3(0.004, 0.006, 0.012), vec3(0.025, 0.045, 0.08), smoothstep(water - 60.0, size.y, p.y));
	if (since < 0.0) {
		float share = mod(t, period) / fall;
		vec2 drop = vec2(hit.x, mix(size.y * 0.12, water, share * share));
		vec2 from = (p - drop) * vec2(1.0, p.y < drop.y ? 0.4 : 1.0);
		rgb = mix(rgb, GREY * 1.25, 1.0 - smoothstep(8.0, 11.0, length(from)));
	} else {
		// Rings, flattened as water seen from above and in front.
		float d = length((p - hit) * vec2(1.0, 3.2));
		for (int i = 0; i < 3; i++) {
			float age = since - float(i) * 0.35;
			if (age > 0.0) {
				float ring = 1.0 - smoothstep(1.5, 5.0, abs(d - age * size.x * 0.28));
				rgb = mix(rgb, GREY, ring * clamp(1.0 - age / 2.4, 0.0, 1.0));
			}
		}
		rgb = mix(rgb, GREY, (1.0 - smoothstep(0.0, 40.0, d)) * clamp(1.0 - since, 0.0, 1.0));
	}
	vec4 edged = comic_edge(rgb, UV, size, border, wobble, ink, 4.0);
	COLOR = vec4(edged.rgb, edged.a * alpha);
}
