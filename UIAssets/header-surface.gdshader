shader_type canvas_item;
render_mode unshaded;

float rounded_box(vec2 p, vec2 center, vec2 half_size, float radius) {
	vec2 q=abs(p-center)-half_size+vec2(radius);
	return length(max(q,vec2(0.0)))+min(max(q.x,q.y),0.0)-radius;
}

void fragment() {
	// Same reference geometry and palette as the existing SVG. Evaluate edges
	// in the framebuffer instead of allocating a very wide DPI raster texture.
	vec2 p=UV*vec2(1172.0,64.0);
	float y=clamp(p.y/64.0,0.0,1.0);
	vec3 top=vec3(0.0,152.0,255.0)/255.0;
	vec3 middle=vec3(0.0,125.0,242.0)/255.0;
	vec3 bottom=vec3(0.0,89.0,222.0)/255.0;
	vec3 fill=y<0.24 ? mix(top,middle,y/0.24) : mix(middle,bottom,(y-0.24)/0.76);
	float d=rounded_box(p,vec2(586.0,32.0),vec2(584.5,30.5),14.0);
	float aa=max(fwidth(d),0.0001);
	vec3 edge=mix(vec3(177.0,238.0,255.0),vec3(85.0,187.0,223.0),y)/255.0;
	vec3 color=mix(fill,edge,smoothstep(-1.5-aa*0.5,-1.5+aa*0.5,d));
	float inset=rounded_box(p,vec2(586.0,32.0),vec2(581.0,27.0),11.0);
	float inset_aa=max(fwidth(inset),0.0001);
	float inset_line=1.0-smoothstep(0.5-inset_aa*0.5,0.5+inset_aa*0.5,abs(inset));
	color=mix(color,vec3(114.0,214.0,245.0)/255.0,inset_line*0.14);
	float line_aa=max(fwidth(p.x),0.0001);
	float divider=(1.0-smoothstep(0.5-line_aa*0.5,0.5+line_aa*0.5,abs(p.x-839.0)))*step(14.0,p.y)*step(p.y,50.0);
	color=mix(color,vec3(139.0,219.0,242.0)/255.0,divider*0.5);
	COLOR=vec4(color,1.0-smoothstep(1.5-aa*0.5,1.5+aa*0.5,d));
}
