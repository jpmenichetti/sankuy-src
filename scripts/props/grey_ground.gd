extends MeshInstance3D
## The grey, dry ground inside the ring of old stones. A flat sheet just above
## the grass that is solid grey near the centre and fades out over `falloff`
## tiles. A rectangle (the hole of the stairs) is left uncovered.

const CODE := """
shader_type spatial;
render_mode cull_disabled;
uniform vec2 centre;
uniform float radius;
uniform float falloff;
uniform vec4 colour : source_color;
uniform float strength;
uniform vec2 hole_min;
uniform vec2 hole_max;
varying vec3 world_pos;
void vertex() { world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = world_pos.xz;
	if (p.x > hole_min.x && p.x < hole_max.x && p.y > hole_min.y && p.y < hole_max.y) { discard; }
	float d = distance(p, centre);
	float a = (1.0 - smoothstep(radius, radius + max(falloff, 0.01), d)) * strength;
	ALBEDO = colour.rgb;
	ROUGHNESS = 1.0;
	ALPHA = a;
}
"""

var centre := Vector2.ZERO
var radius := 5.0
var falloff := 4.0


## `hole` is a Rect2 in tile coordinates left uncovered (size zero for none).
func setup(grey: Dictionary, config: Resource, hole: Rect2) -> void:
	name = "GreyGround"
	centre = Vector2(grey["center"]) + Vector2(0.5, 0.5)
	radius = grey["radius"]
	falloff = grey["falloff"]
	var extent: float = (radius + falloff) * 2.0
	var plane := PlaneMesh.new()
	plane.size = Vector2(extent, extent)
	mesh = plane
	position = Vector3(centre.x, 0.004, centre.y)
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = CODE
	material.shader = shader
	material.set_shader_parameter("centre", centre)
	material.set_shader_parameter("radius", radius)
	material.set_shader_parameter("falloff", falloff)
	material.set_shader_parameter("colour", config.grey_ground_color)
	material.set_shader_parameter("strength", config.grey_ground_strength)
	material.set_shader_parameter("hole_min", hole.position)
	material.set_shader_parameter("hole_max", hole.end)
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## How grey the ground is at a point (tile coordinates), 0 to 1 times the
## strength. The shader does the same math.
func coverage_at(point: Vector2, strength: float) -> float:
	var d := point.distance_to(centre)
	return (1.0 - smoothstep(radius, radius + maxf(falloff, 0.01), d)) * strength
