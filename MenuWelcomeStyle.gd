extends RefCounted

const INK := Color("08235a")
const BLUE := Color("004de0")
const EDGE := Color("1161dd")

static func surface(fill: Color, border: Color, radius: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.corner_detail = 20
	style.anti_aliasing = true
	style.anti_aliasing_size = 1.0
	style.set_content_margin_all(0)
	return style

static func button(control: Button, primary: bool, height: float, warning: bool = false, primary_fill: Color = BLUE) -> void:
	var radius := roundi(height * 0.5)
	if primary:
		var sheen := ShaderMaterial.new()
		sheen.shader = Shader.new()
		sheen.shader.code = """
shader_type canvas_item;
uniform float button_height;
varying float v;
void vertex(){ v=VERTEX.y/button_height; }
void fragment(){
	if(COLOR.b>COLOR.r+0.35){
		COLOR.rgb *= mix(vec3(1.0,1.34,1.15),vec3(1.0,0.51,0.70),smoothstep(0.,1.,v));
		COLOR.rgb += 0.16*(1.-smoothstep(0.,0.045,abs(v-0.07)));
	}
}"""
		sheen.set_shader_parameter("button_height",height)
		control.material=sheen
	var fills := [Color("ffffff"), Color("e0efff"), Color("cce4ff"), Color("e3edf6")]
	var border := EDGE
	if primary:
		fills = [primary_fill, primary_fill.lightened(0.10), primary_fill.darkened(0.18), Color("e3edf6")]
		border = Color("064a9b")
	elif warning:
		fills = [Color("fff0f3"), Color("ffe5eb"), Color("ffd8e0"), Color("edf1f7")]
		border = Color("d28b99")
	var states := ["normal", "hover", "pressed", "disabled"]
	for i in range(states.size()):
		control.add_theme_stylebox_override(states[i], surface(fills[i], border if i < 3 else Color("a2b8d0"), radius))
	var focus := surface(Color.TRANSPARENT, Color("2a7de0"), radius + 3)
	focus.draw_center = false
	focus.set_expand_margin_all(3)
	control.add_theme_stylebox_override("focus", focus)

const BADGE = preload("res://MenuAssets/PlanBadge.webp")
const BACKGROUND = preload("res://MenuAssets/Courtyard.webp")

static func blueprint(height: int) -> String:
	var grid := ""
	for x in range(0,685,21):
		grid += "M%d 0v220" % x
	for y in range(0,221,21):
		grid += "M0 %dh684" % y
	return """<svg xmlns="http://www.w3.org/2000/svg" width="684" height="{h}">
	<defs>
	<linearGradient id="paper" x2=".2" y2="1"><stop stop-color="#fffaf1"/><stop offset="1" stop-color="#f5e6d6"/></linearGradient>
	<linearGradient id="ink" x2="0" y2="1"><stop stop-color="#0063fb"/><stop offset=".48" stop-color="#002b97"/><stop offset="1" stop-color="#004ce1"/></linearGradient>
	<path id="wave" d="M6 204V90Q6 4 99 10C210 18 202 65 355 42S678 -40 678 89V125C545 271 126 45 6 204Z"/>
	<clipPath id="clip"><use href="#wave"/></clipPath>
	<g id="plan" stroke="#fff" stroke-width="1.6" fill="none">
	<path d="M0 0H144V95H0ZM0 4H140V91H4V4M5 29H140M40 4V29M100 4V29M48 9H87V23H48ZM36 48H114V74H36ZM37 52H113M6 34H25V87H6M48 74v10h14V74M80 74v10h14V74"/>
	<circle cx="15" cy="45" r="5"/><circle cx="15" cy="61" r="5"/>
	</g></defs>
	<rect x="5" y="76" width="674" height="{body}" rx="57" fill="url(#paper)" stroke="#fffaf4" stroke-width="5"/>
	<use href="#wave" fill="url(#ink)" stroke="#fff" stroke-width="4"/>
	<g clip-path="url(#clip)"><path d="{grid}" stroke="#7cceff" stroke-width="1.2" opacity=".32"/>
	<use href="#plan" transform="translate(58 40) scale(.94)" opacity=".84"/>
	<use href="#plan" transform="translate(625 47) scale(-.94 1)" opacity=".84"/></g>
	<path transform="translate(0 {base})" d="M244 0C461 -46 596 6 675 -85Q644 -29 528 -24Z" fill="#0058ed"/>
	</svg>""".format({"h":height,"body":height-83,"grid":grid,"base":height-12})

static func lift(parent: Control, rect: Rect2, radius: int, depth: int) -> void:
	var shade := Panel.new()
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := surface(Color("5e371a",0.15),Color.TRANSPARENT,radius)
	style.set_border_width_all(0)
	style.shadow_color=Color("351b07",0.29)
	style.shadow_offset=Vector2(0,depth*0.55)
	style.shadow_size=depth
	shade.add_theme_stylebox_override("panel",style)
	shade.position=rect.position
	shade.size=rect.size
	parent.add_child(shade)
