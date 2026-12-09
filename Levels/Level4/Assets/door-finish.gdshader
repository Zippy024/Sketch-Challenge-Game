shader_type spatial;
uniform sampler2D surface_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform float metallic = 0.0;
uniform float roughness = 0.43;
uniform float highlighted = 0.0;
varying vec3 local_point;
varying vec3 local_normal;
void vertex() { local_point=VERTEX; local_normal=NORMAL; }
void fragment() {
 float horizontal = abs(local_normal.x)>0.6 ? local_point.z : local_point.x;
 vec2 uv=abs(local_normal.y)>0.6 ? vec2(local_point.x,local_point.z)*1.3+vec2(0.5) : vec2(horizontal*1.3+0.5,-local_point.y*1.25+0.5);
 ALBEDO=texture(surface_texture,uv).rgb;
 ROUGHNESS=roughness;
 METALLIC=metallic;
}
