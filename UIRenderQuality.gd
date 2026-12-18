extends Node
# Keep layout metrics intact; draw button borders natively with stronger, crisp edges.
const ButtonEdges=preload("res://ButtonEdges.gd")
const STATES := ["panel", "normal", "hover", "pressed", "disabled", "focus", "read_only", "selected", "hover_pressed", "tab_selected", "tab_unselected"]
var pending: Dictionary = {}
var scheduled := false
var capsule_textures:Dictionary={}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	if OS.has_feature("web") and DisplayServer.is_touchscreen_available():
		get_window().size_changed.connect(_fit_phone)
		_fit_phone()
	get_tree().node_added.connect(_watch)
	get_viewport().size_changed.connect(_refresh_all)
	_refresh_all()

func _fit_phone() -> void:
	var window:=get_window()
	# A stacked workspace needs room for both panels, including on short phones.
	var target:=Vector2i(1440,810)
	if window.size.y>window.size.x:
		target.x=clampi(roundi(2050.0*window.size.x/maxi(1,window.size.y)),1024,1440)
	if window.content_scale_size!=target:window.content_scale_size=target

func _refresh_all() -> void:
	for node in get_tree().root.find_children("*", "Control", true, false):
		_watch(node)
		# Cached custom divider/grid commands also depend on the physical scale.
		(node as Control).queue_redraw()

func _watch(node: Node) -> void:
	if not node is Control: return
	var control := node as Control
	if not control.has_meta("render_quality_watched"):
		control.set_meta("render_quality_watched", true)
		control.resized.connect(_queue.bind(control))
		control.theme_changed.connect(_queue.bind(control))
	_queue(control)

func _queue(control: Control) -> void:
	if not is_instance_valid(control): return
	pending[control.get_instance_id()] = weakref(control)
	if scheduled: return
	scheduled = true
	set_process(true)

func _process(_delta: float) -> void:
	set_process(false)
	_flush()

func _flush() -> void:
	scheduled = false
	var batch := pending.values()
	pending.clear()
	for reference in batch:
		var control := reference.get_ref() as Control
		if not is_instance_valid(control) or not control.is_inside_tree(): continue
		var transform := control.get_viewport_transform() * control.get_global_transform()
		var scale := transform.get_scale().abs()
		
		# Buttons use a tighter coverage ramp; panel smoothing keeps its existing width.
		var button_like: bool=(control is BaseButton and not control.has_meta("reference_heading") and not control.has_meta("custom_surface")) or control is TextEdit or control is LineEdit or bool(control.get_meta("crisp_button_like",false))
		var aa := clampf((1.0 if button_like else 1.25) / maxf(0.01, maxf(scale.x, scale.y)), 0.01, 10.0)
		for state in STATES:
			if not control.has_theme_stylebox(state): continue
			var original := control.get_theme_stylebox(state)
			if control.get_meta("smooth_capsule",false) and state in ["panel","normal","hover","pressed","hover_pressed","disabled","focus"]:
				if control.size.x>=8 and control.size.y>=8:
					_apply_capsule(control,state,original,scale)
				continue
			if not original is StyleBoxFlat and not (button_like and original is StyleBoxTexture):continue
			if not button_like and original is StyleBoxFlat and max(original.corner_radius_top_left,original.corner_radius_top_right,original.corner_radius_bottom_left,original.corner_radius_bottom_right)==0:continue
			if original.has_meta("physical_edge_aa") and is_equal_approx(float(original.get_meta("physical_edge_aa")),aa) and (not button_like or original.get_meta("native_button_edge",false)):continue
			var corrected: StyleBoxFlat=ButtonEdges.outline(control,state,original) if button_like else original.duplicate() as StyleBoxFlat
			if corrected==null:continue
			corrected.anti_aliasing = true
			corrected.corner_detail = maxi(32 if button_like else 20, corrected.corner_detail)
			corrected.anti_aliasing_size = aa
			corrected.set_meta("physical_edge_aa", aa)
			control.add_theme_stylebox_override(state, corrected)

# Rasterize only the small round controls at their actual screen size. Preserve
# the original margins so measuring the button never depends on the texture.
func _apply_capsule(control:Control,state:String,style:StyleBox,scale:Vector2) -> void:
	var rect:=preload("res://GlossSurfaces.gd").pixel_rect(control,Rect2(Vector2.ZERO,control.size))
	var pixels:=Vector2i((rect.size*scale).round())
	if pixels.x<6 or pixels.y<6 or style.get_meta("capsule_pixels",Vector2i.ZERO)==pixels:return
	var source:StyleBox=style.get_meta("capsule_source",style)
	if source is StyleBoxTexture:source=ButtonEdges.outline(control,state,source)
	if not source is StyleBoxFlat:return
	var face:=StyleBoxTexture.new()
	# Snap the face to physical pixels while keeping text and icons smoothly filtered.
	control.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	face.expand_margin_left=-rect.position.x
	face.expand_margin_top=-rect.position.y
	face.expand_margin_right=rect.end.x-control.size.x
	face.expand_margin_bottom=rect.end.y-control.size.y
	var width:=maxi(2,roundi((3 if state=="focus" else 2)*scale.y))
	var fill: String="none" if state=="focus" else "#"+source.bg_color.to_html(false)
	var edge:Color=source.border_color
	if state=="focus":edge=Color("073f98")
	var inset:=width*.5
	var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d"><rect x="%s" y="%s" width="%d" height="%d" rx="%s" fill="%s" stroke="#%s" stroke-width="%d"/></svg>'%[pixels.x,pixels.y,inset,inset,pixels.x-width,pixels.y-width,(mini(pixels.x,pixels.y)-width)*.5,fill,edge.to_html(false),width]
	if not capsule_textures.has(svg):
		var image:=Image.new()
		if image.load_svg_from_string(svg,4.0)!=OK:return
		image.fix_alpha_edges()
		image.resize(pixels.x*2,pixels.y*2,Image.INTERPOLATE_LANCZOS)
		image.generate_mipmaps()
		if capsule_textures.size()>=128:capsule_textures.clear()
		capsule_textures[svg]=ImageTexture.create_from_image(image)
	face.texture=capsule_textures[svg]
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		face.set_content_margin(side,source.get_content_margin(side))
	face.set_meta("capsule_source",source)
	face.set_meta("capsule_pixels",pixels)
	control.add_theme_stylebox_override(state,face)
