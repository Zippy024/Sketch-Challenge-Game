extends RefCounted
# Shared, size-aware vector surfaces. Text remains native Godot controls.
static var _surfaces: Dictionary={}
static var _icons: Dictionary={}
static var _mipped_plans: Dictionary={}
static var _fitted_icons: Dictionary={}

# Small, fixed-size icons need real mip levels when drawn below their SVG size.
# Keep the logical dimensions so Button minimum sizes and alignment do not change.
static func icon(source: String) -> Texture2D:
	if _icons.has(source):return _icons[source]
	var image:=Image.new()
	if image.load_svg_from_string(source,3.0)!=OK:return vector(source,3.0)
	var logical_size:=Vector2i(roundi(image.get_width()/3.0),roundi(image.get_height()/3.0))
	image.fix_alpha_edges()
	image.generate_mipmaps()
	var texture:=ImageTexture.create_from_image(image)
	texture.set_size_override(logical_size)
	if _icons.size()>=128:_icons.clear()
	_icons[source]=texture
	return texture

# The source remains intact; cache a full-resolution mip chain for plan viewers.
static func mipped_plan(source: Texture2D) -> Texture2D:
	if source==null:return null
	if _mipped_plans.has(source):return _mipped_plans[source]
	var image:=source.get_image()
	if image==null or image.is_empty():return source
	if image.is_compressed() and image.decompress()!=OK:return source
	if image.has_mipmaps():return source
	if image.generate_mipmaps()!=OK:return source
	var result:=ImageTexture.create_from_image(image)
	_mipped_plans[source]=result
	return result

# Align only the rendered image, not its logical zoom/pan or control size.
static func pixel_rect(item: CanvasItem, rect: Rect2) -> Rect2:
	var transform:=item.get_viewport_transform()*item.get_global_transform()
	if absf(transform.determinant())<0.000001:return rect
	var inverse:=transform.affine_inverse()
	var start:=inverse*((transform*rect.position).round())
	var finish:=inverse*((transform*rect.end).round())
	return Rect2(start,finish-start)

# Render small HUD icons once at their actual destination pixel size. This
# avoids repeated downsampling through mip levels and keeps small marks clear.
static func fit_icon_pixels(view: TextureRect) -> void:
	if not view.has_meta("sharp_source"):
		view.set_meta("sharp_source",view.texture)
	var source:=view.get_meta("sharp_source") as Texture2D
	if source==null:return
	var transform:=view.get_viewport_transform()*view.get_global_transform()
	var scale:=transform.get_scale().abs()
	var target:=Vector2i(clampi(roundi(view.size.x*scale.x),1,256),clampi(roundi(view.size.y*scale.y),1,256))
	var key: String="%d/%d/%d"%[source.get_instance_id(),target.x,target.y]
	if not _fitted_icons.has(key):
		var pixels:=source.get_image()
		if pixels==null or pixels.is_empty():return
		if pixels.is_compressed() and pixels.decompress()!=OK:return
		pixels.clear_mipmaps()
		# Preserve the source aspect ratio; TextureRect centers the result.
		var ratio:=minf(float(target.x)/pixels.get_width(),float(target.y)/pixels.get_height())
		pixels.resize(maxi(1,roundi(pixels.get_width()*ratio)),maxi(1,roundi(pixels.get_height()*ratio)),Image.INTERPOLATE_LANCZOS)
		pixels.fix_alpha_edges()
		if _fitted_icons.size()>=128:_fitted_icons.clear()
		_fitted_icons[key]=ImageTexture.create_from_image(pixels)
	view.texture=_fitted_icons[key]
	view.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR

static func vector(source: String, sample_scale: float = 1.0) -> Texture2D:
	var texture=DPITexture.create_from_string(source,1.0)
	var logical_size:=Vector2i(texture.get_size())
	texture.set_size_override(logical_size)
	texture.fix_alpha_border=true
	# Supersample small UI assets; keep large surfaces DPI-aware without oversized buffers.
	var minimum_scale:=3.0 if maxi(logical_size.x,logical_size.y)<=512 else 1.0
	texture.base_scale=maxf(sample_scale,minimum_scale)
	return texture

static func surface(kind: String,width: int,height: int) -> Texture2D:
	var w=clampi(width,24,2048);var h=clampi(height,24,1024);var key="%s/%d/%d"%[kind,w,h]
	if _surfaces.has(key):return _surfaces[key]
	var top="#f3fbff";var bottom="#e1f3ff";var edge="#93c7e8";var radius=20.0;var shadow=0.0
	if kind=="header":top="#51dfff";bottom="#00ace9";edge="#13a7d6";radius=(h-5)*.5;shadow=.25
	elif kind=="speech":top="#ffffff";bottom="#f7fcff";edge="#087cdd";radius=14
	elif kind in ["tab","caption"]:top="#dff5ff";bottom="#c2ecff";edge="#2a83d5";radius=9;shadow=0.0
	elif kind=="name":top="#f7fcff";bottom="#edf8ff";edge="#589ace";radius=(h-5)*.5;shadow=0.0
	elif kind=="danger":top="#fff3f5";bottom="#ffdee5";edge="#d7798d";radius=9
	elif kind=="button":top="#ffffff";bottom="#e4f2ff";edge="#5c9bd2";radius=9;shadow=.14
	elif kind=="start":top="#22ce88";bottom="#0aa970";edge="#087c54";radius=16;shadow=.16
	elif kind=="primary":top="#048aff";bottom="#0757df";edge="#1178c5";radius=9;shadow=.16
	elif kind=="round":top="#ffffff";bottom="#e3f7ff";edge="#6ac4e4";radius=(h-5)*.5;shadow=.20
	elif kind=="locked":top="#d7eaf3";bottom="#a2c4da";edge="#80aac6";radius=8;shadow=.16
	elif kind=="navy":top="#254d77";bottom="#102f55";edge="#7a9fc3";radius=7;shadow=.04
	elif kind=="reference":top="#f8fdff";bottom="#eff9ff";edge="#75b6e8";radius=16
	if kind in ["button","danger","primary","start","round","locked","navy"]:radius=(h-5)*.5
	var defs='<defs><linearGradient id="g" x2="0" y2="1"><stop stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient><radialGradient id="light" cx=".32" cy=".22" r=".8"><stop stop-color="#ffffff" stop-opacity=".78"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient></defs>'%[top,bottom]
	var body='<rect x="1" y="4" width="%d" height="%d" rx="%s" fill="#11375c" opacity="%s"/><rect x="1" y="1" width="%d" height="%d" rx="%s" fill="url(#g)" stroke="%s" stroke-width="1.4"/>'%[w-2,h-5,str(radius),str(shadow),w-2,h-5,str(radius),edge]
	if kind in ["button","danger","primary","start","round","locked","navy"]:
		# One continuous two-pixel outline; no offset shadow that resembles a second border.
		body='<rect x="1" y="1" width="%d" height="%d" rx="%s" fill="url(#g)" stroke="%s" stroke-width="2"/>'%[w-2,h-2,str((h-2)*.5),edge]
	if kind=="caption":
		body='<rect x="1" y="3" width="4" height="%d" rx="2" fill="#148bdb"/>'%[h-7]
	elif kind=="folded_tab":
		body='<path d="M2 %dV9Q2 2 10 2H%dL%d 8H%dQ%d 8 %d 15V%dZ" fill="url(#g)" stroke="%s" stroke-width=".8"/>'%[h-4,w-24,w-17,w-10,w-2,w-2,h-4,edge]
	elif kind=="preview":
		body+='<rect x="3" y="3" width="%d" height="%d" rx="11" fill="url(#light)"/>'%[w-6,h-9]
	elif kind=="header":
		var scale=float(w)/1070.0
		body+='<path d="M%s 11V%dM%s 11V%d" stroke="#6f9ecb" stroke-width="1.2"/><path d="M%s %sH%s" stroke="#7faad0" stroke-width="2"/><path d="M%s %sH%s" stroke="#edf9ff" stroke-width="1"/>'%[str(roundf(151*scale)),h-14,str(roundf(718*scale)),h-14,str(roundf(193*scale)),str(roundf(25*scale)),str(roundf(643*scale)),str(roundf(193*scale)),str(roundf(24*scale)),str(roundf(643*scale))]
	if kind=="heading":
		body='<rect x="0" y="%d" width="66" height="3" rx="1.5" fill="#169cff"/><rect x="70" y="%d" width="14" height="3" rx="1.5" fill="#77d5ff"/><circle cx="90" cy="%s" r="1.5" fill="#ffc958"/>'%[h-4,h-4,str(h-2.5)]

	if kind=="header":
		body+='<path d="M20 %sQ70 %s 142 7" fill="none" stroke="#ffffff" stroke-width="3" opacity=".75"/><path d="M22 %sQ90 %s 154 9" fill="none" stroke="#48b7ef" stroke-width="1" opacity=".5"/>'%[str(h-10),str(h-4),str(h-9),str(h-7)]
	if kind in ["frame","header"]:body+='<rect x="3" y="3" width="%d" height="%d" rx="%s" fill="none" stroke="#ffffff" stroke-width="1.0"/>'%[w-6,h-9,str(radius-2)]
	if _surfaces.size()>=128:_surfaces.erase(_surfaces.keys()[0])
	var markup:String='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">'%[w,h]+defs+body+'</svg>'
	var texture:=icon(markup) if kind=="name" else vector(markup,2.0 if kind in ["tab","caption","panel","reference","primary"] else 1.0)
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

static func refresh_panel(panel) -> void:
	if not is_instance_valid(panel):return
	panel.set_meta("gloss_refresh_pending",false)
	if panel.size.x<1 or panel.size.y<1:return
	var kind=str(panel.get_meta("gloss_kind",""))
	if kind.is_empty():return
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if kind=="name":panel.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if kind in ["panel","reference"]:
		var native_style:=StyleBoxFlat.new()
		native_style.bg_color=Color("ffffff")
		native_style.border_color=Color("4193f5")
		native_style.set_border_width_all(2)
		native_style.set_corner_radius_all(14)
		native_style.anti_aliasing=true
		native_style.anti_aliasing_size=1.0
		native_style.corner_detail=20
		var inset=panel.get_meta("gloss_margins")
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:native_style.set_content_margin(side,inset[side])
		panel.add_theme_stylebox_override("panel",native_style)
		return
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
	# DPITexture surfaces do not need a second mip-filtering pass.
	button.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var primary=bool(button.get_meta("gloss_primary"));var warning=bool(button.get_meta("gloss_warning"))
	var texture=surface("primary" if primary else ("danger" if warning else "button"),maxi(24,roundi(button.size.x)),maxi(24,roundi(button.size.y)))
	for state in ["normal","hover","pressed","disabled"]:
		var original=button.get_theme_stylebox(state)
		var style=StyleBoxTexture.new();style.texture=texture
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:style.set_content_margin(side,original.get_content_margin(side))
		if state=="hover":style.modulate_color=Color("f1fbff")
		elif state=="pressed":style.modulate_color=Color("cceaf9")
		elif state=="disabled":
			if not bool(button.get_meta("gloss_keep_primary_fill",false)):
				style.texture=surface("button",maxi(24,roundi(button.size.x)),maxi(24,roundi(button.size.y)))
			style.modulate_color=Color("edf2f7")
		button.add_theme_stylebox_override(state,style)
	var focus=button.get_theme_stylebox("focus") as StyleBoxFlat
	if focus!=null:
		focus=focus.duplicate()
		focus.set_corner_radius_all(roundi((maxi(24,roundi(button.size.y))-2)*0.5))
		button.add_theme_stylebox_override("focus",focus)
	button.set_meta("gloss_button_busy",false)

static var _reference_samples: Dictionary={}
static func reference_sample(item: CanvasItem,source: Texture2D,drawn: Vector2) -> Texture2D:
	# Fit from original pixels directly to the framebuffer, rather than blending
	# low-resolution mip levels. Zoomed views retain the complete original.
	var scale: Vector2=(item.get_viewport_transform()*item.get_global_transform()).get_scale().abs()
	var target:=Vector2i(maxi(1,roundi(drawn.x*scale.x)),maxi(1,roundi(drawn.y*scale.y)))
	if target.x>=source.get_width() or target.y>=source.get_height():return source
	var key: String=str(source.get_instance_id())+"/"+str(target)
	if _reference_samples.has(key):
		item.set_meta("reference_frame_sample",_reference_samples[key])
		return _reference_samples[key]
	var pixels:=source.get_image()
	if pixels==null or pixels.is_empty():return source
	pixels=pixels.duplicate()
	if pixels.is_compressed():pixels.decompress()
	pixels.clear_mipmaps()
	pixels.resize(target.x,target.y,Image.INTERPOLATE_LANCZOS)
	var texture:=ImageTexture.create_from_image(pixels)
	if _reference_samples.size()>=16:_reference_samples.clear()
	_reference_samples[key]=texture
	item.set_meta("reference_frame_sample",texture)
	return texture
