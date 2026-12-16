extends Control
# Left rail inside the equipment workspace. Kitchen remains outside the drawer.
signal toggled(open: bool)
const HANDLE_WIDTH := 30.0
const UI = preload("res://KitchenUI.gd")
var is_open: bool = true
var rail: VBoxContainer
var content: Control
var _reveal: Control
var _handle: Button
var _animation: Tween
var _fraction: float = 1.0
var _content_width: float = 480.0

func _ready() -> void:
	clip_contents = true
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_reveal = Control.new()
	_reveal.name = "DrawerReveal"
	_reveal.clip_contents = true
	add_child(_reveal)
	content = Control.new()
	content.name = "SidebarContent"
	_reveal.add_child(content)
	rail = VBoxContainer.new()
	rail.name = "CategoryRail"
	rail.position = Vector2(0,4)
	rail.add_theme_constant_override("separation",4)
	rail.size.x = HANDLE_WIDTH-4
	add_child(rail)
	_handle = Button.new()
	_handle.name = "SidebarToggle"
	_handle.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_handle.toggle_mode = true
	_handle.add_theme_font_size_override("font_size",12)
	_handle.add_theme_color_override("font_disabled_color",Color("526b84"))
	for state in ["normal","hover","pressed","focus","disabled"]:
		var style := UI.box(Color("e3eff8") if state=="disabled" else UI.INPUT,UI.EDGE,8,2)
		style.shadow_size = 0
		_handle.add_theme_stylebox_override(state,style)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		_handle.add_theme_color_override(state,UI.INK)
	_handle.pressed.connect(func(): set_open(not is_open))
	rail.add_child(_handle)
	resized.connect(_layout)
	get_parent().resized.connect(_resize_width)
	_resize_width()
	_update_handle()

func set_open(value: bool, animate: bool = true) -> void:
	var changed: bool = is_open != value
	var target: float = 1.0 if value else 0.0
	is_open = value
	_update_handle()
	# Clicking an already active category must not restart the drawer animation.
	if animate and not changed: return
	if _animation != null: _animation.kill()
	if animate and not is_equal_approx(_fraction,target):
		_animation = create_tween()
		_animation.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var duration: float = maxf(0.08,0.28*absf(target-_fraction))
		_animation.tween_method(_set_fraction,_fraction,target,duration)
	else:
		_set_fraction(target)
	if changed: toggled.emit(value)

func _update_handle() -> void:
	_handle.text = "‹" if is_open else "›"
	_handle.button_pressed = is_open
	_handle.tooltip_text = "Close panel" if is_open else "Open panel"
	_handle.accessibility_name = _handle.tooltip_text

func _resize_width() -> void:
	var available: float = get_parent().size.x
	_content_width = clampf(available*0.36,208.0,276.0)
	_set_fraction(_fraction)
	_layout()

func _set_fraction(value: float) -> void:
	_fraction = value
	custom_minimum_size.x = HANDLE_WIDTH+_content_width*value
	# The parent container applies the width before resized updates the reveal.

func _layout() -> void:
	if not is_instance_valid(content): return
	# Use the allocated width, not the next tween value: this keeps the drawer
	# edge and the neighbouring 3D viewport on the same layout frame.
	var revealed: float = clampf(size.x-HANDLE_WIDTH,0.0,_content_width)
	_reveal.position = Vector2(HANDLE_WIDTH,0)
	_reveal.size = Vector2(revealed,size.y)
	content.position = Vector2(revealed-_content_width,0)
	content.size = Vector2(_content_width,size.y)
	_reveal.visible = revealed > 0.0
	_handle.custom_minimum_size = Vector2(HANDLE_WIDTH-4,28)
	# Keep the category rail in front of the sliding content.
	move_child(rail,get_child_count()-1)
