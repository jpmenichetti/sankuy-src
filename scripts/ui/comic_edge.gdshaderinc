// The uneven, hand-inked edge of a comic frame, and the noise it is made of.

float comic_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float comic_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(comic_hash(cell), comic_hash(cell + vec2(1.0, 0.0)), f.x),
			mix(comic_hash(cell + vec2(0.0, 1.0)), comic_hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

// `rgb` inked near the edge of a frame of `size`, and see-through past it.
vec4 comic_edge(vec3 rgb, vec2 uv, vec2 size, float border, float wobble, vec3 ink, float seed) {
	vec2 p = uv * size;
	vec2 near = min(p, size - p);
	// Each side wanders on its own, along its length.
	float along = near.x < near.y ? p.y + (p.x > size.x * 0.5 ? 311.0 : 0.0) : p.x + (p.y > size.y * 0.5 ? 733.0 : 157.0);
	float cut = (comic_noise(vec2(along / 38.0, seed)) + 0.4 * comic_noise(vec2(along / 9.0, seed + 5.0))) * wobble;
	float d = min(near.x, near.y) - cut;
	float inked = border <= 0.01 ? 0.0 : 1.0 - smoothstep(border - 1.0, border + 1.0, d);
	float alpha = wobble <= 0.01 ? 1.0 : smoothstep(-1.0, 1.0, d);
	return vec4(mix(rgb, ink, inked), alpha);
}
