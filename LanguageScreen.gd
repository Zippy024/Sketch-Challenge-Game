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
	photo.texture = Welcome.BACKGROUND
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
	panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	_place(_layout,panel,Rect2(466,175,508,504))
	Welcome.lift(panel,Rect2(6,58,496,440),42,13)
	var image := Image.new()
	image.load_svg_from_buffer(Welcome.blueprint(679).to_utf8_buffer(),3.0)
	image.fix_alpha_edges()
	image.generate_mipmaps()
	var paper := TextureRect.new()
	paper.texture=ImageTexture.create_from_image(image)
	paper.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	paper.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	paper.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_place(panel,paper,Rect2(0,0,508,504))
	var logo := TextureRect.new()
	logo.texture=Welcome.BADGE
	logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	logo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_place(panel,logo,Rect2(164,-48,180,180))
	Look.label(panel,"Choose your language",Rect2(10,168,488,56),37,true,Welcome.INK)
	_selected = Progress.get_language()
	_build_picker(panel)

	Welcome.lift(panel,Rect2(32,359,444,71),35,5)
	_continue = Button.new()
	_continue.name = "LanguageContinue"
	_continue.text = "Continue"
	_continue.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_continue.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_continue.add_theme_font_override("font", UI.font(true, "en"))
	_continue.add_theme_font_size_override("font_size", 32)
	_continue.add_theme_color_override("font_color", Color.WHITE)
	_continue.pressed.connect(_confirm)
	Welcome.button(_continue, true, 72)
	_place(panel, _continue, Rect2(30, 357, 448, 72))

	resized.connect(_fit)
	_fit()

func _build_picker(panel: Panel) -> void:
	_picker = OptionButton.new()
	_picker.name = "LanguageDropdown"
	_picker.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_picker.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_picker.add_theme_font_override("font", UI.font(false, _selected))
	_picker.add_theme_font_size_override("font_size", 28)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		_picker.add_theme_color_override(state, Welcome.INK)
	_picker.add_theme_constant_override("icon_max_width", 46)
	_picker.add_theme_constant_override("h_separation", 12)
	_picker.add_theme_constant_override("modulate_arrow", 1)
	_picker.add_theme_constant_override("arrow_margin",18)
	Welcome.button(_picker, false, 70)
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
	_place(panel, _picker, Rect2(30, 248, 448, 70))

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
