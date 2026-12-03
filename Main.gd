extends Control

const CanvasScript = preload("res://DrawingCanvas.gd")
const UI = preload("res://KitchenUI.gd")
const Progress = preload("res://GameProgress.gd")
const Meter=preload("res://SpeakingMeter.gd")

# Reference ပုံအမှန်ကို မူရင်းအတိုင်း ပြသပေးပြီး နှိပ်လိုက်ပါက ပုံအကြီး ချဲ့ကြည့်နိုင်သည့် Viewer
class ReferencePlanViewer extends Control:
	signal clicked_to_open_popup()

	var plan_texture: Texture2D
	var ref_zoom: float = 1.0
	var ref_pan: Vector2 = Vector2.ZERO
	var dragging: bool = false
	var drag_moved: bool = false
	var press_pos: Vector2 = Vector2.ZERO
	var last_mouse_pos: Vector2 = Vector2.ZERO
	var is_popup_view: bool = false

	# The user's blue LDK outline on the original 1231 × 673 reference.
	# These normalized points share the image's zoom/pan transform.
	const LDK_OUTLINE: Array[Vector2] = [
		Vector2(263.0/1231.0,323.0/673.0),
		Vector2(752.0/1231.0,323.0/673.0),
		Vector2(752.0/1231.0,480.0/673.0),
		Vector2(772.0/1231.0,480.0/673.0),
		Vector2(772.0/1231.0,547.0/673.0),
		Vector2(263.0/1231.0,547.0/673.0)
	]
	const HINT_PERIOD: float = 0.84
	const HINT_DURATION: float = HINT_PERIOD * 5.0
	var _hint_elapsed: float = 0.0
	var _hint_active: bool = false
	var _outline_material: ShaderMaterial

	func _ready() -> void:
		_outline_material = ShaderMaterial.new()
		_outline_material.shader = preload("res://Stage1Assets/reference-outline.gdshader")
		material = _outline_material
		get_viewport().size_changed.connect(queue_redraw)
		set_process(false)

	func play_boundary_hint() -> void:
		_hint_elapsed = 0.0
		_hint_active = true
		_sync_outline_visibility()
		set_process(true)
		queue_redraw()

	func _process(delta: float) -> void:
		# Wait until the reference is revealed; hidden popups do not consume it.
		if not _hint_active or not is_visible_in_tree() or modulate.a < 0.99:
			return
		_hint_elapsed += delta
		if _hint_elapsed >= HINT_DURATION:
			_hint_active = false
			set_process(false)
		_sync_outline_visibility()
		queue_redraw()

	func _hint_line_visible() -> bool:
		return not _hint_active or fposmod(_hint_elapsed,HINT_PERIOD) < 0.48

	func _sync_outline_visibility() -> void:
		if is_instance_valid(_outline_material):
			_outline_material.set_shader_parameter("outline_visibility",1.0 if _hint_line_visible() else 0.0)

	func _init(tex: Texture2D, popup_mode: bool = false) -> void:
		plan_texture = tex
		is_popup_view = popup_mode
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		custom_minimum_size = Vector2(330, 230) if not popup_mode else Vector2(800, 520)
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		resized.connect(_on_resized)

	func reset_zoom() -> void:
		ref_zoom = 1.0
		ref_pan = Vector2.ZERO
		queue_redraw()

	func zoom_by(factor: float) -> void:
		_zoom_at_point(size * 0.5, factor)

	func _on_resized() -> void:
		if is_equal_approx(ref_zoom, 1.0):
			ref_pan = Vector2.ZERO
		queue_redraw()

	func _zoom_at_point(focus: Vector2, factor: float) -> void:
		var prev_zoom: float = ref_zoom
		ref_zoom = clampf(ref_zoom * factor, 0.6, 7.0)
		if is_equal_approx(ref_zoom, 1.0):
			ref_pan = Vector2.ZERO
		else:
			ref_pan = focus - (focus - ref_pan) * (ref_zoom / prev_zoom)
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
				_zoom_at_point(mb.position, 1.22)
				accept_event()
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
				_zoom_at_point(mb.position, 1.0 / 1.22)
				accept_event()
			elif mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					if mb.double_click and is_popup_view:
						reset_zoom()
						accept_event()
						return
					dragging = true
					drag_moved = false
					press_pos = mb.position
					last_mouse_pos = mb.position
				else:
					dragging = false
					if not drag_moved:
						if not is_popup_view:
							clicked_to_open_popup.emit()
						else:
							if ref_zoom < 3.5:
								_zoom_at_point(mb.position, 1.45)
							else:
								reset_zoom()
				accept_event()
			elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
				if ref_zoom > 1.05:
					_zoom_at_point(mb.position, 0.72)
				else:
					reset_zoom()
				accept_event()
			elif mb.button_index == MOUSE_BUTTON_MIDDLE:
				dragging = mb.pressed
				last_mouse_pos = mb.position
				accept_event()

		elif event is InputEventMouseMotion and dragging:
			var mm: InputEventMouseMotion = event
			if mm.position.distance_to(press_pos) > 4.0:
				drag_moved = true
			ref_pan += mm.position - last_mouse_pos
			last_mouse_pos = mm.position
			queue_redraw()
			accept_event()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), UI.CANVAS, true)
		if not plan_texture:
			return
		var tex_size: Vector2 = plan_texture.get_size()
		if tex_size.x <= 0 or tex_size.y <= 0:
			return

		var base_scale: float = minf(size.x / tex_size.x, size.y / tex_size.y)
		var base_size: Vector2 = tex_size * base_scale
		var base_offset: Vector2 = (size - base_size) * 0.5

		var final_size: Vector2 = base_size * ref_zoom
		var final_pos: Vector2 = base_offset * ref_zoom + ref_pan
		var pixel_aligned := UI.Gloss.pixel_rect(self,Rect2(final_pos,final_size))
		final_pos = pixel_aligned.position
		final_size = pixel_aligned.size
		draw_texture_rect(plan_texture, pixel_aligned, false)

		if _hint_active and _hint_line_visible():
			var outline:=PackedVector2Array()
			for uv in LDK_OUTLINE:outline.append(final_pos+uv*final_size)
			outline.append(outline[0])
			draw_polyline(outline,Color(0.02,0.20,1.0,1.0),1.2,true)





var canvas: Control
var ref_viewer: ReferencePlanViewer
var popup_overlay: ColorRect
var popup_viewer: ReferencePlanViewer
var speaker_name_label: Label
var dialog_bubble: PanelContainer
var dialog_scroll: ScrollContainer
var request_label: RichTextLabel
var feedback_divider: ColorRect
var feedback_label: Label
var start_button_row: HBoxContainer
var start_button: Button
var again_button: Button
var stage_transition_running: bool = false
var _completion_voice_finished: bool = false
var _dialogue_generation: int = 0
var _session_save_suspended: bool = false
var intro_overlay: ColorRect
var game_has_started: bool = false
var status_label: Label
var status_panel: PanelContainer
var _stage1_status_icon: PanelContainer
var _stage1_status_mark: Label
var ok_button: Button
var jp_lang_btn: Button
var mm_lang_btn: Button
var en_lang_btn: Button
var _stage1_language_picker: Control

# Recorded request and feedback voice files are bundled in res://.
var voice_player: AudioStreamPlayer
var voice_kind: String = ""
var voice_caption: Control
var voice_segment_times: Array[float] = []
var voice_segment_texts: Array[String] = []
var voice_last_visible: int = -1
var _pause_menu: Control
var _voice_paused_for_menu: bool = false

var current_lang: String = "jp" # "jp" သို့မဟုတ် "mm"
var last_eval_state: String = "none" # "none", "correct", "wrong"
var conversation_finished: bool = false
var _stage1_started_once: bool = false
var is_drawing_started: bool = false
var is_typing_message: bool = false
var typing_token: int = 0

const DIALOGUE_TEXTS: Dictionary = {
	"en": {
		"speaker": "Ms. Hosokawa",
		"request": "I'm thinking about remodeling my kitchen.\nI have a floor plan, but I don't quite understand it.\nCould you redraw the necessary areas clearly and neatly?\nI'd like to know the exact layout of the combined living and dining area and the kitchen.",
		"correct": "I understand now.\nThank you very much.",
		"wrong": "Something seems a little different.",
		"try_again": "Try Again",
		"start": "Start drawing"
	},
	"jp": {
		"speaker": "細川さん（女性）",
		"request": "キッチンのリフォームを考えています。\n図面はあったけど、よくわかりません。\n必要なエリアをきれいに描いてもらえますか？\nリビングダイニングとキッチンの間取りを正確に知りたいです。",
		"correct": "よくわかりました。\nありがとうございます。",
		"wrong": "ちょっと違うような気がしますけど。",
		"try_again": "Try Again",
		"start": "Start (描き始める)"
	},
	"mm": {
		"speaker": "ဟိုဆိုကာဝါစံ",
		"request": "မီးဖိုချောင်ကို ပြန်လည်ပြုပြင်ဖို့ စဉ်းစားနေပါတယ်ရှင်။\nအိမ်ရဲ့ အခန်းဖွဲ့စည်းပုံ ပုံကြမ်းရှိပေမယ့် သေသေချာချာ နားမလည်ပါဘူး။\nလိုအပ်တဲ့ နေရာတွေကို ရှင်းရှင်းလင်းလင်းနဲ့ သပ်သပ်ရပ်ရပ် ပြန်ဆွဲပေးလို့ရမလားရှင်။\nဧည့်ခန်းနဲ့ ထမင်းစားခန်း ပေါင်းထားတဲ့အခန်းရယ်၊ မီးဖိုချောင်ရယ်ကို ဘယ်လိုဖွဲ့စည်းထားလဲဆိုတာ တိတိကျကျ သိချင်ပါတယ်ရှင်။",
		"correct": "သေချာနားလည်သွားပါပြီ။\nကျေးဇူးအများကြီးတင်ပါတယ်။",
		"wrong": "နည်းနည်းလေး လွဲနေသလိုပဲနော်、、、",
		"try_again": "Try Again",
		"start": "Start (စတင်ဆွဲမည်)"
	}
}

func _ready() -> void:
	# GLES3/Web does not support 2D MSAA. Keep it disabled for crisp, compatible UI.
	if OS.has_feature("web"):
		get_viewport().msaa_2d = Viewport.MSAA_DISABLED
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_setup_multilang_font()
	voice_player = AudioStreamPlayer.new()
	add_child(voice_player)
	voice_player.finished.connect(_on_voice_finished)
	current_lang = Progress.get_language()
	if Progress.resume_stage()!=1: Progress.open_stage(1)
	_build_ui()
	var saved := Progress.drawing()
	if not saved.is_empty():
		canvas.lines=saved
		var view := Progress.drawing_view()
		canvas.zoom_level=view.zoom
		canvas.pan=view.pan
		canvas.queue_redraw()
	var autosave := Timer.new()
	autosave.wait_time=1.0
	autosave.timeout.connect(_save_session)
	add_child(autosave)
	autosave.start()
	speaker_name_label.text = DIALOGUE_TEXTS[current_lang]["speaker"]
	_apply_web_readability(self)
	_update_lang_buttons_style()
	_sync_stage1_retry_text()
	if Progress.launch_from_level_menu:
		Progress.launch_from_level_menu = false
		game_has_started = true
		_run_conversation()
	else:
		_show_intro_screen()

# Use bundled fonts on Web; retain the preferred desktop font appearance.
# These paths must exactly match the files under res://Font/.
# Reference-project method: one bundled bilingual Theme for both desktop and Web.
# This avoids SystemFont dependency and provides Myanmar glyph fallback.
const BILINGUAL_THEME: Theme = preload("res://WebBilingualTheme.tres")
const StageRating = preload("res://StageRating.gd")

func _setup_multilang_font() -> void:
	theme = UI.make_theme()

func _show_intro_screen() -> void:
	# Keep the game UI constructed underneath the intro screen.
	canvas.set_drawing_enabled(false)
	request_label.visible = true
	request_label.text = UI.bullet_text(DIALOGUE_TEXTS[current_lang]["request"])
	request_label.visible_characters = -1
	intro_overlay = ColorRect.new()
	intro_overlay.name = "GameIntroOverlay"
	intro_overlay.color = Color(0.02,0.09,0.27,0.76)
	intro_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(intro_overlay)
	intro_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_overlay.add_child(center)
	var stack := VBoxContainer.new()
	stack.custom_minimum_size = Vector2(420, 280)
	stack.add_theme_constant_override("separation", 18)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",UI.box(Color("f2f8ff"),Color("83b9ff"),20,24))
	center.add_child(card)
	card.add_child(stack)

	var heading := Label.new()
	heading.text = "LEVEL 01  /  CUSTOMER REQUEST"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 31)
	heading.add_theme_color_override("font_color", UI.INK)
	stack.add_child(heading)

	var subtitle := Label.new()
	subtitle.text = "Kitchen Layout Design Game"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 19)
	subtitle.add_theme_color_override("font_color", UI.MUTED)
	stack.add_child(subtitle)

	var languages := Label.new()
	languages.text = "日本語  /  မြန်မာ  /  English"
	languages.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	languages.add_theme_font_size_override("font_size", 17)
	languages.add_theme_color_override("font_color", UI.MUTED)
	stack.add_child(languages)

	var start := Button.new()
	start.text = "START LEVEL 1"
	start.custom_minimum_size = Vector2(260, 62)
	start.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start.add_theme_font_size_override("font_size", 22)
	start.add_theme_color_override("font_color", Color.WHITE)
	start.add_theme_color_override("font_hover_color", Color.WHITE)
	preload("res://WelcomeStyle.gd").button(start,true,62)
	start.pressed.connect(_on_intro_start_pressed)
	stack.add_child(start)

	var hint := Label.new()
	hint.text = "Press START LEVEL 1 to hear your customer."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", UI.MUTED)
	stack.add_child(hint)

func _on_intro_start_pressed() -> void:
	if game_has_started:
		return
	game_has_started = true
	# Direct button interaction gives the browser a chance to unlock audio.
	if intro_overlay != null:
		intro_overlay.hide()
	_run_conversation()
	if intro_overlay != null:
		intro_overlay.queue_free()
		intro_overlay = null

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if popup_overlay and popup_overlay.visible:
			popup_overlay.visible = false
			get_viewport().set_input_as_handled()

# Browser-only readability adjustment. Desktop UI is intentionally unchanged.
func _apply_web_readability(_node: Node) -> void:
	# Preserve the successful bundled-font rendering on desktop and Web.
	pass

func _style(bg: String, border: String = "cbd5e1") -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = Color(bg)
	s.border_color = Color(border)
	s.set_border_width_all(1)
	s.set_corner_radius_all(9)
	s.anti_aliasing=true
	s.anti_aliasing_size=1.0
	s.corner_detail=32
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func _label(value: String, font_size: int, color: String = "17233b") -> Label:
	var l: Label = Label.new()
	l.text = LocaleManager.text(value)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color(color))
	return l

func _rich_label(font_size: int, color: String = "17233b") -> RichTextLabel:
	var r: RichTextLabel = RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.add_theme_font_size_override("normal_font_size", font_size)
	r.add_theme_color_override("default_color", Color(color))
	return r

func _modern_button_style(button: Button, kind: String = "secondary") -> void:
	UI.style_button(button,kind=="primary",14,kind=="warning")

func _compact_button_style(button: Button, warning: bool = false, primary: bool = false) -> void:
	UI.style_button(button,primary,16,warning)
	UI.Gloss.disable_button(button)
	preload("res://WelcomeStyle.gd").button(button,primary,button.custom_minimum_size.y,warning,Color("0677c8"))
	if warning:
		for state in ["normal","hover","pressed"]:button.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",UI.INK)
	for state in ["normal","hover","pressed","disabled"]:
		var style:=button.get_theme_stylebox(state)
		style.content_margin_left=10
		style.content_margin_right=10
		if style is StyleBoxFlat:
			style.set_border_width_all(1);style.border_color=Color("91b7dd");style.set_corner_radius_all(8 if not primary else 12)
			if warning:style.bg_color=Color("f1f7ff")


func _button(value: String, action: Callable, min_w: float = 80.0) -> Button:
	var b: Button = Button.new()
	b.text = LocaleManager.text(value)
	b.custom_minimum_size = Vector2(min_w, 36)
	b.pressed.connect(action)
	_modern_button_style(b, "primary" if value in ["OK", "Start (描き始める)", "Start (စတင်ဆွဲမည်)"] else ("warning" if value == "Try Again" else "secondary"))
	return b


func _load_reference_texture() -> Texture2D:
	# A direct dependency is included in the Web export and cannot silently fail a path lookup.
	return preload("res://reference_sketch.png")


func _try_load_image_file(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	if bytes.size() < 12:
		return null
	var img: Image = Image.new()
	var err: Error = FAILED
	if bytes[0] == 0x89 and bytes[1] == 0x50 and bytes[2] == 0x4E and bytes[3] == 0x47:
		err = img.load_png_from_buffer(bytes)
	elif bytes[0] == 0xFF and bytes[1] == 0xD8:
		err = img.load_jpg_from_buffer(bytes)
	elif bytes[0] == 0x52 and bytes[1] == 0x49 and bytes[2] == 0x46 and bytes[3] == 0x46:
		err = img.load_webp_from_buffer(bytes)
	if err == OK and not img.is_empty():
		img.generate_mipmaps()
		return ImageTexture.create_from_image(img)
	return null

# Stage 1 surfaces only. The drawing engine and answer rules are unchanged.
func _stage1_surface(fill: Color, edge: Color, radius: int = 18, pad: int = 9) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.anti_aliasing=true
	box.anti_aliasing_size=1.0
	box.corner_detail=32
	box.set_content_margin_all(pad)
	box.shadow_color = Color(0.04, 0.15, 0.20, 0.035)
	box.shadow_size = 2
	box.shadow_offset = Vector2(0, 1)
	return box


func _stage1_glass(variant: String = "panel", pad: int = 12) -> StyleBoxFlat:
	var fill := Color("fff1f2") if variant == "danger" else (UI.SPEECH if variant == "speech" else UI.PANEL)
	return UI.box(fill,Color("edb8c2") if variant == "danger" else (UI.EDGE if variant == "speech" else UI.EDGE),18,pad)

func _stage1_bold(control: Control) -> void:
	control.add_theme_font_override("font",UI.font(true))


func _stage1_header_button(glyph: String) -> Button:
	var b := Button.new()
	b.text = glyph
	b.custom_minimum_size = Vector2(34, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 17)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := _stage1_surface(Color(0.02, 0.31, 0.43, 0.8), Color("4c9fb8"), 8, 3)
	var hover := _stage1_surface(Color("0b5c74"), Color("9ae5f0"), 8, 3)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", hover)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(state, Color.WHITE)
	return b


func _stage1_language_label(lang: String) -> String:
	match lang:
		"jp": return "日本語"
		"mm": return "မြန်မာ"
		"en": return "English"
	return "日本語"


func _stage1_icon_texture(index: int) -> AtlasTexture:
	var texture_part := AtlasTexture.new()
	texture_part.atlas = preload("res://Stage1Assets/stage1_icons.svg")
	texture_part.region = Rect2(48 * index, 0, 48, 48)
	return texture_part


func _stage1_toolbar_button(index: int, caption: String, action: Callable, active: bool = false, available: bool = true) -> Button:
	var b := Button.new()
	b.name = "Stage1Tool" + caption.replace(" ", "")
	b.text = ""
	b.custom_minimum_size = Vector2(68, 70)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if available else Control.CURSOR_ARROW
	var normal := _stage1_surface(Color("128b9e") if active else Color("edf7fb"), Color("55b7c6") if active else Color("c5dfe9"), 13, 3)
	var hover := _stage1_surface(Color("0b788b") if active else Color("d9eef7"), Color("64c7d2"), 13, 3)
	for state in ["normal","hover","pressed","focus","disabled"]:
		b.add_theme_stylebox_override(state, hover if state in ["hover","pressed"] else normal)
	if available:
		b.pressed.connect(action)
	else:
		b.disabled = true
		b.tooltip_text = "Not available in the current Stage 1 drawing engine"
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 1)
	b.add_child(stack)
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.offset_top = 4
	stack.offset_bottom = -4
	var picture := TextureRect.new()
	picture.texture = _stage1_icon_texture(index)
	picture.custom_minimum_size = Vector2(29, 29)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	picture.modulate = Color.WHITE if active else (Color("7391a2") if not available else Color("1b426c"))
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(picture)
	var caption_view := _label(caption, 12, "ffffff" if active else ("648396" if not available else "1c3d62"))
	caption_view.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption_view.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption_view.autowrap_mode = TextServer.AUTOWRAP_OFF
	caption_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(caption_view)
	return b


func _build_ui() -> void:
	UI.background(self,true)
	var screen_layout := VBoxContainer.new()
	add_child(screen_layout)
	screen_layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_layout.add_theme_constant_override("separation",0)
	var hud := UI.header(1,"LDK Boundary Drawing",_open_game_menu,_switch_language,_on_again_pressed)
	screen_layout.add_child(hud)
	_stage1_language_picker = hud.find_child("Stage1LanguagePicker",true,false)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	screen_layout.add_child(margin)

	var split := HBoxContainer.new()
	split.name = "Stage1WorkspaceSplit"
	split.add_theme_constant_override("separation", 14)
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(split)

	# --- ဘယ်ဘက်ခြမ်း ---
	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.custom_minimum_size.x = 0
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# The reference has a 28% sidebar; widen it to 35% for the customer text.
	left_panel.size_flags_stretch_ratio = 6.5
	left_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	split.add_child(left_panel)

	var left: VBoxContainer = VBoxContainer.new()
	left.add_theme_constant_override("separation", 18)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.add_child(left)

	# Conversation Box
	var chat_panel: PanelContainer = PanelContainer.new()
	chat_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_panel.name = "Stage1CustomerCard"
	chat_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	chat_panel.size_flags_stretch_ratio = 0.92
	chat_panel.custom_minimum_size.y = 285
	var customer_surface=_stage1_glass("customer",10);customer_surface.content_margin_top=4;customer_surface.content_margin_bottom=12
	chat_panel.add_theme_stylebox_override("panel",customer_surface)
	UI.Gloss.bind_panel(chat_panel,"panel",chat_panel.get_theme_stylebox("panel"))
	left.add_child(chat_panel)

	var customer_stack := VBoxContainer.new()
	customer_stack.add_theme_constant_override("separation", 6)
	chat_panel.add_child(customer_stack)
	UI.customer_heading(customer_stack)
	# Portrait and speech sit beside each other, as in the reference.
	var customer_row := HBoxContainer.new()
	customer_row.add_theme_constant_override("separation", 12)
	customer_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	customer_stack.add_child(customer_row)


	var avatar_column := VBoxContainer.new()
	avatar_column.name = "Stage1CustomerPortrait"
	avatar_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	avatar_column.custom_minimum_size.x = 160
	avatar_column.add_theme_constant_override("separation", 8)
	customer_row.add_child(avatar_column)

	var avatar_holder := CenterContainer.new()
	# Share the same light circular frame in all three stages.
	avatar_holder.custom_minimum_size = Vector2(148, 148)
	avatar_column.add_child(avatar_holder)
	var avatar: TextureRect = UI.portrait()
	avatar.name = "Stage1CustomerAvatar"
	avatar.custom_minimum_size = Vector2(148, 148)
	avatar_holder.add_child(avatar)

	var name_plate := PanelContainer.new()
	name_plate.name = "Stage1CustomerIdentity"
	name_plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var identity_box := UI.customer_plate()
	name_plate.add_theme_stylebox_override("panel", identity_box)
	UI.Gloss.bind_panel(name_plate,"name",name_plate.get_theme_stylebox("panel"))
	avatar_column.add_child(name_plate)
	speaker_name_label = _label(DIALOGUE_TEXTS[current_lang]["speaker"], 14 if current_lang=="jp" else 18, "173b61")
	_stage1_bold(speaker_name_label)
	var name_font=UI.font(true).duplicate();name_font.spacing_top=0 if current_lang=="mm" else -5;name_font.spacing_bottom=name_font.spacing_top;speaker_name_label.add_theme_font_override("font",name_font)
	speaker_name_label.name = "Stage1CustomerName"
	speaker_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	speaker_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_plate.add_child(speaker_name_label)

	var speech_stack := VBoxContainer.new()
	speech_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	speech_stack.add_theme_constant_override("separation", 10)
	customer_row.add_child(speech_stack)
	# A separate request heading and clear text box match the supplied conversation.
	dialog_bubble = PanelContainer.new()
	dialog_bubble.name = "Stage1ConversationText"
	dialog_bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialog_bubble.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var reading_surface=UI.conversation_style();reading_surface.content_margin_left=10;reading_surface.content_margin_right=10;reading_surface.content_margin_top=9;reading_surface.content_margin_bottom=6
	dialog_bubble.add_theme_stylebox_override("panel",reading_surface)
	UI.Gloss.bind_panel(dialog_bubble,"speech",dialog_bubble.get_theme_stylebox("panel"))
	speech_stack.add_child(dialog_bubble)

	var bubble_vbox := VBoxContainer.new()
	bubble_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bubble_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bubble_vbox.add_theme_constant_override("separation", 8)
	dialog_bubble.add_child(bubble_vbox)
	UI.add_customer_feedback(dialog_bubble,bubble_vbox)

	dialog_scroll = ScrollContainer.new()
	dialog_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialog_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialog_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dialog_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	bubble_vbox.add_child(dialog_scroll)

	var text_container: VBoxContainer = VBoxContainer.new()
	text_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_container.add_theme_constant_override("separation", 8)
	dialog_scroll.add_child(text_container)

	request_label = _rich_label(14 if current_lang=="mm" else 16, "102c51")
	request_label.set_meta("locale_ignore",true)
	_style_request_text()
	text_container.add_child(request_label)

	feedback_divider = ColorRect.new()
	feedback_divider.custom_minimum_size.y = 1
	feedback_divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feedback_divider.color = Color("8cbfca")
	feedback_divider.visible = false
	text_container.add_child(feedback_divider)

	feedback_label = _label("", 14, "99534c")
	feedback_label.visible = false
	text_container.add_child(feedback_label)

	var meter_row:=HBoxContainer.new()
	meter_row.name="ConversationSpeakingRow"
	meter_row.alignment=BoxContainer.ALIGNMENT_END
	bubble_vbox.add_child(meter_row)
	var meter:=Meter.new()
	meter.audio_player=voice_player
	meter_row.add_child(meter)

	again_button = hud.find_child("Stage1Retry",true,false)

	# Reference Plan
	var ref_title_btn: Button = Button.new()
	ref_title_btn.text = "Reference Plan"
	ref_title_btn.flat = true
	ref_title_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	ref_title_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ref_title_btn.add_theme_font_size_override("font_size", 19)
	_stage1_bold(ref_title_btn)
	ref_title_btn.icon = preload("res://Stage1Assets/plan.svg")
	ref_title_btn.add_theme_color_override("font_color", Color("0c315b"))
	ref_title_btn.add_theme_color_override("font_hover_color", Color("117489"))
	ref_title_btn.pressed.connect(_open_reference_popup)
	UI.reference_heading(ref_title_btn)

	# Reference Plan ဧရိယာကို ကြီးမားကျယ်ဝန်းစွာ ချဲ့ထွင်ထားခြင်း (stretch_ratio = 1.45)
	var image_frame: PanelContainer = PanelContainer.new()
	image_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	image_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	image_frame.size_flags_stretch_ratio = 1.0
	image_frame.custom_minimum_size.y = 200

	image_frame.add_theme_stylebox_override("panel", _stage1_surface(Color("fdfefe"), Color("24a8eb"), 18, 7))
	var reference_card := PanelContainer.new()
	reference_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reference_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	reference_card.name = "Stage1ReferenceCard"
	var reference_surface=_stage1_glass("panel",10);reference_surface.content_margin_top=4;reference_surface.content_margin_bottom=12
	reference_card.add_theme_stylebox_override("panel",reference_surface)
	UI.Gloss.bind_panel(reference_card,"panel",reference_card.get_theme_stylebox("panel"))
	left.add_child(reference_card)
	var ref_contents := VBoxContainer.new()
	ref_contents.add_theme_constant_override("separation", 8)
	reference_card.add_child(ref_contents)
	ref_contents.add_child(ref_title_btn)
	ref_contents.add_child(image_frame)

	var loaded_tex: Texture2D = _load_reference_texture()
	ref_viewer = ReferencePlanViewer.new(loaded_tex, false)
	ref_viewer.custom_minimum_size.y = 190
	ref_viewer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ref_viewer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ref_viewer.clicked_to_open_popup.connect(_open_reference_popup)
	image_frame.add_child(ref_viewer)
	ref_viewer.modulate.a = 0.0

	# --- ညာဘက်ခြမ်း (Drawing Area) ---
	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.custom_minimum_size.x = 0
	right_panel.size_flags_stretch_ratio = 13.0
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.name = "Stage1DrawingCard"
	var drawing_surface=_stage1_glass("panel",8);drawing_surface.content_margin_top=4;drawing_surface.content_margin_bottom=18
	right_panel.add_theme_stylebox_override("panel",drawing_surface)
	UI.Gloss.bind_panel(right_panel,"panel",right_panel.get_theme_stylebox("panel"))
	split.add_child(right_panel)

	var right: VBoxContainer = VBoxContainer.new()
	right.add_theme_constant_override("separation", 14)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.add_child(right)

	var drawing_heading := _label("Layout Drawing Area", 20, "061a4f")
	_stage1_bold(drawing_heading)
	UI.decorate_heading(drawing_heading,"pencil")
	UI.inset_text(drawing_heading)
	drawing_heading.name = "Stage1DrawingHeading"
	right.add_child(drawing_heading)
	var drawing_hint := _label("1 Small Grid = 100 mm (e.g., 1,000 mm = 10 grids) | Click points to draw (straight or angled) | Drag = Move", 15, "08235a")
	var hint_font=UI.font(true).duplicate();hint_font.spacing_top=-8 if current_lang!="mm" else 0;hint_font.spacing_bottom=hint_font.spacing_top;drawing_hint.add_theme_font_override("font",hint_font)
	UI.inset_text(drawing_hint)
	drawing_hint.name = "Stage1DrawingHint"
	right.add_child(drawing_hint)
	# Compact tools grouped together; each callback retains its original function.
	var toolbar := HBoxContainer.new()
	toolbar.name = "Stage1DrawingToolbar"
	toolbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toolbar.add_theme_constant_override("separation", 10)
	right.add_child(toolbar)

	var tools_frame := PanelContainer.new()
	tools_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tools_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	toolbar.add_child(tools_frame)
	var tools_row := HBoxContainer.new()
	tools_row.name = "Stage1SixToolGroup"
	tools_row.add_theme_constant_override("separation", 10)
	tools_frame.add_child(tools_row)

	var add_tool := func(label_text: String, action: Callable, min_width: float, warning: bool = false) -> void:
		var button := _button(label_text, action, min_width)
		button.name = "Stage1Tool" + label_text.replace(" ", "")
		button.custom_minimum_size.y = 38
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.clip_text = false
		button.add_theme_font_size_override("font_size", 14)
		_compact_button_style(button, warning)
		var kind: String = {"Undo":"undo","Redo":"redo","Delete Last":"trash","Delete":"trash","Zoom In":"zoom","Zoom Out":"zoomout"}[label_text]
		button.icon = UI.icon(kind)
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		button.add_theme_color_override("icon_normal_color",Color("0751a8") if warning else Color("006dff"))
		button.add_theme_color_override("icon_hover_color",UI.INK)
		button.add_theme_constant_override("icon_max_width",22)
		tools_row.add_child(button)
	add_tool.call("Undo", _undo, 80)
	add_tool.call("Redo", _redo, 80)
	add_tool.call("Delete Last", _delete, 124, true)
	add_tool.call("Delete", func() -> void: canvas.delete_selected_line(), 92, true)
	add_tool.call("Zoom In", _zoom_in, 106)
	add_tool.call("Zoom Out", _zoom_out, 116)

	# Separate Reset control keeps its original reset-view (zoom/pan) behavior.
	var reset_view_button := _button("Reset", _reset_view, 98)
	reset_view_button.name = "Stage1ResetView"
	reset_view_button.tooltip_text = "Reset drawing view (zoom and pan)"
	reset_view_button.custom_minimum_size = Vector2(72, 38)
	reset_view_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	reset_view_button.add_theme_font_size_override("font_size", 14)
	_compact_button_style(reset_view_button)
	# All seven tools share the same glass toolbar, preserving both Reset actions.
	tools_row.add_child(reset_view_button)

	var drawing_frame := PanelContainer.new()
	drawing_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drawing_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	drawing_frame.add_theme_stylebox_override("panel", _stage1_surface(Color.WHITE, Color("18a9ef"), 19, 1))
	right.add_child(drawing_frame)
	canvas = CanvasScript.new()
	canvas.custom_minimum_size = Vector2(450, 320)
	canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas.drawing_status_changed.connect(_on_drawing_status)
	drawing_frame.add_child(canvas)
	var canvas_mask=ShaderMaterial.new();canvas_mask.shader=preload("res://UIAssets/rounded-canvas.gdshader");canvas.material=canvas_mask
	var fit_canvas_mask=func():canvas_mask.set_shader_parameter("canvas_size",canvas.size)
	canvas.resized.connect(fit_canvas_mask);fit_canvas_mask.call_deferred()
	canvas.set_drawing_enabled(true)

	var footer: HBoxContainer = HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	var footer_margin:=MarginContainer.new()
	footer_margin.add_theme_constant_override("margin_left",12)
	footer_margin.add_theme_constant_override("margin_right",12)
	footer_margin.add_theme_constant_override("margin_bottom",8)
	screen_layout.add_child(footer_margin)
	var footer_surface:=PanelContainer.new()
	footer_surface.add_theme_stylebox_override("panel",UI.box(Color("e5f0ff"),Color("d6e8fc"),12,6))
	footer_margin.add_child(footer_surface)
	footer_surface.add_child(footer)

	status_panel = PanelContainer.new()
	status_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var status_spacing=StyleBoxEmpty.new();status_spacing.content_margin_left=16
	status_panel.add_theme_stylebox_override("panel",status_spacing)
	footer.add_child(status_panel)

	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 15)
	status_panel.add_child(status_row)
	_stage1_status_icon = PanelContainer.new()
	_stage1_status_icon.custom_minimum_size = Vector2(24, 24)
	_stage1_status_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_stage1_status_icon.add_theme_stylebox_override("panel", _stage1_surface(Color("cd5551"), Color("d77f79"), 18, 3))
	_stage1_status_icon.visible = false
	status_row.add_child(_stage1_status_icon)
	_stage1_status_mark = _label("!", 14, "ffffff")
	var information_font=UI.font(true).duplicate();information_font.spacing_top=-5;information_font.spacing_bottom=-5;_stage1_status_mark.add_theme_font_override("font",information_font)
	_stage1_status_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage1_status_mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stage1_status_icon.add_child(_stage1_status_mark)
	status_label = _label("Draw the requested layout, then click Check Answer.", 16, "08235a")
	status_label.custom_minimum_size.y = 30
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_row.add_child(status_label)

	ok_button = _button("Check Answer", _confirm)
	ok_button.name = "Stage1CheckAnswer"
	ok_button.icon = UI.icon("check")
	ok_button.add_theme_constant_override("icon_max_width", 23)
	ok_button.custom_minimum_size = Vector2(224, 42)
	_compact_button_style(ok_button, false, true)
	ok_button.set_meta("gloss_keep_primary_fill",true)
	UI.Gloss.bind_button(ok_button,true)
	ok_button.add_theme_color_override("font_disabled_color",Color("e1f0ff"))
	ok_button.add_theme_color_override("icon_disabled_color",Color("e1f0ff"))
	var check_font=UI.font(true).duplicate();check_font.spacing_top=0 if current_lang=="mm" else -10;check_font.spacing_bottom=check_font.spacing_top;ok_button.add_theme_font_override("font",check_font)
	ok_button.add_theme_font_size_override("font_size",18 if current_lang=="mm" else (20 if current_lang=="jp" else 22))
	footer.add_child(ok_button)

	_build_reference_popup(loaded_tex)

func _style_request_text() -> void:
	var dialogue_font:=UI.font(current_lang=="jp",current_lang).duplicate() as FontVariation
	dialogue_font.spacing_top=0 if current_lang=="mm" else (-4 if current_lang=="jp" else -1)
	dialogue_font.spacing_bottom=dialogue_font.spacing_top
	if current_lang == "en":
		dialogue_font.variation_opentype = {2003265652: 550.0}
	request_label.add_theme_font_override("normal_font",dialogue_font)
	request_label.add_theme_font_size_override("normal_font_size",14 if current_lang=="mm" else 16)
	request_label.add_theme_constant_override("line_separation",6 if current_lang=="mm" else (3 if current_lang=="en" else 5))

func _update_lang_buttons_style() -> void:
	if is_instance_valid(request_label):
		_style_request_text()
	if is_instance_valid(_stage1_language_picker):
		UI.update_language_switcher(_stage1_language_picker,current_lang)
	var active_s := _stage1_surface(Color("187f95"), Color("77bdc9"), 11, 5)
	var inactive_s := _stage1_surface(Color("f1f8fa"), Color("adced9"), 11, 5)
	for pair in [[jp_lang_btn,"jp"],[mm_lang_btn,"mm"],[en_lang_btn,"en"]]:
		var button: Button = pair[0]
		if not is_instance_valid(button):continue
		var active: bool = current_lang == pair[1]
		button.add_theme_stylebox_override("normal",active_s if active else inactive_s)
		button.add_theme_stylebox_override("hover",active_s if active else inactive_s)
		button.add_theme_color_override("font_color",Color.WHITE if active else Color("245366"))

func _switch_language(lang: String) -> void:
	Progress.set_language(lang)
	if current_lang == lang:
		return
	_stop_voice()
	current_lang = lang
	_update_lang_buttons_style()
	speaker_name_label.text = DIALOGUE_TEXTS[current_lang]["speaker"]
	_sync_stage1_retry_text()
	if last_eval_state == "correct":
		request_label.visible = false
		feedback_divider.visible = false
		feedback_label.visible = true
		feedback_label.text = DIALOGUE_TEXTS[current_lang]["correct"]
		# Hide the button while the current-language thank-you voice is playing.
		_play_voice("correct")
	elif last_eval_state == "wrong":
		request_label.visible = true
		request_label.text = UI.bullet_text(DIALOGUE_TEXTS[current_lang]["request"])
		request_label.visible_characters = -1
		feedback_divider.visible = true
		feedback_label.visible = true
		feedback_label.text = DIALOGUE_TEXTS[current_lang]["wrong"]
		again_button.visible = true
		_sync_stage1_retry_text()
		_play_voice("wrong")
	else:
		if ref_viewer != null:
			ref_viewer.modulate.a = 0.0
		request_label.visible = true
		request_label.text = UI.bullet_text(DIALOGUE_TEXTS[current_lang]["request"])
		request_label.visible_characters = -1
		feedback_label.visible = false
		_play_voice("talk")
	UI.set_customer_feedback(dialog_bubble,{"correct":"correct","wrong":"incorrect"}.get(last_eval_state,"neutral"),false)

func _build_reference_popup(tex: Texture2D) -> void:
	popup_overlay = ColorRect.new()
	popup_overlay.color = Color(0.06, 0.09, 0.16, 0.78)
	popup_overlay.visible = false
	popup_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(popup_overlay)
	popup_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	popup_overlay.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			popup_overlay.visible = false
	)

	var center_margin: MarginContainer = MarginContainer.new()
	center_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		center_margin.add_theme_constant_override("margin_" + side, 36)
	popup_overlay.add_child(center_margin)

	var modal_card: PanelContainer = PanelContainer.new()
	modal_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	modal_card.add_theme_stylebox_override("panel", _style("ffffff", "94a3b8"))
	center_margin.add_child(modal_card)

	var modal_vbox: VBoxContainer = VBoxContainer.new()
	modal_vbox.add_theme_constant_override("separation", 10)
	modal_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	modal_card.add_child(modal_vbox)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	modal_vbox.add_child(header)

	var title: Label = _label("Reference Plan", 18, "0f172a")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	header.add_child(_button("Zoom +", func(): popup_viewer.zoom_by(1.28), 85))
	header.add_child(_button("Zoom -", func(): popup_viewer.zoom_by(0.78), 85))
	header.add_child(_button("100%", func(): popup_viewer.reset_zoom(), 75))
	header.add_child(_button("Close", func(): popup_overlay.visible = false, 90))

	var viewer_frame: PanelContainer = PanelContainer.new()
	viewer_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewer_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	viewer_frame.add_theme_stylebox_override("panel", _style("f8fafc", "cbd5e1"))
	modal_vbox.add_child(viewer_frame)

	popup_viewer = ReferencePlanViewer.new(tex, true)
	popup_viewer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	popup_viewer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	viewer_frame.add_child(popup_viewer)

func _open_reference_popup() -> void:
	if ref_viewer != null and ref_viewer.modulate.a < 0.99:
		return
	if popup_overlay:
		popup_overlay.visible = true
		popup_viewer.play_boundary_hint()

# Keep the conversation at the beginning instead of jumping down while typing.
func _scroll_dialog_to_bottom() -> void:
	await get_tree().process_frame
	if is_instance_valid(dialog_scroll):
		dialog_scroll.scroll_vertical = 0

func _type_rich_text(target_rich: RichTextLabel, bbcode_msg: String, duration: float = 1.6) -> void:
	typing_token += 1
	var my_token: int = typing_token
	target_rich.text = bbcode_msg
	target_rich.visible_characters = 0
	var total_chars: int = maxi(1, target_rich.get_total_character_count())
	var delay: float = duration / float(total_chars)
	for i in range(1, total_chars + 1):
		if not is_inside_tree() or my_token != typing_token:
			return
		target_rich.visible_characters = i
		if i % 10 == 0:
			_scroll_dialog_to_bottom()
		await get_tree().create_timer(delay, false).timeout
	target_rich.visible_characters = -1
	await _scroll_dialog_to_bottom()

func _type_text(target_label: Label, message: String, duration: float = 1.6) -> void:
	typing_token += 1
	var my_token: int = typing_token
	target_label.text = ""
	var delay: float = duration / float(maxi(1, message.length()))
	for i in range(message.length()):
		if not is_inside_tree() or my_token != typing_token:
			return
		target_label.text += message.substr(i, 1)
		if i % 10 == 0:
			_scroll_dialog_to_bottom()
		await get_tree().create_timer(delay, false).timeout
	await _scroll_dialog_to_bottom()

func _reveal_reference_after_talk() -> void:
	if ref_viewer == null or not is_instance_valid(ref_viewer):
		return
	var fade := create_tween()
	fade.tween_property(ref_viewer, "modulate:a", 1.0, 0.65)
	fade.tween_callback(ref_viewer.play_boundary_hint)

func _run_conversation() -> void:
	_stage1_started_once=false
	if ref_viewer != null:
		ref_viewer.modulate.a = 0.0
	speaker_name_label.text = DIALOGUE_TEXTS[current_lang]["speaker"]
	is_drawing_started = false
	conversation_finished = false
	canvas.set_drawing_enabled(false)
	ok_button.disabled=true
	request_label.visible = true
	request_label.text = UI.bullet_text(DIALOGUE_TEXTS[current_lang]["request"])
	request_label.visible_characters = -1
	_set_status("Listen to your customer before drawing.", false)
	_play_voice("talk")

func _set_status(value: String, error: bool, success: bool = false) -> void:
	status_label.text = LocaleManager.text(value)
	if is_instance_valid(_stage1_status_icon):
		_stage1_status_icon.visible = true
		_stage1_status_icon.add_theme_stylebox_override("panel", _stage1_surface(Color("c95654") if error else (Color("4a9a78") if success else Color("087dff")), Color.TRANSPARENT, 12, 0))
		_stage1_status_mark.text = "!" if error else ("✓" if success else "i")
	if error:
		status_panel.add_theme_stylebox_override("panel", _stage1_glass("danger", 8))
		status_label.add_theme_color_override("font_color", Color("991b1b"))
	elif success:
		status_panel.add_theme_stylebox_override("panel", _stage1_glass("speech", 8))
		status_label.add_theme_color_override("font_color", Color("14532d"))
	else:
		var status_spacing=StyleBoxEmpty.new();status_spacing.content_margin_left=16
		status_panel.add_theme_stylebox_override("panel",status_spacing)
		status_label.add_theme_color_override("font_color", Color("143b63"))

func _on_drawing_status(message: String) -> void:
	if is_drawing_started:
		_set_status(message, false)

func _undo() -> void:
	if is_drawing_started: canvas.undo_line()
func _redo() -> void:
	if is_drawing_started: canvas.redo_line()
func _delete() -> void:
	if is_drawing_started: canvas.delete_last_line()
func _zoom_in() -> void: canvas.zoom_in()
func _zoom_out() -> void: canvas.zoom_out()
func _reset_view() -> void: canvas.reset_view()

func _clear() -> void:
	if is_drawing_started:
		_reset_feedback_ui()
		canvas.clear_canvas()
		canvas.set_drawing_enabled(true)

func _on_start_pressed() -> void:
	if not conversation_finished or is_typing_message:
		return
	is_drawing_started = true
	canvas.set_drawing_enabled(true)
	_set_status("Drawing started! Click points on the grid to draw the layout.", false)

func _reset_feedback_ui() -> void:
	if last_eval_state=="correct":StageRating.begin(1,true)
	_stop_voice()
	ok_button.disabled=false
	stage_transition_running = false
	ok_button.text = UI.text("Check Answer")
	last_eval_state = "none"
	request_label.visible = true
	request_label.text = UI.bullet_text(DIALOGUE_TEXTS[current_lang]["request"])
	request_label.visible_characters = -1
	feedback_divider.visible = false
	feedback_label.visible = false
	feedback_label.text = ""
	again_button.visible = true
	_sync_stage1_retry_text()
	UI.set_customer_feedback(dialog_bubble,"neutral")

func _sync_stage1_retry_text() -> void:
	if not is_instance_valid(again_button):return
	var caption: String
	if last_eval_state=="wrong":
		caption={"en":"Try Again","jp":"もう一度","mm":"ထပ်ကြိုးစားမည်"}.get(current_lang,"Try Again")
	else:
		caption={"en":"Retry","jp":"やり直す","mm":"ပြန်စမည်"}.get(current_lang,"Retry")
	again_button.tooltip_text=caption
	# The compact header keeps its Retry label while the tooltip reflects the attempt.

func _on_again_pressed() -> void:
	# Full fresh attempt: clear drawing, reset score and replay the question.
	typing_token += 1
	StageRating.begin(1,true)
	_reset_feedback_ui()
	canvas.clear_canvas()
	canvas.reset_view()
	Progress.open_stage(1)
	canvas.set_drawing_enabled(false)
	is_drawing_started = false
	_run_conversation()

func _confirm() -> void:
	if not conversation_finished or not is_drawing_started:
		return
	ok_button.disabled = true
	again_button.visible = true

	var is_correct: bool = canvas.analyze_reference()

	if is_correct:
		StageRating.finish(1)
		Progress.unlock_level(2)
		last_eval_state = "correct"
		request_label.visible = false
		feedback_divider.visible = false
		feedback_label.visible = true
		UI.set_customer_feedback(dialog_bubble,"correct")
		feedback_label.add_theme_color_override("font_color", Color("14532d"))
		_set_status("Please wait for the customer to finish speaking.", false, true)
		feedback_label.text = DIALOGUE_TEXTS[current_lang]["correct"]
		_play_voice("correct")
	else:
		StageRating.mistake(1)
		last_eval_state = "wrong"
		canvas.set_drawing_enabled(false)
		request_label.visible = true
		feedback_divider.visible = true
		feedback_label.visible = true
		UI.set_customer_feedback(dialog_bubble,"incorrect")
		feedback_divider.color = Color("d6a49a")
		feedback_label.add_theme_color_override("font_color", Color("b91c1c"))
		_set_status("Red highlighted parts on the drawing are incorrect. Click 'Try Again'.", true)
		feedback_label.text = DIALOGUE_TEXTS[current_lang]["wrong"]
		_play_voice("wrong")
		again_button.visible = true
		_sync_stage1_retry_text()
		await _scroll_dialog_to_bottom()
	ok_button.disabled = last_eval_state=="correct"

# ---------------- Recorded voices and synchronized subtitles ----------------
func _voice_path(kind: String) -> String:
	if current_lang == "en":
		match kind:
			"talk": return "res://Question eng stage 1.mp3"
			"wrong": return "res://Stage 1 eng wrong.mp3"
			"correct": return "res://Stage 1 eng thanks.mp3"
	if current_lang == "jp":
		match kind:
			"talk": return "res://Talk.mp3"
			"wrong": return "res://Wrong.mp3"
			"correct": return "res://Arigatou.mp3"
	# Myanmar voice uses the user's supplied MP3 filenames.
	else:
		match kind:
			"talk": return "res://Question mm stage 1.mp3"
			"wrong": return "res://Wrongmm.mp3"
			"correct": return "res://Thanksmm.mp3"
	return ""

func _play_voice(kind: String) -> void:
	_stop_voice()
	voice_kind = kind
	if kind=="talk":
		conversation_finished=false
		is_drawing_started=false
		canvas.set_drawing_enabled(false)
		ok_button.disabled=true
	var voice_path: String = _voice_path(kind)
	var target: Control = request_label if kind == "talk" else feedback_label
	voice_caption = target
	voice_segment_texts.clear()
	voice_segment_times.clear()
	voice_last_visible = -1
	if kind == "talk":
		request_label.text = UI.bullet_text(DIALOGUE_TEXTS[current_lang]["request"])
	else:
		feedback_label.text = DIALOGUE_TEXTS[current_lang][kind]
	if not ResourceLoader.exists(voice_path):
		if kind == "talk":
			_on_voice_finished()
		# No matching MP3: show the full text, then allow the user to continue.
		if target is RichTextLabel:
			request_label.visible_characters = -1
		if kind == "correct" and last_eval_state == "correct":
			_finish_without_audio(_dialogue_generation)
		return
	var stream: AudioStream = load(voice_path) as AudioStream
	if stream == null:
		if kind == "talk":
			_on_voice_finished()
		if kind == "correct" and last_eval_state == "correct":
			_finish_without_audio(_dialogue_generation)
		return
	voice_player.stream = stream
	# Timestamp groups match spoken sentences, including pauses.
	# Small edits to the MP3 may require adjustments to these times.
	if current_lang == "jp" and kind == "talk":
		voice_segment_texts = [
			"キッチンのリフォームを考えています。\n",
			"図面はあったけど、よくわかりません。\n",
			"必要なエリアをきれいに描いてもらえますか？\n",
			"リビングダイニングとキッチンの間取りを正確に知りたいです。"
		]
		voice_segment_times = [0.0, 3.29, 6.79, 10.50, stream.get_length()]
	elif current_lang == "jp" and kind == "correct":
		voice_segment_texts = ["よくわかりました。\n", "ありがとうございます。"]
		voice_segment_times = [0.0, 2.21, stream.get_length()]
	elif current_lang in ["en", "mm"] and kind == "talk":
		# Use the displayed copy as the caption source so revisions cannot drift.
		var sentences: PackedStringArray = str(DIALOGUE_TEXTS[current_lang]["request"]).split("\n")
		for index in range(sentences.size()):
			voice_segment_texts.append(sentences[index] + ("\n" if index < sentences.size() - 1 else ""))
		# Sentence onsets measured in the supplied English and Myanmar recordings.
		if current_lang == "en":
			voice_segment_times = [0.0, 3.03, 6.67, 10.47, stream.get_length()]
		else:
			voice_segment_times = [0.0, 4.39, 9.64, 15.40, stream.get_length()]
	elif current_lang == "mm" and kind == "correct":
		voice_segment_texts = ["သေချာနားလည်သွားပါပြီ။\n", "ကျေးဇူးအများကြီးတင်ပါတယ်။"]
		voice_segment_times = [0.0, 2.7, stream.get_length()]
	else:
		voice_segment_texts = [str(DIALOGUE_TEXTS[current_lang]["request" if kind == "talk" else kind])]
		voice_segment_times = [0.0, stream.get_length()]
	if kind=="talk":
		for i in range(voice_segment_texts.size()):
			var segment: String=voice_segment_texts[i]
			voice_segment_texts[i]=UI.bullet_text(segment)+("\n" if segment.ends_with("\n") else "")
	if target is RichTextLabel:
		# Reveal characters in sync with the voice on Desktop and Web.
		request_label.visible_characters = mini(7,request_label.get_total_character_count())
	else:
		feedback_label.text = voice_segment_texts[0].substr(0,mini(6,voice_segment_texts[0].length()))
	voice_player.play()

func _process(_delta: float) -> void:
	if conversation_finished and last_eval_state=="none":StageRating.advance(1,_delta)
	if voice_player == null or not voice_player.playing or voice_player.stream_paused or voice_caption == null:
		return
	# Lead subtitles by a fraction of a second so the voice never gets ahead.
	var elapsed: float = voice_player.get_playback_position() + 0.32
	var displayed: String = ""
	for i in range(voice_segment_texts.size()):
		var t0: float = voice_segment_times[i]
		var t1: float = voice_segment_times[i + 1]
		var segment: String = voice_segment_texts[i]
		if elapsed >= t1:
			displayed += segment
		elif elapsed > t0:
			var fraction: float = clampf((elapsed - t0) / maxf(t1 - t0, 0.01), 0.0, 1.0)
			displayed += segment.substr(0, int(floor(float(segment.length()) * fraction)))
			break
		else:
			break
	if voice_caption == request_label:
		# RichTextLabel text has no markup for the Japanese spoken version.
		var visible: int = mini(displayed.length(), request_label.get_total_character_count())
		if visible != voice_last_visible:
			request_label.visible_characters = visible
			voice_last_visible = visible
	else:
		feedback_label.text = displayed

func _stop_voice() -> void:
	_dialogue_generation += 1
	_completion_voice_finished=false
	if voice_player != null:
		voice_player.stop()
		voice_player.stream_paused = false

func _toggle_voice_pause() -> void:
	if voice_player == null:
		return
	if voice_player.playing and not voice_player.stream_paused:
		voice_player.stream_paused = true
	elif voice_player.stream_paused:
		voice_player.stream_paused = false
	else:
		_replay_voice()

func _replay_voice() -> void:
	var kind: String = voice_kind
	if kind == "":
		kind = "talk"
	_play_voice(kind)

func _on_voice_finished() -> void:
	if voice_caption == request_label:
		request_label.visible_characters = -1
		if not _stage1_started_once:
			StageRating.begin(1)
			_stage1_started_once=true
		conversation_finished=true
		is_drawing_started=true
		canvas.set_drawing_enabled(true)
		ok_button.disabled=false
		_set_status("Draw the requested layout, then click OK.", false)
		_reveal_reference_after_talk()
	elif voice_caption == feedback_label and voice_kind != "":
		feedback_label.text = DIALOGUE_TEXTS[current_lang][voice_kind]
		if voice_kind == "correct" and last_eval_state == "correct":
			_completion_voice_finished=true
			_start_auto_stage_transition()


func _finish_without_audio(generation: int) -> void:
	# Keep the final response readable if a recorded clip is unavailable.
	var duration := clampf(float(DIALOGUE_TEXTS[current_lang]["correct"].length())*0.045,1.2,3.0)
	await get_tree().create_timer(duration,false).timeout
	if generation==_dialogue_generation and last_eval_state=="correct" and is_inside_tree():
		_on_voice_finished()

func _start_auto_stage_transition() -> void:
	if stage_transition_running or not _completion_voice_finished or last_eval_state != "correct" or not is_inside_tree():
		return
	stage_transition_running = true
	var generation := _dialogue_generation
	await get_tree().create_timer(0.35,false).timeout
	if generation!=_dialogue_generation or not _completion_voice_finished or last_eval_state!="correct" or not is_inside_tree():
		stage_transition_running=false
		return
	_set_status("Stage 1 complete. Continue when you are ready.", false, true)
	_run_stage_transition()

func _run_stage_transition() -> void:
	var overlay := preload("res://StageCompleteOverlay.gd").new()
	overlay.name = "Stage1CompleteOverlay"
	overlay.configure("Stage 1 complete!","The LDK boundary matches the reference plan.","Next Stage","View Levels")
	overlay.next_requested.connect(func():
		_stop_voice()
		get_tree().change_scene_to_file("res://stage_2.tscn")
	)
	overlay.levels_requested.connect(func():
		Progress.show_levels_on_open = true
		get_tree().change_scene_to_file("res://GameMenu.tscn")
	)
	overlay.home_requested.connect(func():
		_stop_voice()
		Progress.show_home_on_open=true
		Progress.show_levels_on_open=false
		get_tree().change_scene_to_file("res://GameMenu.tscn")
	)
	overlay.retry_requested.connect(func():
		_stop_voice()
		_suspend_session_save()
		Progress.open_stage(1)
		Progress.launch_from_level_menu=true
		get_tree().change_scene_to_file("res://main.tscn")
	)
	add_child(overlay)

# Show the menu ON TOP of the running scene. Do not lose the drawing or timer.
func _open_game_menu() -> void:
	StageRating.checkpoint(true)
	_save_session()
	if is_instance_valid(_pause_menu):
		return
	_voice_paused_for_menu = voice_player != null and voice_player.playing and not voice_player.stream_paused
	if _voice_paused_for_menu:
		voice_player.stream_paused = true
	var overlay := preload("res://GameMenu.tscn").instantiate() as Control
	overlay.set("is_pause_overlay", true)
	overlay.set("pause_level", 1)
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.connect("resume_requested", Callable(self, "_resume_from_game_menu"))
	_pause_menu = overlay
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().paused = true


func _resume_from_game_menu() -> void:
	get_tree().paused = false
	if is_instance_valid(_pause_menu):
		_pause_menu.queue_free()
	_pause_menu = null
	var chosen_lang: String = Progress.get_language()
	if chosen_lang != current_lang:
		_switch_language(chosen_lang)
	elif _voice_paused_for_menu and voice_player != null:
		voice_player.stream_paused = false
	_voice_paused_for_menu = false

func _save_session() -> void:
	if _session_save_suspended or Progress.resume_stage()!=1 or not is_instance_valid(canvas) or last_eval_state=="correct": return
	Progress.save_drawing(canvas.lines,canvas.zoom_level,canvas.pan)

func _suspend_session_save() -> void:
	_session_save_suspended=true

func _exit_tree() -> void:
	StageRating.checkpoint(true)
	_save_session()
