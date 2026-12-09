extends SceneTree
const Catalog = preload("res://Levels/Level4/EquipmentCatalog.gd")
const Request = preload("res://Levels/Level4/EquipmentRequest.gd")
const APPROVED_NAMES = {"sink": {"sk001": "Stainless steel-Standard", "sk002": "Stainless steel-High Quality", "sk003": "Artificial Marble", "sk004": "Ceramic light", "sk005": "Ceramic White", "sk006": "Composite Material"}, "faucet": {"mf001": "AUJ06BENSPF", "mf002": "AUJKM6061P5E", "mf003": "AUJ02ANBFP", "mf004": "AUJ03ENSQF", "sf001": "AUJ08ZADWSPF", "sf002": "AUJKM6051PZ5E", "wp001": "AUJ03ZENSQF", "wp002": "AUJK2600CPZ"}, "cooktop": {"es0001": "AUJAE1M7KE METAL 3 BANNER IH", "es0002": "AUJAS1V7KS METAL 3 BANNER IT", "es0003": "AUJNE1H6EA IRON STAINLESS STEEL 2 BURNER IH", "es0004": "AUJBS3202E IRON STAINLESS STEEL 2 PORT IH", "gs0001": "AUJSDE12WB", "gs0002": "AUJGS32V3V", "gs0003": "AUJS2G(R/L) 3H3 TRIPLE WIDE GAS", "gs0004": "AUJE2G(R/L) 3S3 TRIPLE WIDE GAS"}, "hood": {"rh001": "AUJSK1WHBZ2/3ML PATTERN L STYLE", "rh002": "AUJE43ZHC1/2/3ML SMART HOOD BLACK", "rh003": "AUJS46BFZWH HOOD SILVER", "rh004": "AUJS34ZHC1/2/3ML SMART HOOD SILVER", "rh005": "AUJE73HA1/2/3F2 BOOT TYPE BLACK", "rh006": "AUJS02ZHA1/2/3 SLIM HOOD"}, "doors": {"dg0001": "BA SERIES (Z)", "wh0001": "BB SERIES (Y)", "pg0001": "BC SERIES (X)", "no0001": "BD SERIES (W)", "ga0001": "BE SERIES (V)", "cr0001": "BF SERIES (U)", "go0001": "BG SERIES (T)", "fg0001": "BH SERIES (S)", "mg0001": "BI SERIES (Q)", "sb0001": "BJ SERIES (P)", "bo0001": "BK SERIES (O)", "bg0001": "BL SERIES (N)", "wn0001": "BM SERIES (M)", "io0001": "BN SERIES (L)", "mw0001": "BO SERIES (K)", "gw0001": "BP SERIES (J)"}, "handles": {"round0001": "ECH", "lh0001": "ADH", "lh0002": "KCL", "bh0001": "EAH", "fh0001": "EDH", "th0001": "DJM", "th0002": "EJM", "th0003": "GJM"}, "counter": {"dg0001": "OB", "wh0001": "OE", "mb0001": "OH", "ss0001": "OL", "mg0001": "OY", "my0001": "OG", "gw0001": "ON"}, "floor": {"dw0001": "Dark Wood", "lw0001": "Medium Wood", "gs0001": "Light Wood", "mw0001": "White Wood", "ww0001": "Gray Stone Wood"}}
func _initialize() -> void:
 call_deferred("run")
func run() -> void:
 var sheet := preload("res://Levels/Level4/EquipmentRequestSheet.gd").new()
 root.add_child(sheet)
 await process_frame
 var checked:=0
 for entry in Catalog.CATEGORIES:
  for option in entry.options:
   var approved: String=APPROVED_NAMES[entry.id][option[0]]
   for language in range(1,4):
    assert(option[language]==approved)
   checked+=1
 assert(checked==64)
 for category in range(Catalog.COUNT):
  assert(Catalog.valid_selection(category,Request.CHOICES[category]))
  var words := str(Catalog.CATEGORIES[category].options[Request.variant(category)][3]).split("\n")
  assert(sheet.get_node("RequestJapanese_%d"%category).text == sheet.JP[category]%words[0])
  assert(sheet.get_node("RequestEnglish_%d"%category).text == sheet.EN[category]%words[0])
  assert(sheet.get_node("RequestProduct_%d"%category).texture!=null)
  var jp: Label=sheet.get_node("RequestJapanese_%d"%category)
  var mm: Label=sheet.get_node("RequestEnglish_%d"%category)
  var art: TextureRect=sheet.get_node("RequestProduct_%d"%category)
  assert(not jp.get_rect().intersects(mm.get_rect()))
  assert(not art.get_rect().intersects(jp.get_rect()))
  assert(not art.get_rect().intersects(mm.get_rect()))
  assert(sheet.get_node_or_null("RequestCode_%d"%category)==null)
 var myanmar:=RegEx.new();myanmar.compile("[\u1000-\u109f\uaa60-\uaa7f]")
 for label in sheet.find_children("*","Label",true,false):assert(myanmar.search(label.text)==null)
 assert(Request.evaluate(Request.CHOICES).correct)
 print("EQUIPMENT_REQUEST_SHEET_OK: 64 approved English names without display codes; eight request names match the grading target")
 quit()
