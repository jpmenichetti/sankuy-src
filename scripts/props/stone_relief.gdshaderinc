// Shared by the shrine's stone shaders: soft noise, and a normal bent by a height.

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float rough(vec2 p) {
	return noise(p) * 0.55 + noise(p * 2.1 + 7.3) * 0.3 + noise(p * 4.3 + 1.7) * 0.15;
}

// The normal of a surface raised by `height` tiles, from how both change
// between neighbouring pixels. Needs no tangents.
vec3 bent_normal(vec3 at, vec3 normal, float height) {
	vec3 dx = dFdx(at);
	vec3 dy = dFdy(at);
	vec3 r1 = cross(dy, normal);
	vec3 r2 = cross(normal, dx);
	float det = dot(dx, r1);
	vec3 slope = sign(det) * (dFdx(height) * r1 + dFdy(height) * r2);
	return normalize(abs(det) * normal - slope);
}

vec3 from_three_sides(sampler2D picture, vec3 at, vec3 normal) {
	vec3 share = pow(abs(normal), vec3(4.0));
	share /= share.x + share.y + share.z;
	return texture(picture, at.zy).rgb * share.x + texture(picture, at.xz).rgb * share.y + texture(picture, at.xy).rgb * share.z;
}
