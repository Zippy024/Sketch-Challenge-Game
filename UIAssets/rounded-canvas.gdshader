shader_type canvas_item;
uniform vec2 canvas_size = vec2(1.0);
uniform float corner_radius = 18.0;
varying vec2 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec2 q = abs(local_position - canvas_size * 0.5) - (canvas_size * 0.5 - vec2(corner_radius));
	float distance_to_edge = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - corner_radius;
	float antialias = max(fwidth(distance_to_edge), 0.0001);
	COLOR.a *= 1.0 - smoothstep(-0.5 * antialias, 0.5 * antialias, distance_to_edge);
}
