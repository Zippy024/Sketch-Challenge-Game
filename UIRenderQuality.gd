extends Node
# Keep layout metrics intact; draw button borders natively with stronger, crisp edges.
const ButtonEdges=preload("res://ButtonEdges.gd")
const STATES := ["panel", "normal", "hover", "pressed", "disabled", "focus", "read_only", "selected", "hover_pressed", "tab_selected", "tab_unselected"]
var pending: Dictionary = {}
var scheduled := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	get_tree().node_added.connect(_watch)
	get_viewport().size_changed.connect(_refresh_all)
	_refresh_all()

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
		var button_like: bool=control is BaseButton or control is TextEdit or control is LineEdit or bool(control.get_meta("crisp_button_like",false))
		var aa := clampf((1.0 if button_like else 1.25) / maxf(0.01, maxf(scale.x, scale.y)), 0.01, 10.0)
		for state in STATES:
			if not control.has_theme_stylebox(state): continue
			var original := control.get_theme_stylebox(state)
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
