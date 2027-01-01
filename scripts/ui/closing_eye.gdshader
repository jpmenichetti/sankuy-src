shader_type canvas_item;
// Black outside a wedge from `apex` that closes like an eye. At `amount` 1
// everything is black. With `wedge` false it is a plain fade.

uniform vec2 area = vec2(1280.0, 720.0);
uniform vec2 apex = vec2(320.0, 470.0);
uniform float direction = 0.0;
uniform float amount = 0.0;
uniform float edge_angle = 0.12;
uniform bool wedge = true;

void fragment() {
	float black = amount;
	if (wedge) {
		vec2 rel = UV * area - apex;
		float off = abs(mod(atan(rel.y, rel.x) - direction + PI, TAU) - PI);
		float open = mix(PI, -edge_angle, amount);
		black = smoothstep(open, open + edge_angle, off);
		if (amount >= 1.0) {
			black = 1.0;
		}
	}
	COLOR = vec4(0.0, 0.0, 0.0, black);
}
