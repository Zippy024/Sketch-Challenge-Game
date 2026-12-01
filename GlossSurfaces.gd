extends RefCounted
# Shared, size-aware vector surfaces. Text remains native Godot controls.
static var _surfaces: Dictionary={}

static func vector(source: String) -> Texture2D:
	var texture=DPITexture.create_from_string(source,1.0)
	texture.set_size_override(Vector2i(texture.get_size()))
	return texture

static func surface(kind: String,width: int,height: int) -> Texture2D:
	var w=clampi(width,24,2048);var h=clampi(height,24,1024);var key="%s/%d/%d"%[kind,w,h]
	if _surfaces.has(key):return _surfaces[key]
	var top="#e6fcff";var bottom="#b7edf3";var edge="#47d3df";var radius=18.0;var shadow=.24
	if kind=="header":top="#51dfff";bottom="#00ace9";edge="#13a7d6";radius=(h-5)*.5;shadow=.25
	elif kind=="speech":top="#f5feff";bottom="#d9f9fb";edge="#66dce6";radius=14
	elif kind=="tab":top="#12a7c4";bottom="#00758e";edge="#c7fbff";radius=9;shadow=.08
	elif kind=="name":top="#ffffff";bottom="#c7efff";edge="#65c8e8";radius=9;shadow=.18
	elif kind=="danger":top="#fff6fa";bottom="#ffd8e7";edge="#e3749a";radius=9
	elif kind=="button":top="#ffffff";bottom="#c9f2f7";edge="#39cadd";radius=9;shadow=.14
	elif kind=="start":top="#22ce88";bottom="#0aa970";edge="#087c54";radius=16;shadow=.16
	elif kind=="primary":top="#10e1e9";bottom="#008bc5";edge="#20dce7";radius=9;shadow=.16
	elif kind=="round":top="#ffffff";bottom="#e3f7ff";edge="#6ac4e4";radius=(h-5)*.5;shadow=.20
	elif kind=="locked":top="#d7eaf3";bottom="#a2c4da";edge="#80aac6";radius=8;shadow=.16
	elif kind=="navy":top="#254d77";bottom="#102f55";edge="#7a9fc3";radius=7;shadow=.04
	elif kind=="reference":top="#ffffff";bottom="#e2faff";edge="#61d7e2";radius=16
	if kind in ["button","danger","primary","start","round","locked","navy"]:radius=(h-5)*.5
	var defs='<defs><linearGradient id="g" x2="0" y2="1"><stop stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient><radialGradient id="light" cx=".32" cy=".22" r=".8"><stop stop-color="#ffffff" stop-opacity=".78"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient></defs>'%[top,bottom]
	var body='<rect x="1" y="4" width="%d" height="%d" rx="%s" fill="#11375c" opacity="%s"/><rect x="1" y="1" width="%d" height="%d" rx="%s" fill="url(#g)" stroke="%s" stroke-width="1.4"/>'%[w-2,h-5,str(radius),str(shadow),w-2,h-5,str(radius),edge]
	if kind=="speech":
		body='<path d="M17 2H%dQ%d 2 %d 15V%dQ%d %d %d %dH17Q5 %d 5 %dV%dL1 %sL5 %dV15Q5 2 17 2Z" fill="url(#g)" stroke="%s" stroke-width="1"/>'%[w-15,w-2,w-2,h-16,w-2,h-5,w-15,h-5,h-5,h-16,roundi(h*.5)+6,str(h*.5),roundi(h*.5)-6,edge]
	elif kind=="folded_tab":
		body='<path d="M2 %dV9Q2 2 10 2H%dL%d 8H%dQ%d 8 %d 15V%dZ" fill="url(#g)" stroke="%s" stroke-width=".8"/>'%[h-4,w-24,w-17,w-10,w-2,w-2,h-4,edge]
	elif kind=="preview":
		body+='<rect x="3" y="3" width="%d" height="%d" rx="11" fill="url(#light)"/>'%[w-6,h-9]
	elif kind=="header":
		var scale=float(w)/1070.0
		body+='<path d="M%s 11V%dM%s 11V%d" stroke="#6f9ecb" stroke-width="1.2"/><path d="M%s %sH%s" stroke="#7faad0" stroke-width="2"/><path d="M%s %sH%s" stroke="#edf9ff" stroke-width="1"/>'%[str(roundf(151*scale)),h-14,str(roundf(718*scale)),h-14,str(roundf(193*scale)),str(roundf(25*scale)),str(roundf(643*scale)),str(roundf(193*scale)),str(roundf(24*scale)),str(roundf(643*scale))]
	if kind in ["heading","tab"]:
		var head_defs='<defs><linearGradient id="head" x2="0" y2="1"><stop stop-color="#16aac8"/><stop offset=".5" stop-color="#008caa"/><stop offset="1" stop-color="#006e8b"/></linearGradient></defs>'
		defs+=head_defs
		body='<path d="M2 %dV14L14 2H%dL%d 9H%dL%d 19V%dZ" fill="url(#head)" stroke="#c7fbff" stroke-width="1.2"/>'%[h-3,w-66,w-52,w-16,w-2,h-3]
		for i in range(3):
			var x=w-52+i*13
			body+='<path d="M%d %sH%dL%d %sH%dZ" fill="#15e0eb" opacity=".9"/>'%[x,str(h*.39),x+8,x-1,str(h*.71),x-9]
	elif kind=="name":
		body+='<path d="M10 %sL14 %sL10 %sL6 %sZ" fill="#259bff" opacity=".75"/>'%[str(h*.5-4),str(h*.5),str(h*.5+4),str(h*.5)]
	if kind in ["panel","frame","reference"]:
		# Luminous aqua perimeter and white inset edge, as in the workspace reference.
		body='<rect x="2" y="5" width="%d" height="%d" rx="20" fill="#007e9b" opacity=".2"/><rect x="2" y="2" width="%d" height="%d" rx="20" fill="url(#g)" stroke="#4de4ec" stroke-width="3"/><rect x="5" y="5" width="%d" height="%d" rx="17" fill="none" stroke="#efffff" stroke-width="1.6"/>'%[w-4,h-7,w-4,h-7,w-10,h-13]
	if kind=="header":
		body+='<path d="M20 %sQ70 %s 142 7" fill="none" stroke="#ffffff" stroke-width="3" opacity=".75"/><path d="M22 %sQ90 %s 154 9" fill="none" stroke="#48b7ef" stroke-width="1" opacity=".5"/>'%[str(h-10),str(h-4),str(h-9),str(h-7)]
	if kind=="header":body+='<rect x="3" y="3" width="%d" height="%d" rx="%s" fill="none" stroke="#efffff" stroke-width="1"/>'%[w-6,h-9,str(radius-2)]
	if _surfaces.size()>24:_surfaces.clear()
	var texture=vector('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">'%[w,h]+defs+body+'</svg>')
	_surfaces[key]=texture
	return texture


static func bind_panel(panel: PanelContainer,kind: String,original: StyleBox) -> void:
	panel.set_meta("gloss_kind",kind)
	var margins=[]
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:margins.append(original.get_content_margin(side))
	panel.set_meta("gloss_margins",margins)
	if not panel.has_meta("gloss_panel_bound"):
		panel.set_meta("gloss_panel_bound",true)
		panel.resized.connect(queue_panel_refresh.bind(panel))
	queue_panel_refresh(panel)

static func queue_panel_refresh(panel: PanelContainer) -> void:
	# Layout can briefly report an oversized text column before word wrapping.
	# Rasterize only its final size instead of allocating a texture per resize.
	if not is_instance_valid(panel) or bool(panel.get_meta("gloss_refresh_pending",false)):return
	panel.set_meta("gloss_refresh_pending",true)
	refresh_panel.call_deferred(panel)

static func refresh_panel(panel: PanelContainer) -> void:
	if not is_instance_valid(panel):return
	panel.set_meta("gloss_refresh_pending",false)
	if panel.size.x<1 or panel.size.y<1:return
	var kind=str(panel.get_meta("gloss_kind",""))
	if kind.is_empty():return
	var style=StyleBoxTexture.new()
	style.texture=surface(kind,maxi(24,roundi(panel.size.x)),maxi(24,roundi(panel.size.y)))
	var margins=panel.get_meta("gloss_margins")
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:style.set_content_margin(side,margins[side])
	panel.add_theme_stylebox_override("panel",style)

static func bind_button(button: Button,primary: bool,warning: bool=false) -> void:
	button.set_meta("gloss_button",true)
	button.set_meta("gloss_primary",primary)
	button.set_meta("gloss_warning",warning)
	if not button.has_meta("gloss_button_bound"):
		button.set_meta("gloss_button_bound",true)
		button.resized.connect(refresh_button.bind(button))
	refresh_button(button)

static func disable_button(button: Button) -> void:button.set_meta("gloss_button",false)

static func refresh_button(button: Button) -> void:
	if not bool(button.get_meta("gloss_button",false)) or bool(button.get_meta("gloss_button_busy",false)):return
	button.set_meta("gloss_button_busy",true)
	var primary=bool(button.get_meta("gloss_primary"));var warning=bool(button.get_meta("gloss_warning"))
	var texture=surface("primary" if primary else ("danger" if warning else "button"),maxi(24,roundi(button.size.x)),maxi(24,roundi(button.size.y)))
	for state in ["normal","hover","pressed","disabled"]:
		var original=button.get_theme_stylebox(state)
		var style=StyleBoxTexture.new();style.texture=texture
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:style.set_content_margin(side,original.get_content_margin(side))
		if state=="hover":style.modulate_color=Color("f1fbff")
		elif state=="pressed":style.modulate_color=Color("cceaf9")
		elif state=="disabled":
			style.texture=surface("button",maxi(24,roundi(button.size.x)),maxi(24,roundi(button.size.y)))
			style.modulate_color=Color("edf2f7")
		button.add_theme_stylebox_override(state,style)
	button.set_meta("gloss_button_busy",false)
