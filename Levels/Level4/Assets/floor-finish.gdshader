shader_type spatial;
render_mode cull_disabled;
uniform vec4 finish_color : source_color = vec4(0.74,0.58,0.41,1.0);
uniform sampler2D surface_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_source = false;
uniform bool wood = true;
uniform float highlighted = 0.0;
void fragment() {
 vec2 p = UV * (wood ? vec2(6.0,16.0) : vec2(8.0,6.0));
 float row = floor(p.y);
 float grain = sin(p.x*35.0+sin(p.y*19.0))*0.018;
 float stagger = wood ? mod(row,2.0)*0.5 : 0.0;
 float seam = max(step(0.985,fract(p.y)),step(0.988,fract(p.x+stagger)));
 float variation = fract(sin(row*43.7+floor(p.x+stagger)*17.3)*43758.54);
 vec3 sample_color = use_source ? texture(surface_texture,fract(p+vec2(stagger,0.0))).rgb : finish_color.rgb;
 ALBEDO = sample_color*(0.93+variation*0.09+(wood ? grain : 0.0))-vec3(seam*(wood ? 0.025 : 0.065));
 ROUGHNESS = wood ? 0.72 : 0.48;
}
