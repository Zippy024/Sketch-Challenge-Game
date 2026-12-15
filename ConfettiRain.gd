extends Control
# One short celebration; no textures, input interception or endless loop.
var reduced_motion: bool = false
var elapsed: float = 0.0
var duration: float = 4.5
var particles: Array[Dictionary] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	reduced_motion=OS.has_feature("web") and bool(JavaScriptBridge.eval("window.matchMedia('(prefers-reduced-motion: reduce)').matches",true))
	if reduced_motion:
		set_process(false)
		return
	var random := RandomNumberGenerator.new()
	random.randomize()
	var colors := [Color("31dcff"),Color("ffe071"),Color("ff8993"),Color("94ffe2"),Color("ffffff"),Color("ba9cff")]
	for i in range(144):
		# Two side showers start with the stars. A lighter layer falls across the top.
		var x:=random.randf()
		if i%3!=0:
			x=random.randf_range(.01,.21)
			if i%2==0:x=1.0-x
		particles.append({
			"x":x, "delay":random.randf_range(.04,1.22),
			"speed":random.randf_range(.24,.42), "phase":random.randf_range(0,TAU),
			"drift":random.randf_range(-22,22), "spin":random.randf_range(-5,5),
			"width":random.randf_range(4.0,8.0), "color":colors[i%colors.size()],
			"kind":i%7
		})

func _process(delta: float) -> void:
	elapsed+=delta
	if elapsed>=duration:
		particles.clear()
		set_process(false)
	queue_redraw()

func _draw() -> void:
	for piece in particles:
		var age: float=elapsed-float(piece.delay)
		if age<0: continue
		var phase:float=piece.phase
		var x:float=piece.x*size.x+piece.drift*age+sin(age*3.4+phase)*23
		var y:float=-14+size.y*(piece.speed*age+.022*age*age)
		if y>size.y+22:continue
		var ink:Color=piece.color
		ink.a=clampf((duration-elapsed)/.8,0,1)
		var r:float=piece.width
		var angle:float=phase+age*piece.spin
		if piece.kind==0:
			var glow:=.62+.38*sin(age*7+phase)
			draw_set_transform(Vector2(x,y),angle*.3,Vector2.ONE*glow)
			draw_line(Vector2(-r,0),Vector2(r,0),ink,1.7,true)
			draw_line(Vector2(0,-r),Vector2(0,r),ink,1.7,true)
			draw_circle(Vector2.ZERO,2.2,Color(1,1,1,ink.a),true,-1,true)
		else:
			var flip:=maxf(.14,absf(cos(age*5+phase)))
			draw_set_transform(Vector2(x,y),angle,Vector2(flip,1))
			if piece.kind==1:
				draw_circle(Vector2.ZERO,r*.55,ink,true,-1,true)
			else:
				draw_line(Vector2(0,-r),Vector2(0,r),ink,r*.83,true)
	draw_set_transform(Vector2.ZERO)
