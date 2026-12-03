extends RefCounted

const INK := Color("08235a")
const BLUE := Color("0759b8")
const EDGE := Color("6297cd")

static func surface(fill: Color, border: Color, radius: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.corner_detail = 32
	style.anti_aliasing = true
	style.anti_aliasing_size = 1.0
	style.set_content_margin_all(0)
	return style

static func button(control: Button, primary: bool, height: float, warning: bool = false, primary_fill: Color = BLUE) -> void:
	var radius := roundi(height * 0.5)
	var fills := [Color("f1f8ff"), Color("e0efff"), Color("cce4ff"), Color("e3edf6")]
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
