extends TextureRect
const Catalog = preload("res://Levels/Level4/EquipmentCatalog.gd")
# Hood cards use source photographs from the supplied selection screenshot
# and the existing Panasonic side-hood photograph; other boards remain reconstructed art.
const HANDLE_REFERENCE = preload("res://Levels/Level4/Assets/Handles/handle-types-reference.png")
const HANDLE_REGIONS := [Rect2(52,21,240,155),Rect2(315,21,240,155),Rect2(577,21,240,155),Rect2(840,21,240,155),Rect2(1102,21,240,155),Rect2(52,256,240,155),Rect2(315,256,240,155),Rect2(577,256,240,155),Rect2(840,256,240,155),Rect2(1102,256,240,155),Rect2(52,492,240,155)]
const EQUIPMENT_BOARD = preload("res://Levels/Level4/Assets/Approved/EquipmentBoard.png")
const HOOD_REFERENCE = preload("res://Levels/Level4/Assets/Panasonic/hood-types-reference.png")
const SIDE_HOOD_PHOTO = preload("res://Levels/Level4/Assets/Panasonic/hood_side.jpg")
const STOVES_EIGHT = preload("res://Levels/Level4/Assets/Approved/StovesEight.png")
const STOVE_REGIONS := [Rect2(20,52,248,179),Rect2(298,52,248,179),Rect2(576,52,248,179),Rect2(854,52,248,179),Rect2(20,400,248,164),Rect2(298,400,248,164),Rect2(576,400,248,164),Rect2(854,400,248,164)]
const COOKTOP_BOARD = preload("res://Levels/Level4/Assets/Approved/CooktopsOffBoard.png")
const TEXTURES := [
	[EQUIPMENT_BOARD,EQUIPMENT_BOARD,EQUIPMENT_BOARD,EQUIPMENT_BOARD,EQUIPMENT_BOARD,EQUIPMENT_BOARD],
	[EQUIPMENT_BOARD,EQUIPMENT_BOARD,EQUIPMENT_BOARD,EQUIPMENT_BOARD,EQUIPMENT_BOARD,EQUIPMENT_BOARD],
	[HOOD_REFERENCE,HOOD_REFERENCE,HOOD_REFERENCE,HOOD_REFERENCE,HOOD_REFERENCE,SIDE_HOOD_PHOTO],
	[COOKTOP_BOARD,COOKTOP_BOARD,COOKTOP_BOARD,COOKTOP_BOARD,COOKTOP_BOARD,COOKTOP_BOARD],
]
const REGIONS := [
	[Rect2(39,120,221,113), Rect2(286,120,221,113), Rect2(535,120,221,113), Rect2(784,120,221,113), Rect2(1033,120,221,113), Rect2(1281,120,221,113)],
	[Rect2(39,326,221,116), Rect2(286,326,221,116), Rect2(535,326,221,116), Rect2(784,326,221,106), Rect2(1033,326,221,116), Rect2(1281,326,221,116)],
	[Rect2(61,8,160,160), Rect2(586,8,160,160), Rect2(323,243,172,162), Rect2(586,243,160,160), Rect2(840,243,177,162), Rect2(0,0,239,192)],
	[Rect2(26,126,527,288), Rect2(596,126,527,288), Rect2(1166,126,527,288), Rect2(24,570,531,189), Rect2(594,570,531,189), Rect2(1164,570,531,189)],
]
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
	if group in [0,1,2,4,5,6,7]: return preload("res://Levels/Level4/EquipmentSelectionArt.gd").preview(group,index)
	if group == 3:
		var stove := AtlasTexture.new()
		stove.atlas = STOVES_EIGHT
		stove.region = STOVE_REGIONS[index]
		stove.filter_clip = true
		return stove
	if group == 5:
		var handle := AtlasTexture.new()
		handle.atlas = HANDLE_REFERENCE
		handle.region = HANDLE_REGIONS[index]
		handle.filter_clip = true
		return handle
	if group >= 4:
		# Material samples are UI swatches, not claimed manufacturer photos.
		var sample := GradientTexture2D.new()
		var gradient := Gradient.new()
		var color: Color = Catalog.FLOOR_COLORS[index] if group == 6 else Catalog.FINISH_COLORS[index]
		gradient.colors = PackedColorArray([color.lightened(0.12),color.darkened(0.08)])
		sample.gradient = gradient
		sample.width = 160
		sample.height = 90
		return sample
	var atlas := AtlasTexture.new()
	atlas.atlas = TEXTURES[group][index]
	atlas.region = REGIONS[group][index]
	atlas.filter_clip = true
	return atlas
