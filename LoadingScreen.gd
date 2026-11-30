extends Control
signal finished
const UI = preload("res://KitchenUI.gd")
const Look=preload("res://StagePickerStyle.gd")
const Aqua = preload("res://AquaStyle.gd")
var _caption: Label
var _logo: TextureRect
var _footer: Panel
var _progress: ProgressBar
var _elapsed: float = 0.0
func _ready() -> void:
	name = "KitchenLoadingScreen"
	set_meta("locale_ignore",true)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UI.make_theme()
	var photo := TextureRect.new()
	photo.name = "OriginalLoadingKitchen"
	photo.texture = Aqua.artwork("res://LoadingAssets/AquaBuilder.png",preload("res://LoadingAssets/TealKitchen.webp"))
	var blue_grade:=ShaderMaterial.new()
	blue_grade.shader=preload("res://UIAssets/loading-blue.gdshader")
	photo.material=blue_grade
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(photo)
	photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var glaze:=ColorRect.new()
	glaze.name="DeepSkyArtworkWash"
	glaze.color=Color(0,0.749,1,.16)
	glaze.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(glaze)
	glaze.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_logo = UI.logo(0,0)
	add_child(_logo)
	_footer=Panel.new()
	add_child(_footer)
	_caption = UI.label("",20,true,UI.INK)
	_caption.name = "LoadingCaption"
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	_footer.add_child(_caption)
	_caption.text="Loading... 0%"
	_progress=ProgressBar.new();_progress.name="LoadingProgressBar";_progress.show_percentage=false;_progress.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var track=UI.box(Color("62bde6"),Color.TRANSPARENT,4,0);track.shadow_size=0;_progress.add_theme_stylebox_override("background",track)
	var fill=UI.box(Color("007fed"),Color.TRANSPARENT,4,0);fill.shadow_size=0;_progress.add_theme_stylebox_override("fill",fill)
	_footer.add_child(_progress)
	resized.connect(_fit)
	_fit()
func _fit() -> void:
	_logo.size = Vector2(minf(size.x*0.39,480),size.y*0.28)
	_logo.position = Vector2((size.x-_logo.size.x)/2,size.y*0.018)
	_footer.size=Vector2(minf(size.x*.7,450),86)
	_footer.position=Vector2((size.x-_footer.size.x)/2,size.y-maxf(12,size.y*.035)-_footer.size.y)

	_footer.add_theme_stylebox_override("panel",Look.skin("loading",roundi(_footer.size.x),86))
	_caption.size=Vector2(_footer.size.x-36,40);_caption.position=Vector2(18,roundf(27-_caption.size.y*.5))
	_progress.position=Vector2(28,56);_progress.size=Vector2(_footer.size.x-56,8)

func _process(delta: float) -> void:
	_elapsed += delta
	_logo.position.y=size.y*0.018+sin(_elapsed*1.3)*3.0
	var fraction := minf(_elapsed/2.1,1.0)
	_caption.text="Loading... %d%%"%roundi(fraction*100)
	_progress.value=fraction*100
	if fraction>=1:
		set_process(false)
		finished.emit()
		queue_free()

