extends Control

signal language_chosen(language: String)

const Progress = preload("res://GameProgress.gd")
const UI = preload("res://KitchenUI.gd")
const Look = preload("res://CrystalAquaStyle.gd")
const Welcome = preload("res://MenuWelcomeStyle.gd")
const Header = preload("res://ModernHeader.gd")
const LANGUAGES := ["jp", "mm", "en"]
const LANGUAGE_NAMES := ["日本語", "မြန်မာ", "English"]

var _layout: Control
var _selected: String
var _picker: OptionButton
var _continue: Button
var _confirmed := false

func _ready() -> void:
	add_to_group("classic_menu_surface")
	name = "LanguageSelectionScreen"
	set_meta("locale_ignore", true)
	theme = UI.make_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var photo := TextureRect.new()
	photo.texture = preload("res://MenuAssets/BlueWelcomeKitchen.webp")
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(photo)
	photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_layout = Control.new()
	add_child(_layout)
	var panel := Panel.new()
	panel.name = "LanguageCard"
	var frame := Welcome.surface(Color("edf7ff"), Color("d5eaff"), 32)
	frame.set_border_width_all(3)
	frame.shadow_color = Color(0.03, 0.16, 0.35, 0.24)
	frame.shadow_size = 9
	frame.shadow_offset = Vector2(0, 4)
	panel.add_theme_stylebox_override("panel", frame)
	_place(_layout, panel, Rect2(478, 245, 484, 320))

	var heading := Panel.new()
	var header_style := Welcome.surface(Welcome.BLUE, Welcome.BLUE, 29)
	header_style.corner_radius_bottom_left = 0
	header_style.corner_radius_bottom_right = 0
	heading.add_theme_stylebox_override("panel", header_style)
	_place(panel, heading, Rect2(3, 3, 478, 103))
	var logo := UI.logo(204, 64)
	_place(heading, logo, Rect2(137, 4, 204, 59))
	var title := Look.label(heading, "Choose your language", Rect2(16, 60, 446, 33), 24, true, Color.WHITE)
	title.text = "Choose your language"

	Look.label(panel, "Change this later in Settings.", Rect2(24, 119, 436, 30), 15, false, Welcome.INK)
	_selected = Progress.get_language()
	_build_picker(panel)

	_continue = Button.new()
	_continue.name = "LanguageContinue"
	_continue.text = "Continue"
	_continue.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_continue.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_continue.add_theme_font_override("font", UI.font(true, "en"))
	_continue.add_theme_font_size_override("font_size", 21)
	_continue.pressed.connect(_confirm)
	Welcome.button(_continue, true, 52)
	_place(panel, _continue, Rect2(30, 238, 424, 52))

	resized.connect(_fit)
	_fit()

func _build_picker(panel: Panel) -> void:
	_picker = OptionButton.new()
	_picker.name = "LanguageDropdown"
	_picker.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_picker.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_picker.add_theme_font_override("font", UI.font(false, _selected))
	_picker.add_theme_font_size_override("font_size", 18)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		_picker.add_theme_color_override(state, Welcome.INK)
	_picker.add_theme_constant_override("icon_max_width", 28)
	_picker.add_theme_constant_override("h_separation", 12)
	_picker.add_theme_constant_override("modulate_arrow", 1)
	_picker.add_theme_constant_override("arrow_margin",18)
	Welcome.button(_picker, false, 52)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var skin := _picker.get_theme_stylebox(state)
		skin.content_margin_left = 16
		skin.content_margin_right = 16
	for i in range(LANGUAGES.size()):
		_picker.add_icon_item(Header.flag(LANGUAGES[i]), LANGUAGE_NAMES[i], i)
	_picker.select(LANGUAGES.find(_selected))
	_picker.item_selected.connect(func(index: int):
		_selected = LANGUAGES[index]
		_picker.add_theme_font_override("font",UI.font(false,_selected))
	)
	_place(panel, _picker, Rect2(30, 157, 424, 52))

	var menu := _picker.get_popup()
	UI.style_language_popup(menu)
	menu.add_theme_font_override("font", UI.font(false, "mm"))
	menu.add_theme_font_size_override("font_size", 17)
	menu.add_theme_constant_override("v_separation", 8)
	var list_skin := Welcome.surface(Color("f4f9ff"), Welcome.EDGE, 18)
	list_skin.set_content_margin_all(9)
	menu.add_theme_stylebox_override("panel", list_skin)
	menu.add_theme_stylebox_override("hover", Welcome.surface(Color("dcecff"), Color("b8d6f4"), 13))

func _place(parent: Control, child: Control, rect: Rect2) -> void:
	parent.add_child(child)
	child.position = rect.position
	child.size = rect.size

func _fit() -> void:
	var factor := minf(size.x / 1440.0, size.y / 810.0)
	_layout.scale = Vector2.ONE * factor
	_layout.position = ((size - Vector2(1440, 810) * factor) * 0.5).round()

func _confirm() -> void:
	if _confirmed:
		return
	_confirmed = true
	_continue.disabled = true
	language_chosen.emit(_selected)
	queue_free()
