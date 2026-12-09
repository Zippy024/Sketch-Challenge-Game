shader_type spatial;
uniform vec4 finish_color : source_color = vec4(1.0);
uniform bool wood = false;
uniform float highlighted = 0.0;
varying vec3 local_point;
void vertex() { local_point = VERTEX; }
void fragment() {
 float grain = sin(local_point.x * 110.0 + sin(local_point.y * 4.0 + local_point.z * 9.0) * 2.0);
 float detail = sin(local_point.x * 273.0 + local_point.z * 6.0);
 vec3 tone = finish_color.rgb * (wood ? 0.96 + grain * 0.035 + detail * 0.012 : 1.0);
 ALBEDO = mix(tone, vec3(0.33,0.79,0.73), highlighted * 0.32);
 ROUGHNESS = wood ? 0.55 : 0.40;
}
