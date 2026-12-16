shader_type spatial;
uniform sampler2D surface_texture : source_color;
uniform vec4 finish_color : source_color = vec4(0.27,0.33,0.35,1.0);
uniform float roughness = 0.48;
varying vec3 world_point;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float grain(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){world_point=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 // A single calibrated finish colour, with continuous fine grain rather than
 // repeating the lighting/gradient baked into the photographed sample card.
 float speckle=(grain(world_point.xz*650.0)-0.5)*0.018;
 ALBEDO=clamp(finish_color.rgb+vec3(speckle),vec3(0.0),vec3(1.0));
 ROUGHNESS=roughness;
 METALLIC=0.0;
}
