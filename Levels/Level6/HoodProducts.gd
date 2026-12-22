extends RefCounted
# Stage 10 only. The first six IDs and their captions belong to the shared catalog.
const Base = preload("res://Levels/Level4/EquipmentCatalog.gd")
const WALL = ["rh001","rh007","rh002","rh004","rh008","rh009","rh006","rh010","rh011","rh005"]
const PIER = ["rh001","rh007","rh002","rh004","rh008","rh009","rh012","rh006","rh005"]
const SIDE = ["rh013","rh014","rh015","rh016","rh017"]
const CENTER = ["rh018","rh019","rh003","rh020"]
# Additional in-game codes; dimensions in metres. Code, style, duct width/depth, lip, finish.
const EXTRA = {
 "rh007":["AUJSK2WHBZ2/3ML","ring",.86,.345,.052,"b6c0c5"],
 "rh008":["AUJS35ZHC1/2/3ML","release",.86,.343,.032,"d5d9dc"],
 "rh009":["AUJW35ZHC1/2/3ML","release",.86,.343,.032,"fafbf6"],
 "rh010":["AUJF21ZHA1/2/3","direct",.82,.23,.115,"c1c8cb"],
 "rh011":["AUJF22ZHA1/2/3","upper",.82,.29,.115,"c1c8cb"],
 "rh012":["AUJS46FHZWH","federica",.32,.30,.029,"b6bfc4"],
 "rh013":["AUJSK15SHBZ","ring",.39,.42,.052,"b8bfc4"],
 "rh014":["AUJS41SHZWH","square",.30,.33,.036,"d6dbe0"],
 "rh015":["AUJS42SHZWH","federica",.36,.29,.025,"bbc4c8"],
 "rh016":["AUJS43SHZWH","hvr",.50,.40,.065,"abb7bf"],
 "rh017":["AUJS44SHZWH","thin",.47,.49,.106,"d9dfe3"],
 "rh018":["AUJSK15CHBZ","ring",.38,.38,.052,"b8bfc4"],
 "rh019":["AUJS45CHZWH","square",.28,.30,.034,"edf0f1"],
 "rh020":["AUJS47CHZWH","hvr",.52,.41,.065,"abb7bf"]
}

static func ids(spec:Dictionary) -> Array:
 match spec.hood_mount:
  "side":return SIDE
  "ceiling":return CENTER
  "back":
   if spec.detail_variant==7:return PIER
   if spec.runs[spec.stove.run].back_wall:return WALL
 return []

static func options(spec:Dictionary) -> Array:
 var result:Array=[]
 for id in ids(spec):
  if EXTRA.has(id):
   var code:String=EXTRA[id][0]
   result.append([id,code,code,code])
  else:
   for item in Base.CATEGORIES[2].options:
    if item[0]==id:result.append(item);break
 return result

static func profile(id:String) -> Dictionary:
 var data:Array=EXTRA[id]
 return {"code":data[0],"style":data[1],"cover_width":data[2],"cover_depth":data[3],
  "lip":data[4],"color":Color(data[5]),"depth":.60,"boot":false,"index":0}

# Explicit mapping keeps the product photos independent of layout and card order.
# The catalog uses the same front view for both flat-hood outlet directions.
const PHOTOS = {
 "rh001":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_48.jpeg"),
 "rh002":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_70.jpeg"),
 "rh003":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_64.jpeg"),
 "rh004":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_69.jpeg"),
 "rh005":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_80.jpeg"),
 "rh006":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_40.jpeg"),
 "rh007":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_49.jpeg"),
 "rh008":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_71.jpeg"),
 "rh009":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_72.jpeg"),
 "rh010":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_35.jpeg"),
 "rh011":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_35.jpeg"),
 "rh012":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_16.jpeg"),
 "rh013":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_52.jpeg"),
 "rh014":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_7.jpeg"),
 "rh015":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_63.jpeg"),
 "rh016":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_26.jpeg"),
 "rh017":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_39.jpeg"),
 "rh018":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_51.jpeg"),
 "rh019":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_46.jpeg"),
 "rh020":preload("res://Levels/Level6/Assets/HoodPhotos/HOOD_HD_25.jpeg"),
}
