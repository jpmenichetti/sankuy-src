// A dark room tells a flat picture how bright to be as a screen color
// (dark_pictures.gd), the way a sprite's own color is read. A shader works in
// raw light, so it converts the number first, or it draws far too bright.

float raw_light(float shown) {
	return shown <= 0.04045 ? shown / 12.92 : pow((shown + 0.055) / 1.055, 2.4);
}

// 0 where Ulun's light does not reach, rising to 1 as it comes near.
float within_reach(float shown, float dimmest) {
	return clamp((shown - dimmest) / max(1.0 - dimmest, 0.001), 0.0, 1.0);
}
