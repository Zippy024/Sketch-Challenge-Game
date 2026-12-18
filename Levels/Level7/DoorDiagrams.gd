extends Control

const UI = preload("res://KitchenUI.gd")
const Progress=preload("res://GameProgress.gd")
const CLEAR_LABELS={
 "KITCHEN DESIGN CHECKLIST":["တံခါးနှင့် ဗီရိုနေရာ", "ドアと収納の配置"],
 "TEST KITCHEN & DOOR CLEARANCE (Click to Try!)":["တံခါးဖွင့်ပြီး နေရာစမ်းကြည့်ပါ", "ドアを開けて配置を試す"],
 "1. Check Door Path":["၁။ တံခါးလမ်းကြောင်းကို ကြည့်ပါ", "1. 開閉範囲を確認"],
 "Arc = Door Leaf Swing Path (No Items!)":["မျဉ်းကွေးအတွင်း ပစ္စည်းမထားပါနှင့်", "円弧の内側に物を置かない"],
 "2. Fix Clashes":["၂။ မတိုက်မိအောင် ရွှေ့ပါ", "2. 干渉を解消"],
 "Move Cupboard clear OR switch to Sliding":["ဗီရိုရွှေ့ပါ သို့မဟုတ် ဘေးဆွဲတံခါးသုံးပါ", "収納を移動、または引き戸に変更"],
 "WD Swing (90°)":["ဖွင့်တံခါး (90°)", "片開き戸 (90°)"],
 "Sliding 片引き戸":["ဘေးဆွဲတံခါး", "片引き戸"],
 "Folding 折れ戸":["ခေါက်တံခါး", "折れ戸"],
 "Kitchen":["မီးဖိုချောင်", "キッチン"],
 "Cupboard":["ဗီရို", "収納"],
 "BLOCKED":["တိုက်နေသည်", "干渉あり"],
 "SAFE ✓":["လွတ်သည် ✓", "干渉なし ✓"],
 "Click to\nMove Here":["ဤနေရာသို့\nရွှေ့ရန် နှိပ်ပါ", "ここに移動"],
 "← Zero Front Swing Zone ✓":["ရှေ့ဘက် ဖွင့်လမ်းကြောင်းမလို ✓", "手前の開閉範囲なし ✓"],
 "! COLLISION: Move Cupboard OR switch door to Sliding!":["ဗီရိုကို အနီရောင်ဧရိယာမှ ရွှေ့ပါ။", "収納を赤い開閉範囲から移動してください。"],
 "✓ PASS: Door opens freely without hitting Kitchen/Cupboard!":["✓ တံခါးကို လွတ်လပ်စွာ ဖွင့်နိုင်ပါပြီ။", "✓ 物に当たらずドアを開けられます。"],
 "REAL FLOOR PLAN · CLICK ANY DOOR TO ZOOM":["တံခါးသင်္ကေတကို နှိပ်ပါ","図面のドアを選ぶ"],
 "ZOOM VIEW · THIS IS A DOOR!":["ရွေးထားသော တံခါး","選択したドア"],
 "WD 5 · Single Swing (片開き戸)":["WD 5 · ဖွင့်တံခါး","WD 5・片開き戸"],
 "WD 1 · Kitchen Entry Swing":["WD 1 · မီးဖိုချောင်ဝင်တံခါး","WD 1・キッチン入口"],
 "Washroom Door":["ဘေးဆွဲတံခါး","片引き戸"],
 "WIC Door":["ခေါက်တံခါး","折れ戸"],
 "Circle [WD/5] + 90° Arc\n= Door opening zone":["WD/5 နှင့် မျဉ်းကွေး\nတံခါးဖွင့်လမ်းကြောင်း","WD/5 と90°の円弧\nドアの開閉範囲"],
 "Look above Cupboard W1350:\nDoor opens inward — keep arc clear":["တံခါးက အတွင်းဘက် ဖွင့်ပါသည်\nလမ်းကြောင်းကို လွတ်ထားပါ","収納 W1350 上部を確認\n内開き範囲を空ける"],
 "Two door leaves + opening arcs\n= Keep both paths clear":["နံရံတစ်လျှောက် ဘေးဆွဲဖွင့်သည်","壁に沿って横に開く"],
 "Closet door leaves + opening arcs\n= Keep the entrance clear":["ရှေ့ဘက် ခေါက်ဖွင့်ရာကို လွတ်ထားပါ","手前に折り畳む範囲を空ける"],
 "Sliding":["ဘေးဆွဲ","引き戸"],"Folding":["ခေါက်","折れ戸"]}


signal hotspot_picked(option_idx: int)
signal learn_action(action: String, val: int)

enum Mode { INTERACTIVE_LEARN, QUIZ_CANVAS, REVIEW_CANVAS }

var mode: Mode = Mode.INTERACTIVE_LEARN
var lesson_index: int = 0
var focus_reveal:float=1.0
var _focus_tween:Tween
var focus_door: int = 0 # 0=WD5, 1=WD1, 2=Sliding, 3=Folding
var demo_door_type: int = 0 # 0=swing, 1=sliding, 2=folding
var demo_inside_zone: bool = true
var selected_mm: int = 900
var unit_seconds:float=0.0
var anim_t: float = 0.0
var playing: bool = true

var question_id: String = "q1_door_symbol_meaning"
var selected_option: int = -1
var correct_option: int = 1
var option_labels: Array[String] = ["A", "B", "C"]

var _hitboxes: Array[Dictionary] = []
var _hovered_id: String = ""
var _last_origin: Vector2 = Vector2.ZERO
var _last_scale: float = 1.0

static var _tex_cache: Dictionary = {}

static func _load_tex(res_path: String) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path]
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		tex = ResourceLoader.load(res_path) as Texture2D
	if tex == null:
		var abs_path := ProjectSettings.globalize_path(res_path)
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	_tex_cache[res_path] = tex
	return tex

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)
	set_process(true)

func focus_on_door(index:int) -> void:
	focus_door=clampi(index,0,3)
	if _focus_tween!=null:_focus_tween.kill()
	focus_reveal=0.0
	_focus_tween=create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_focus_tween.tween_method(func(value:float):focus_reveal=value;queue_redraw(),0.0,1.0,.65)
	queue_redraw()

func set_playing(value: bool) -> void:
	playing = value

func _process(delta: float) -> void:
	if not playing or not is_visible_in_tree():
		return
	unit_seconds+=delta
	anim_t = fmod(anim_t + delta * 0.35, 1.0)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if mode == Mode.REVIEW_CANVAS:
		return
	if event is InputEventMouseMotion:
		var vpos := ((event as InputEventMouseMotion).position - _last_origin) / maxf(0.001, _last_scale)
		var found := ""
		for hb: Dictionary in _hitboxes:
			if (hb.rect as Rect2).has_point(vpos):
				found = str(hb.id)
				break
		if found != _hovered_id:
			_hovered_id = found
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if not found.is_empty() else Control.CURSOR_ARROW
			queue_redraw()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var vpos := (mb.position - _last_origin) / maxf(0.001, _last_scale)
			for hb: Dictionary in _hitboxes:
				if (hb.rect as Rect2).has_point(vpos):
					if str(hb.kind) == "option":
						hotspot_picked.emit(int(hb.idx))
					else:
						learn_action.emit(str(hb.action), int(hb.val))
					accept_event()
					break

func _txt(pos: Vector2, msg: String, sz: int = 12, color: Color = UI.INK, bold: bool = false, centered: bool = true) -> void:
	if CLEAR_LABELS.has(msg):
		var language:String=Progress.get_language()
		if language in ["mm","jp"]:msg=CLEAR_LABELS[msg][0 if language=="mm" else 1]
	var f: Font = UI.font_for_text(msg, bold)
	var lines := msg.split("\n")
	var line_h := float(sz) * 1.25
	var start_y := pos.y - (float(lines.size() - 1) * line_h * 0.5)
	for i: int in range(lines.size()):
		var line := lines[i]
		var measured := f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, sz)
		var draw_pos := Vector2(pos.x + (-measured.x * 0.5 if centered else 0.0), start_y + float(i) * line_h + float(sz) * 0.35)
		draw_string(f, draw_pos, line, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, color)

func _draw_fitted_crop(res_path: String, dst: Rect2, src: Rect2) -> Rect2:
	var tex := _load_tex(res_path)
	if tex == null:
		draw_rect(dst, Color("eef4f8"))
		return dst
	var scale_f := minf(dst.size.x / src.size.x, dst.size.y / src.size.y)
	var draw_size := src.size * scale_f
	var draw_pos := dst.position + (dst.size - draw_size) * 0.5
	var placed := Rect2(draw_pos, draw_size)
	draw_texture_rect_region(tex, placed, src)
	return placed

func _draw_door_swing(hinge: Vector2, radius: float, start_ang: float, end_ang: float, open_frac: float, col: Color, fill_col: Color) -> void:
	var pts := PackedVector2Array([hinge])
	var steps := 24
	for i: int in range(steps + 1):
		var a := lerpf(start_ang, end_ang, float(i) / float(steps))
		pts.append(hinge + Vector2(cos(a), sin(a)) * radius)
	draw_colored_polygon(pts, fill_col)
	for i: int in range(steps):
		if i % 2 == 0:
			var a0 := lerpf(start_ang, end_ang, float(i) / float(steps))
			var a1 := lerpf(start_ang, end_ang, float(i + 1) / float(steps))
			draw_line(hinge + Vector2(cos(a0), sin(a0)) * radius, hinge + Vector2(cos(a1), sin(a1)) * radius, col, 2.0, true)
	var cur := lerpf(start_ang, end_ang, clampf(open_frac, 0.0, 1.0))
	draw_line(hinge, hinge + Vector2(cos(cur), sin(cur)) * radius, col, 4.5, true)
	draw_circle(hinge, 4.5, Color("dc2626"))

func _draw_dashed_rect(r: Rect2, col: Color, width: float = 2.0) -> void:
	var segs := [
		[r.position, Vector2(r.end.x, r.position.y)],
		[Vector2(r.end.x, r.position.y), r.end],
		[r.end, Vector2(r.position.x, r.end.y)],
		[Vector2(r.position.x, r.end.y), r.position],
	]
	for seg in segs:
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		var d := a.distance_to(b)
		var n := int(maxf(4.0, d / 10.0))
		for k: int in range(n):
			if k % 2 == 0:
				draw_line(a.lerp(b, float(k) / float(n)), a.lerp(b, float(k + 1) / float(n)), col, width, true)

func _draw_kitchen_unit(r: Rect2, label: String = "Kitchen", accent: Color = Color("475569")) -> void:
	draw_rect(r, Color("eef4f8"))
	draw_rect(r, accent, false, 2.2)
	# Sink icon on upper/left half
	if r.size.y > r.size.x:
		var sink_r := Rect2(r.position.x + 8, r.position.y + 12, r.size.x - 16, minf(48.0, r.size.y * 0.28))
		draw_rect(sink_r, Color.WHITE)
		draw_rect(sink_r, Color("64748b"), false, 1.5)
		draw_circle(sink_r.get_center(), 4.0, Color("64748b"))
		# Burners on lower half
		var by := r.end.y - 34.0
		draw_circle(Vector2(r.get_center().x - 9, by), 6.0, Color("64748b"))
		draw_circle(Vector2(r.get_center().x + 9, by), 6.0, Color("64748b"))
	else:
		var sink_r := Rect2(r.position.x + 12, r.position.y + 8, minf(52.0, r.size.x * 0.3), r.size.y - 16)
		draw_rect(sink_r, Color.WHITE)
		draw_rect(sink_r, Color("64748b"), false, 1.5)
		draw_circle(Vector2(r.end.x - 28, r.get_center().y), 6.0, Color("64748b"))
	_txt(r.get_center(), label, 11, Color("1e3a5f"), true)

func _draw() -> void:
	_hitboxes.clear()
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, Color("f7fbff"))
	var vw := 860.0
	var vh := 360.0 if mode == Mode.INTERACTIVE_LEARN else 410.0
	var s := minf(rect.size.x / vw, rect.size.y / vh)
	var ox := (rect.size.x - vw * s) * 0.5
	var oy := (rect.size.y - vh * s) * 0.5
	_last_origin = Vector2(ox, oy)
	_last_scale = s
	draw_set_transform(_last_origin, 0.0, Vector2.ONE * s)

	# Blueprint subtle grid background
	for gx: int in range(0, int(vw) + 1, 24):
		draw_line(Vector2(gx, 0), Vector2(gx, vh), Color("eaf3fa"), 1.0)
	for gy: int in range(0, int(vh) + 1, 24):
		draw_line(Vector2(0, gy), Vector2(vw, gy), Color("eaf3fa"), 1.0)

	if mode == Mode.INTERACTIVE_LEARN:
		if lesson_index == 0:
			_draw_beat_door_focus()
		elif lesson_index == 1:
			_draw_beat_door_meaning()
		elif lesson_index == 2:
			_draw_beat_door_avoid()
		elif lesson_index == 3:
			_draw_beat_mm_vs_feet()
		elif lesson_index == 6:
			_draw_unit_conventions()
		elif lesson_index == 4:
			_draw_beat_unit_bridge()
		else:
			_draw_interactive_tape_lab()
	else:
		pass # Quiz rendering lives in QuizIllustrations.gd.

func _draw_beat_door_focus() -> void:
	var pulse := 0.5 - 0.5 * cos(anim_t * TAU)
	# Left: Full Real JP Floor Plan with Door Highlights
	draw_rect(Rect2(12, 10, 520, 340), Color.WHITE)
	draw_rect(Rect2(12, 10, 520, 340), Color("8cbfe3"), false, 2.0)
	draw_rect(Rect2(20, 18, 290, 22), Color("0f5fa3"))
	_txt(Vector2(165, 29), "REAL FLOOR PLAN · CLICK ANY DOOR TO ZOOM", 10, Color.WHITE, true)

	var placed := _draw_fitted_crop("res://Levels/Level5/Assets/BuildingPlan.png", Rect2(20, 46, 504, 292), Rect2(310, 130, 770, 515))
	var rx := func(px: float) -> float: return placed.position.x + ((px - 310.0) / 770.0) * placed.size.x
	var ry := func(py: float) -> float: return placed.position.y + ((py - 130.0) / 515.0) * placed.size.y

	var spots := [
		[0, Vector2(rx.call(588.0), ry.call(335.0)), "WD 5", Color("0284c7")],
		[1, Vector2(rx.call(850.0), ry.call(365.0)), "WD 1", Color("dc2626")],
		[2, Vector2(rx.call(750.0), ry.call(310.0)), "Washroom", Color("0d9488")],
		[3, Vector2(rx.call(650.0), ry.call(370.0)), "WIC", Color("7c3aed")],
	]
	for sp in spots:
		var idx: int = sp[0]
		var center: Vector2 = sp[1]
		var tag: String = sp[2]
		var col: Color = sp[3]
		var active: bool = focus_door == idx
		var rad := 26.0 + (4.0 * pulse if active else 0.0)
		if active:
			draw_circle(center, rad, Color(col.r, col.g, col.b, 0.18))
		draw_arc(center, rad, 0, TAU, 28, col, 3.0 if active else 1.8)
		draw_rect(Rect2(center.x - 28, center.y - rad - 16, 56, 15), col if active else Color.WHITE)
		_txt(Vector2(center.x, center.y - rad - 9), tag, 9, Color.WHITE if active else col, true)
		_hitboxes.append({"id": "focus_%d" % idx, "rect": Rect2(center - Vector2.ONE * 28.0, Vector2.ONE * 56.0), "kind": "learn", "action": "focus_door", "val": idx})

	# Right: Magnified Zoom Lens Panel!
	draw_rect(Rect2(544, 10, 304, 340), Color.WHITE)
	draw_rect(Rect2(544, 10, 304, 340), Color("0284c7"), false, 2.2)
	draw_rect(Rect2(544, 10, 304, 34), Color("0f5fa3"))
	_txt(Vector2(696, 27), "ZOOM VIEW · THIS IS A DOOR!", 12, Color.WHITE, true)

	var zoom_box := Rect2(564, 54, 264, 174)
	var zoom_size:Vector2=zoom_box.size*lerpf(.88,1.0,focus_reveal)
	zoom_box=Rect2(zoom_box.get_center()-zoom_size*.5,zoom_size)
	draw_rect(zoom_box, Color("f8fcff"))
	var focus_titles := ["WD 5 · Single Swing (片開き戸)", "WD 1 · Kitchen Entry Swing", "Washroom Door", "WIC Door"]
	var focus_descs := [
		"Circle [WD/5] + 90° Arc\n= Door opening zone",
		"Look above Cupboard W1350:\nDoor opens inward — keep arc clear",
		"Two door leaves + opening arcs\n= Keep both paths clear",
		"Closet door leaves + opening arcs\n= Keep the entrance clear",
	]
	if focus_door == 0:
		_draw_fitted_crop("res://Levels/Level7/Assets/wd5_zoom.png", zoom_box.grow(-6), Rect2(0, 0, 137, 140))
	elif focus_door == 1:
		_draw_fitted_crop("res://Levels/Level5/Assets/BuildingPlan.png", zoom_box.grow(-4), Rect2(745, 295, 195, 155))
	elif focus_door == 2:
		_draw_fitted_crop("res://Levels/Level5/Assets/BuildingPlan.png", zoom_box.grow(-4), Rect2(705, 250, 140, 145))
	else:
		_draw_fitted_crop("res://Levels/Level5/Assets/BuildingPlan.png", zoom_box.grow(-4), Rect2(605, 325, 140, 120))
	draw_rect(zoom_box, Color("93c5fd"), false, 2.0)

	_txt(Vector2(696, 246), focus_titles[focus_door], 12, Color("0a589c"), true)
	_txt(Vector2(696, 274), focus_descs[focus_door], 11, Color("335166"), false)

	var chip_lbls := ["WD 5", "WD 1", "Washroom", "WIC"]
	for i: int in range(4):
		var cr := Rect2(558 + float(i) * 70.0, 308, 66, 30)
		var sel := focus_door == i
		var hov := _hovered_id == ("fchip_%d" % i)
		draw_rect(cr, Color("0284c7") if sel else (Color("eaf5ff") if hov else Color("f8fcff")))
		draw_rect(cr, Color("0284c7") if (sel or hov) else Color("b9d7ec"), false, 1.8)
		_txt(cr.get_center(), chip_lbls[i], 10, Color.WHITE if sel else Color("0f5fa3"), true)
		_hitboxes.append({"id": "fchip_%d" % i, "rect": cr, "kind": "learn", "action": "focus_door", "val": i})

func _draw_beat_door_meaning() -> void:
	var swing := clampf(anim_t * 1.4, 0.0, 1.0) if anim_t < 0.75 else clampf((1.0 - anim_t) / 0.25, 0.0, 1.0)
	# Left: Real WD/5 Zoomed Door Symbol Card
	draw_rect(Rect2(12, 10, 294, 340), Color.WHITE)
	draw_rect(Rect2(12, 10, 294, 340), Color("8cbfe3"), false, 2.0)
	draw_rect(Rect2(20, 18, 278, 26), Color("0f5fa3"))
	_txt(Vector2(159, 31), "DOOR SYMBOL IN DRAWING", 11, Color.WHITE, true)

	var zbox := Rect2(44, 62, 230, 182)
	draw_rect(zbox, Color("f8fcff"))
	_draw_fitted_crop("res://Levels/Level7/Assets/wd5_zoom.png", zbox.grow(-6), Rect2(0, 0, 137, 140))
	draw_rect(zbox, Color("0284c7"), false, 2.2)
	_txt(Vector2(159, 266), "Door Area = Door Leaf Swing Path", 12, Color("0a589c"), true)
	draw_rect(Rect2(26, 286, 266, 48), Color("fef2f2"))
	draw_rect(Rect2(26, 286, 266, 48), Color("fca5a5"), false, 1.8)
	_txt(Vector2(159, 310), "NO FURNITURE OR ITEMS ALLOWED\nINSIDE THIS SWING ZONE!", 11, Color("b91c1c"), true)

	# Right: Big Animated Leaf Swing Path Demonstration
	draw_rect(Rect2(318, 10, 530, 340), Color.WHITE)
	draw_rect(Rect2(318, 10, 530, 340), Color("8cbfe3"), false, 2.0)
	_txt(Vector2(583, 29), "HOW A DOOR LEAF SWINGS OPEN (NO-PLACEMENT ZONE)", 12, Color("0f5fa3"), true)

	var room := Rect2(354, 54, 458, 250)
	draw_rect(room, Color("fafcfe"))
	draw_rect(room, Color("334155"), false, 4.5)
	draw_line(Vector2(812, 76), Vector2(812, 246), Color("fafcfe"), 8.0)
	_draw_door_swing(Vector2(812, 76), 172.0, PI * 0.5, PI, swing, Color("dc2626"), Color(0.86, 0.15, 0.15, 0.14))
	draw_circle(Vector2(692, 146), 18.0, Color.WHITE)
	draw_arc(Vector2(692, 146), 18.0, 0, TAU, 24, Color("1e293b"), 1.6)
	_txt(Vector2(692, 146), "WD", 11, Color("1e293b"), true)
	_txt(Vector2(726, 198), "Door Leaf Path\n(Keep Empty!)", 12, Color("b91c1c"), true)

	draw_rect(Rect2(382, 102, 120, 146), Color("dcfce7"))
	draw_rect(Rect2(382, 102, 120, 146), Color("16a34a"), false, 2.0)
	_txt(Vector2(442, 175), "Safe Room\nSpace ✓", 12, Color("15803d"), true)
	_txt(Vector2(583, 326), "Quarter-circle arc shows exact sweep radius when door opens 90°", 11, Color("335166"), true)

func _unit_text(en:String,mm:String,jp:String) -> String:
	return {"en":en,"mm":mm,"jp":jp}.get(Progress.get_language(),en)
func _house_units_panel(x:float,metric:bool) -> void:
	var color:=Color("a16207") if metric else Color("0f5fa3")
	var background:=Color("fff9ed") if metric else Color("f0f8ff")
	draw_style_box(UI.box(background,color,10,0),Rect2(x+8,8,412,282))
	draw_rect(Rect2(x+20,18,388,25),color)
	_txt(Vector2(x+214,30),_unit_text("MILLIMETERS (mm)","မီလီမီတာ (mm)","ミリメートル（mm）") if metric else _unit_text("FEET & INCHES", "ပေ / လက်မ", "フィート・インチ"),13,Color.WHITE,true)
	# The same elevation and scale in both panels. 10 feet is the wall height,
	# measured to the eaves, not the roof ridge.
	var wall:=Rect2(x+112,82,144,180)
	draw_rect(wall,Color("fffdf6"));draw_rect(wall,Color("52697b"),false,2)
	var roof:=PackedVector2Array([Vector2(x+97,82),Vector2(x+184,49),Vector2(x+271,82)])
	draw_colored_polygon(roof,Color("cbdce8"));draw_polyline(roof,Color("52697b"),2,true)
	draw_line(Vector2(x+97,82),Vector2(x+271,82),Color("52697b"),2,true)
	var door:=Rect2(x+132,178,36,84) # 7 ft high, 3 ft wide.
	draw_rect(door,Color("cde6ed"));draw_rect(door,Color("52697b"),false,2)
	draw_circle(Vector2(x+161,222),2.5,Color("52697b"))
	var window:=Rect2(x+195,170,40,38)
	draw_rect(window,Color("def0fa"));draw_rect(window,Color("52697b"),false,2)
	draw_line(Vector2(window.get_center().x,window.position.y),Vector2(window.get_center().x,window.end.y),Color("52697b"),1.5)
	draw_line(Vector2(window.position.x,window.get_center().y),Vector2(window.end.x,window.get_center().y),Color("52697b"),1.5)
	draw_line(Vector2(x+98,263),Vector2(x+393,263),Color("657c8c"),2,true)
	# Person silhouette: 5 ft 6 in = 1676.4 mm, for visual scale only.
	var px:float=x+369
	draw_circle(Vector2(px,201),5,Color("6d879b"))
	draw_line(Vector2(px,209),Vector2(px,238),Color("6d879b"),6,true)
	for side in [-1,1]:
		draw_line(Vector2(px,216),Vector2(px+side*9,233),Color("6d879b"),4,true)
		draw_line(Vector2(px,237),Vector2(px+side*7,261),Color("6d879b"),4,true)
	# Height extension lines touch the eaves and the actual floor.
	for y in [82,262]:
		draw_line(Vector2(x+71,y),Vector2(x+112,y),color,1.3,true)
		draw_line(Vector2(x+70,y-4),Vector2(x+78,y+4),color,1.6,true)
	draw_line(Vector2(x+74,82),Vector2(x+74,262),color,1.4,true)
	_txt(Vector2(x+43,169),"4572\nmm" if metric else "15′ 0″",14,color,true)
	_txt(Vector2(x+43,206),_unit_text("Wall", "နံရံ", "壁高"),11,color,true)
	# Overall width, measured between the same wall faces.
	draw_line(Vector2(x+112,278),Vector2(x+256,278),color,1.3,true)
	for wx in [x+112,x+256]:draw_line(Vector2(wx,264),Vector2(wx,282),color,1.3,true)
	draw_rect(Rect2(x+167,269,110,17),background)
	_txt(Vector2(x+222,277),"3657.6 mm" if metric else "12′ 0″",12,color,true)
	_txt(Vector2(x+149,163),"2133.6 mm" if metric else "7′ 0″",11,color,true)
	_txt(Vector2(x+369,151),"1676.4" if metric else "5′ 6″",10,Color("52697b"),true)
func _draw_beat_mm_vs_feet() -> void:
	_house_units_panel(0,false)
	_house_units_panel(430,true)
	draw_style_box(UI.box(Color("e7f5ef"),Color("7bb8a1"),9,0),Rect2(20,304,820,45))
	_txt(Vector2(430,318),"15′ 0″ = 180″ = 4572 mm",19,Color("176149"),true)
	_txt(Vector2(430,338),_unit_text("Same house. Same size. Different units.","အိမ်ပုံတူ၊ အရွယ်တူ — ယူနစ်သာ ကွာပါသည်။","同じ家・同じ大きさ。単位だけが異なります。"),12,Color("31596a"),true)

func _draw_beat_door_avoid() -> void:
	var swing := clampf(anim_t * 1.5, 0.0, 1.0) if anim_t < 0.7 else clampf((1.0 - anim_t) / 0.3, 0.0, 1.0)

	# Left Panel: Kitchen Design Decision Checklist
	draw_rect(Rect2(12, 10, 330, 340), Color.WHITE)
	draw_rect(Rect2(12, 10, 330, 340), Color("8cbfe3"), false, 2.0)
	draw_rect(Rect2(20, 18, 248, 24), Color("0f5fa3"))
	_txt(Vector2(144, 30), "KITCHEN DESIGN CHECKLIST", 11, Color.WHITE, true)

	var placed := _draw_fitted_crop("res://Levels/Level5/Assets/BuildingPlan.png", Rect2(20, 50, 314, 178), Rect2(550, 230, 420, 355))
	draw_rect(placed, Color("cbd5e1"), false, 1.4)

	var cards := [
		["1. Check Door Path", "Arc = Door Leaf Swing Path (No Items!)", Color("dc2626"), Color("fef2f2")],
		["2. Fix Clashes", "Move Cupboard clear OR switch to Sliding", Color("0f766e"), Color("f0fdf4")],
	]
	for idx: int in range(2):
		var cy := 238.0 + float(idx) * 52.0
		draw_rect(Rect2(20, cy, 314, 44), cards[idx][3])
		draw_rect(Rect2(20, cy, 314, 44), cards[idx][2], false, 1.6)
		_txt(Vector2(32, cy + 14), cards[idx][0], 11, cards[idx][2], true, false)
		_txt(Vector2(32, cy + 31), cards[idx][1], 10, Color("334155"), false, false)

	# Right: Interactive Playable Door Arena!
	draw_rect(Rect2(354, 10, 494, 340), Color.WHITE)
	draw_rect(Rect2(354, 10, 494, 340), Color("8cbfe3"), false, 2.0)
	_txt(Vector2(601, 28), "TEST KITCHEN & DOOR CLEARANCE (Click to Try!)", 12, Color("0f5fa3"), true)

	var d_names := ["WD Swing (90°)", "Sliding 片引き戸", "Folding 折れ戸"]
	for i: int in range(3):
		var br := Rect2(372 + float(i) * 156.0, 42, 148, 30)
		var sel := demo_door_type == i
		var hid := "demo_door_%d" % i
		var hov := _hovered_id == hid
		draw_rect(br, Color("0284c7") if sel else (Color("eaf5ff") if hov else Color("f8fcff")))
		draw_rect(br, Color("0284c7") if (sel or hov) else Color("b9d7ec"), false, 2.0)
		_txt(br.get_center(), d_names[i], 11, Color.WHITE if sel else Color("0f5fa3"), true)
		_hitboxes.append({"id": hid, "rect": br, "kind": "learn", "action": "door_type", "val": i})

	var room := Rect2(392, 86, 418, 208)
	draw_rect(room, Color("fafcfe"))
	draw_rect(room, Color("334155"), false, 4.0)
	_draw_kitchen_unit(Rect2(414, 114, 72, 150), "Kitchen")

	var collision := (demo_door_type == 0 and demo_inside_zone) or (demo_door_type == 2 and demo_inside_zone)
	var d_col := Color("dc2626") if collision else Color("16a34a")
	var d_fill := Color(0.86, 0.15, 0.15, 0.16) if collision else Color(0.09, 0.64, 0.29, 0.14)

	if demo_door_type == 0:
		draw_line(Vector2(810, 102), Vector2(810, 212), Color("fafcfe"), 8.0)
		var open_cap := 0.52 if demo_inside_zone else 1.0
		_draw_door_swing(Vector2(810, 102), 112.0, PI * 0.5, PI, swing * open_cap, d_col, d_fill)
		draw_circle(Vector2(740, 142), 15.0, Color.WHITE)
		draw_arc(Vector2(740, 142), 15.0, 0, TAU, 24, Color("1e293b"), 1.5)
		_txt(Vector2(740, 142), "WD", 10, Color("1e293b"), true)
	elif demo_door_type == 1:
		draw_line(Vector2(686, 86), Vector2(786, 86), Color("fafcfe"), 8.0)
		draw_rect(Rect2(598, 74, 188, 24), d_fill)
		draw_rect(Rect2(598, 74, 188, 24), d_col, false, 1.8)
		var sx := 688.0 - swing * 74.0
		draw_line(Vector2(sx, 86), Vector2(sx + 96, 86), d_col, 5.5)
		_txt(Vector2(694, 112), "← Zero Front Swing Zone ✓", 11, Color("0f766e"), true)
	else:
		draw_line(Vector2(670, 86), Vector2(786, 86), Color("fafcfe"), 8.0)
		draw_rect(Rect2(670, 86, 116, 46), d_fill)
		var fh := 12.0 + swing * (22.0 if demo_inside_zone else 30.0)
		draw_polyline(PackedVector2Array([Vector2(670, 86), Vector2(699, 86 + fh), Vector2(728, 86), Vector2(757, 86 + fh), Vector2(786, 86)]), d_col, 4.0)

	var spot_in := Rect2(700, 134, 68, 76)
	var spot_out := Rect2(700, 222, 68, 56)
	for pair in [[true, spot_in], [false, spot_out]]:
		var is_in: bool = pair[0]
		var sr: Rect2 = pair[1]
		var active: bool = demo_inside_zone == is_in
		var hid := "spot_in" if is_in else "spot_out"
		var hov := _hovered_id == hid
		if active:
			draw_rect(sr, Color("fee2e2") if collision else Color("dcfce7"))
			draw_rect(sr, Color("dc2626") if collision else Color("16a34a"), false, 2.5)
			_txt(sr.get_center() + Vector2(0, -8), "Cupboard", 10, Color("991b1b") if collision else Color("14532d"), true)
			_txt(sr.get_center() + Vector2(0, 8), "BLOCKED" if collision else "SAFE ✓", 10, Color("dc2626") if collision else Color("16a34a"), true)
		else:
			_draw_dashed_rect(sr, Color("0284c7") if hov else Color("94a3b8"), 2.0 if hov else 1.5)
			_txt(sr.get_center(), "Click to\nMove Here", 9, Color("0284c7") if hov else Color("64748b"), true)
		_hitboxes.append({"id": hid, "rect": sr, "kind": "learn", "action": "cupboard_pos", "val": 1 if is_in else 0})

	var status_r := Rect2(392, 304, 418, 34)
	draw_rect(status_r, Color("fef2f2") if collision else Color("f0fdf4"))
	draw_rect(status_r, Color("fca5a5") if collision else Color("86efac"), false, 1.8)
	var status_msg := "! COLLISION: Move Cupboard OR switch door to Sliding!" if collision else "✓ PASS: Door opens freely without hitting Kitchen/Cupboard!"
	_txt(status_r.get_center(), status_msg, 11, Color("b91c1c") if collision else Color("15803d"), true)

func _draw_beat_unit_bridge() -> void:
	var foot:bool=unit_seconds>=6.0
	var ink:=Color("243b50");var blue:=Color("076ec3");var teal:=Color("187f70")
	draw_style_box(UI.box(Color("f8fbff"),Color("b1cee3"),14,0),Rect2(24,8,812,344))
	_txt(Vector2(430,39),_unit_text("1 INCH", "၁ လက်မ · 1 inch", "1インチ") if not foot else _unit_text("1 FOOT = 12 INCHES", "၁ ပေ = ၁၂ လက်မ", "1フィート = 12インチ"),30,blue,true)
	# Both sets of ticks share one ruler and one physical scale.
	var left:float=100;var width:float=660;var top:float=112;var bottom:float=250
	var max_mm:float=30.0 if not foot else 330.0
	var factor:float=width/max_mm
	var target:float=25.4 if not foot else 304.8
	var end_x:float=left+target*factor
	draw_style_box(UI.box(Color("f0dfb3"),Color("9a8d6f"),6,0),Rect2(left-8,top,width+16,bottom-top))
	draw_rect(Rect2(left,top+1,target*factor,bottom-top-2),Color(.10,.55,.88,.12))
	# Upper edge: real fractional inch ticks, with the inch numerals dominant.
	var subdivisions:int=16 if not foot else 4
	var total_ticks:int=floori(max_mm/25.4*subdivisions)
	for tick in range(total_ticks+1):
		var x:float=left+float(tick)/subdivisions*25.4*factor
		var whole:bool=tick%subdivisions==0
		var height:float=32 if whole else (23 if tick%(subdivisions/2)==0 else 13)
		draw_line(Vector2(x,top),Vector2(x,top+height),blue if whole else ink,3 if whole else 1.2,true)
		if whole:_txt(Vector2(x,top+51),str(tick / subdivisions),25,blue,true)
	# Lower edge: millimeter ticks. Skip dense numerals near the exact endpoint.
	var stride:int=1 if not foot else 5
	for millimeter in range(0,int(max_mm)+1,stride):
		var x:float=left+millimeter*factor
		var major:bool=millimeter%(5 if not foot else 50)==0
		draw_line(Vector2(x,bottom),Vector2(x,bottom-(24 if major else 12)),ink,1.5 if major else 1,true)
		if major and absf(float(millimeter)-target)>(1.8 if not foot else 18):
			_txt(Vector2(x,bottom-37),str(millimeter),13,ink,true)
	# Bracket above the ruler makes 0-to-1 inch unmistakable.
	draw_line(Vector2(left,87),Vector2(end_x,87),blue,2,true)
	for x in [left,end_x]:draw_line(Vector2(x,80),Vector2(x,105),blue,2,true)
	_txt(Vector2((left+end_x)*.5,71),_unit_text("0 → 1 inch", "0 မှ 1 inch အထိ", "0 → 1インチ") if not foot else "0 → 12 inches",17,blue,true)
	# A single guide connects the same endpoint in both units.
	draw_line(Vector2(end_x,105),Vector2(end_x,bottom+13),teal,2,true)
	draw_circle(Vector2(end_x,top),4,teal);draw_circle(Vector2(end_x,bottom),4,teal)
	_txt(Vector2(end_x,bottom+30),"25.4 mm" if not foot else "304.8 mm",20,teal,true)
	_txt(Vector2(57,top+57),"in",15,blue,true)
	_txt(Vector2(57,bottom-36),"mm",14,ink,true)
	_txt(Vector2(430,315),"1 inch = 25.4 mm" if not foot else "1 foot = 12 inches = 304.8 mm",24,ink,true)
	_txt(Vector2(430,339),_unit_text("Enlarged ruler · not actual screen size", "မြင်သာအောင် ချဲ့ပြထားသော ပေတံ", "見やすく拡大した定規"),11,Color("58738a"),true)

func _draw_interactive_tape_lab() -> void:
	draw_style_box(UI.box(Color.WHITE,Color("91bfdc"),12,0),Rect2(12,10,836,340))
	_txt(Vector2(430,38),_unit_text("Picture this length", "ဒီအရှည်ကို မြင်ယောင်ကြည့်ပါ", "この長さをイメージする"),21,Color("0f5fa3"),true)
	var length:float=float(selected_mm)/2550.0*650.0
	var x0:float=(860.0-length)*.5
	var front:=Rect2(x0,114,length,78)
	draw_rect(front,Color("dce8e9"));draw_rect(front,Color("63818e"),false,2)
	draw_rect(Rect2(x0-3,106,length+6,10),Color("aac7d7"))
	draw_line(Vector2(x0,218),Vector2(x0+length,218),Color("0f5fa3"),2,true)
	for x in [x0,x0+length]:draw_line(Vector2(x,197),Vector2(x,228),Color("0f5fa3"),1.5,true)
	_txt(Vector2(430,82),str(selected_mm)+" mm",27,Color("0f5fa3"),true)
	var total_inches:float=float(selected_mm)/25.4
	var feet:int=floori(total_inches/12.0)
	var inches:float=total_inches-feet*12.0
	_txt(Vector2(430,250),"%d mm ≈ %d′ %.2f″"%[selected_mm,feet,inches],24,Color("16795d"),true)
	_txt(Vector2(430,287),"1″ = 25.4 mm   |   1′ = 304.8 mm",18,Color("31596a"),true)
	_txt(Vector2(430,324),_unit_text("Picture the size → check the door path → place the kitchen.","အရွယ်အစားကို မြင်ယောင်ပါ → တံခါးလမ်းကြောင်းကို စစ်ပါ → နေရာချပါ။","大きさを想像 → 開閉範囲を確認 → キッチンを配置"),14,Color("31596a"),true)

func _draw_unit_conventions()->void:
	for i in range(2):
		var x:float=20+i*425
		var color:=Color("0f5fa3") if i==0 else Color("a16207")
		draw_style_box(UI.box(Color.WHITE,color,12,0),Rect2(x,28,395,300))
		_txt(Vector2(x+197,62),_unit_text("MYANMAR DRAWINGS","မြန်မာ အိမ်ပုံစံ","ミャンマーの図面") if i==0 else _unit_text("JAPANESE DRAWINGS","ဂျပန် အိမ်ပုံစံ","日本の図面"),20,color,true)
		draw_rect(Rect2(x+96,137,203,112),Color("f1f7fc"));draw_rect(Rect2(x+96,137,203,112),color,false,2)
		draw_polyline(PackedVector2Array([Vector2(x+81,137),Vector2(x+197,89),Vector2(x+314,137)]),color,3,true)
		draw_rect(Rect2(x+181,188,32,61),Color("c1dce8"))
		_txt(Vector2(x+197,283),_unit_text("Feet / Inches (ft / in)","ပေ / လက်မ (ft / in)","フィート / インチ") if i==0 else _unit_text("Millimeters (mm)","မီလီမီတာ (mm)","ミリメートル（mm）"),22,color,true)
