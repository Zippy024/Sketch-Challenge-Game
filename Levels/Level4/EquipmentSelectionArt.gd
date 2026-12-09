extends RefCounted
const BOARD_PATHS = {4:"res://Levels/Level4/Assets/SelectionBoards/CountersLatest.png",6:"res://Levels/Level4/Assets/SelectionBoards/FloorsLatest.png",0:"res://Levels/Level4/Assets/SelectionBoards/Sinks.png",1:"res://Levels/Level4/Assets/SelectionBoards/Faucets.png",2:"res://Levels/Level4/Assets/SelectionBoards/Hoods.png",5:"res://Levels/Level4/Assets/SelectionBoards/HandlesLatest.png",7:"res://Levels/Level4/Assets/SelectionBoards/DoorColors.png"}
const REGIONS = {
4:[Rect2(60,160,300,180),Rect2(402,160,300,180),Rect2(744,160,300,180),Rect2(1083,160,300,180),Rect2(1424,160,300,180),Rect2(60,520,300,190),Rect2(402,520,300,190)],
6:[Rect2(68,194,365,265),Rect2(487,194,365,265),Rect2(907,194,365,265),Rect2(1327,194,365,265),Rect2(1745,194,365,265)],
0:[Rect2(20,32,328,190),Rect2(385,32,328,190),Rect2(750,32,328,190),Rect2(20,380,328,183),Rect2(385,380,328,183),Rect2(750,380,328,183)],
1:[Rect2(17,45,244,184),Rect2(294,45,244,184),Rect2(573,45,244,184),Rect2(850,45,244,184),Rect2(17,383,244,180),Rect2(294,383,244,180),Rect2(573,383,244,180),Rect2(850,383,244,180)],
2:[Rect2(60,35,495,260),Rect2(645,35,495,260),Rect2(60,475,495,245),Rect2(645,475,495,245),Rect2(60,900,495,235),Rect2(645,900,495,235)],
5:[Rect2(18,42,241,179),Rect2(294,42,241,179),Rect2(570,42,241,179),Rect2(846,42,241,179),Rect2(18,354,241,183),Rect2(294,354,241,183),Rect2(570,354,241,183),Rect2(846,354,241,183)],
7:[Rect2(36,98,202,131),Rect2(258,98,200,131),Rect2(478,98,200,131),Rect2(740,98,170,131),Rect2(933,98,171,131),Rect2(1127,98,177,131),Rect2(1328,98,177,131),Rect2(38,440,231,126),Rect2(292,440,222,126),Rect2(539,440,222,126),Rect2(783,440,220,126),Rect2(1027,440,220,126),Rect2(1272,440,222,126),Rect2(77,777,303,107),Rect2(406,777,302,107),Rect2(928,777,453,107)],
}
const HIGH_QUALITY_SINK_PATH = "res://Levels/Level4/Assets/SelectionBoards/SinkHighQualityWithFaucet.png"
static var _boards: Dictionary = {}
static var _high_quality_sink: Texture2D
static var _textures: Dictionary = {}

static func _board(category: int) -> Texture2D:
 if not _boards.has(category):
  _boards[category] = load(BOARD_PATHS[category])
 return _boards[category]

static func _hq_sink() -> Texture2D:
 if _high_quality_sink == null:
  _high_quality_sink = load(HIGH_QUALITY_SINK_PATH)
 return _high_quality_sink

static func preview(category: int, index: int) -> AtlasTexture:
 var atlas := AtlasTexture.new()
 if category == 0 and index == 1:
  var hq := _hq_sink()
  atlas.atlas = hq
  atlas.region = Rect2(Vector2.ZERO,hq.get_size())
 else:
  atlas.atlas = _board(category)
  atlas.region = REGIONS[category][index]
 atlas.filter_clip = true
 return atlas

static func material_texture(category: int, index: int) -> ImageTexture:
 var key: String = "%d:%d"%[category,index]
 if not _textures.has(key):
  var image: Image = _board(category).get_image().get_region(Rect2i(REGIONS[category][index]))
  _textures[key] = ImageTexture.create_from_image(image)
 return _textures[key]

static func door_texture(index: int) -> ImageTexture:
 return material_texture(7,index)
