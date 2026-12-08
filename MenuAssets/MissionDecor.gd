extends Control
# Resolution-independent accents; all decoration lets clicks reach the card.
enum Kind { NUMBER, STARS, JOURNEY, SPARKLES, LINK, TOTAL_STAR }
var kind: Kind=Kind.STARS
var earned: int=0
var jewel_stars: bool=false
var available: bool=true
var completed: Array[bool]=[]
var current_stage: int=0

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _star(center: Vector2, radius: float, filled: bool) -> void:
	var points:=PackedVector2Array()
	for i in range(10):
		var angle: float=-PI/2+float(i)*PI/5
		points.append(center+Vector2(cos(angle),sin(angle))*(radius if i%2==0 else radius*0.45))
	draw_colored_polygon(points,(Color("ffd34c") if jewel_stars else Color("f2c55e")) if filled else Color("fffdf0"))
	points.append(points[0])
	draw_polyline(points,(Color("e79518") if jewel_stars else Color("bd9040")) if filled else Color("9d9b7c"),1.2,true)

func _draw() -> void:
	match kind:
		Kind.NUMBER:
			var points:=PackedVector2Array([Vector2(16,0),Vector2(57,0),Vector2(45,38),Vector2(0,42),Vector2(0,16)])
			for i in range(1,8):
				var angle: float=PI+float(i)*PI/16
				points.append(Vector2(16,16)+Vector2(cos(angle),sin(angle))*16)
			var light:=Color("00bfff") if available else Color("aacbdd")
			var dark:=Color("0079ac") if available else Color("6d8da5")
			var colors:=PackedColorArray()
			for point in points:colors.append(light.lerp(dark,point.y/42.0))
			draw_polygon(points,colors)
			draw_polyline(PackedVector2Array([Vector2(2,36),Vector2(2,2),Vector2(51,2)]),Color(1,1,0.91,0.8),1.5,true)
		Kind.STARS:
			for i in range(3):_star(Vector2(size.x*0.5+(i-1)*26,size.y*0.5),10.0 if jewel_stars else 8.5,i<earned)
		Kind.TOTAL_STAR:
			_star(size*0.5,10,true)
		Kind.JOURNEY:
			var points: Array[Vector2]=[]
			var count: int=maxi(1,completed.size())
			for i in range(count):points.append(Vector2(size.x*(0.08+float(i)*0.84/maxi(1,count-1)),size.y*0.5))
			draw_line(Vector2(0,size.y*0.5),Vector2(size.x,size.y*0.5),Color("a4d8ed"),6,true)
			for i in range(count-1):
				if completed[i]:draw_line(points[i],points[i+1],Color("00bfff"),6,true)
			for i in range(count):
				var point: Vector2=points[i]
				draw_circle(point+Vector2(0,2),15,Color(0.19,0.32,0.26,0.12),true,-1.0,true)
				draw_circle(point,14,Color("fffdf0"),true,-1.0,true)
				draw_arc(point,14,0,TAU,48,Color("67c8ec") if i+1==current_stage else Color("b3d9e9"),1.2,true)
				_star(point,8.5,completed[i])
		Kind.SPARKLES:
			for point in [Vector2(3,4),Vector2(size.x-3,7),Vector2(3,size.y-4),Vector2(size.x-3,size.y-5)]:
				var sparkle:=PackedVector2Array()
				for i in range(8):
					var angle: float=float(i)*PI/4
					sparkle.append(point+Vector2(cos(angle),sin(angle))*(8 if i%2==0 else 2))
				draw_colored_polygon(sparkle,Color("fff7cd"))
				draw_circle(point,1.8,Color("fffefa"),true,-1.0,true)
		Kind.LINK:
			for i in range(3):draw_circle(Vector2(2+i*5,size.y*0.5),1.5,Color(1,1,0.96,0.75),true,-1.0,true)
