shader_type spatial;
render_mode cull_disabled;
// Children's chalk on an old wall. The picture shows chalk on a plain grey
// wall; only the chalk is drawn, so the game's own stones show between the
// lines. It leaves gaps in the joints. It is solid grains, not see-through: the
// dimming would paint over see-through things.

#include "stone_relief.gdshaderinc"

uniform sampler2D drawing : source_color, filter_linear_mipmap;
uniform sampler2D stone : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float stone_tiling = 0.25;
// The quad's size in tiles, the part of the picture it shows from top to bottom,
// and how far each line of chalk spreads.
uniform vec2 size = vec2(4.0, 0.9);
uniform vec2 shown = vec2(0.0, 1.0);
uniform float spread = 0.011;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Grey of the wall's brightness is wall: chalk is colored, white or black.
float ink_of(vec3 c) {
	float most = max(c.r, max(c.g, c.b));
	float least = min(c.r, min(c.g, c.b));
	float ink = smoothstep(0.1, 0.22, most - least);
	ink = max(ink, smoothstep(0.62, 0.8, least));
	return max(ink, 1.0 - smoothstep(0.12, 0.2, most));
}

void fragment() {
	// The thickest chalk nearby, so thin lines are as fat as a real piece of chalk.
	vec2 at = vec2(UV.x, mix(shown.x, shown.y, UV.y));
	vec2 reach = spread / size * vec2(1.0, shown.y - shown.x);
	vec3 chalk = texture(drawing, at).rgb;
	float ink = ink_of(chalk);
	for (int i = 0; i < 12; i++) {
		float turn = float(i) * 0.5236;
		vec3 near = texture(drawing, at + vec2(cos(turn), sin(turn)) * reach * (i % 2 == 0 ? 1.0 : 0.55)).rgb;
		float more = ink_of(near);
		if (more > ink) {
			ink = more;
			chalk = near;
		}
	}
	// The same stones as on the wall behind it.
	float grain = dot(texture(stone, world.xy * stone_tiling).rgb, vec3(0.333));
	float joint = smoothstep(0.1, 0.26, grain);
	float grit = noise(world.xy * 75.0) * 0.6 + noise(world.xy * 150.0) * 0.4;
	if (ink * mix(0.45, 1.0, joint) < 0.08 + grit * 0.62) {
		discard;
	}
	ALBEDO = chalk * mix(0.85, 1.2, smoothstep(0.1, 0.6, grain));
	ROUGHNESS = 1.0;
}
