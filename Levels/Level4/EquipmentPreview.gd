extends TextureRect
const Catalog = preload("res://Levels/Level4/EquipmentCatalog.gd")
const SelectionArt = preload("res://Levels/Level4/EquipmentSelectionArt.gd")
const STOVES_EIGHT_PATH := "res://Levels/Level4/Assets/Approved/StovesEight.png"
const STOVE_REGIONS := [Rect2(20,52,248,179),Rect2(298,52,248,179),Rect2(576,52,248,179),Rect2(854,52,248,179),Rect2(20,400,248,164),Rect2(298,400,248,164),Rect2(576,400,248,164),Rect2(854,400,248,164)]
static var _stoves_eight: Texture2D
var category: int = 0
var variant: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if category >= 0 and category < Catalog.COUNT and variant >= 0 and variant < Catalog.CATEGORIES[category].options.size():
		texture = product_texture(category,variant)

static func product_texture(group: int, index: int) -> Texture2D:
	if group == 3:
		if _stoves_eight == null:
			_stoves_eight = load(STOVES_EIGHT_PATH)
		var stove := AtlasTexture.new()
		stove.atlas = _stoves_eight
		stove.region = STOVE_REGIONS[index]
		stove.filter_clip = true
		return stove
	return SelectionArt.preview(group,index)
