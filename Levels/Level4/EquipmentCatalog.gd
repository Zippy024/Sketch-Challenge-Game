extends RefCounted
# Stove ES/GS codes and pictures follow the user-supplied eight-choice board.
# Existing option IDs remain accepted to preserve local saves.
const CATEGORIES := [
	{"id":"sink", "title":["Sink", "ဘေစင်", "シンク"], "options":[
		["sk001", "Stainless steel-Standard", "Stainless steel-Standard", "Stainless steel-Standard"],
		["sk002", "Stainless steel-High Quality", "Stainless steel-High Quality", "Stainless steel-High Quality"],
		["sk003", "Artificial Marble", "Artificial Marble", "Artificial Marble"],
		["sk004", "Ceramic light", "Ceramic light", "Ceramic light"],
		["sk005", "Ceramic White", "Ceramic White", "Ceramic White"],
		["sk006", "Composite Material", "Composite Material", "Composite Material"],
	]},
	{"id":"faucet", "title":["Faucet", "ရေပိုက်ခေါင်း", "水栓"], "options":[
		["mf001", "AUJ06BENSPF", "AUJ06BENSPF", "AUJ06BENSPF"],
		["wp001", "AUJ03ZENSQF", "AUJ03ZENSQF", "AUJ03ZENSQF"],
		["sf001", "AUJ08ZADWSPF", "AUJ08ZADWSPF", "AUJ08ZADWSPF"],
		["mf002", "AUJKM6061P5E", "AUJKM6061P5E", "AUJKM6061P5E"],
		["sf002", "AUJKM6051PZ5E", "AUJKM6051PZ5E", "AUJKM6051PZ5E"],
		["mf003", "AUJ02ANBFP", "AUJ02ANBFP", "AUJ02ANBFP"],
		["wp002", "AUJK2600CPZ", "AUJK2600CPZ", "AUJK2600CPZ"],
		["mf004", "AUJ03ENSQF", "AUJ03ENSQF", "AUJ03ENSQF"],
	]},
	{"id":"hood", "title":["Range hood", "Hood", "レンジフード"], "options":[
		["rh001", "AUJSK1WHBZ2/3ML PATTERN L STYLE", "AUJSK1WHBZ2/3ML PATTERN L STYLE", "AUJSK1WHBZ2/3ML PATTERN L STYLE"],
		["rh002", "AUJE43ZHC1/2/3ML SMART HOOD BLACK", "AUJE43ZHC1/2/3ML SMART HOOD BLACK", "AUJE43ZHC1/2/3ML SMART HOOD BLACK"],
		["rh003", "AUJS46BFZWH HOOD SILVER", "AUJS46BFZWH HOOD SILVER", "AUJS46BFZWH HOOD SILVER"],
		["rh004", "AUJS34ZHC1/2/3ML SMART HOOD SILVER", "AUJS34ZHC1/2/3ML SMART HOOD SILVER", "AUJS34ZHC1/2/3ML SMART HOOD SILVER"],
		["rh005", "AUJE73HA1/2/3F2 BOOT TYPE BLACK", "AUJE73HA1/2/3F2 BOOT TYPE BLACK", "AUJE73HA1/2/3F2 BOOT TYPE BLACK"],
		["rh006", "AUJS02ZHA1/2/3 SLIM HOOD", "AUJS02ZHA1/2/3 SLIM HOOD", "AUJS02ZHA1/2/3 SLIM HOOD"],
	]},
	{"id":"cooktop", "title":["Stove", "မီးဖို", "加熱機器"], "options":[
		["es0001", "AUJAE1M7KE METAL 3 BANNER IH", "AUJAE1M7KE METAL 3 BANNER IH", "AUJAE1M7KE METAL 3 BANNER IH"],
		["es0002", "AUJAS1V7KS METAL 3 BANNER IT", "AUJAS1V7KS METAL 3 BANNER IT", "AUJAS1V7KS METAL 3 BANNER IT"],
		["es0003", "AUJNE1H6EA IRON STAINLESS STEEL 2 BURNER IH", "AUJNE1H6EA IRON STAINLESS STEEL 2 BURNER IH", "AUJNE1H6EA IRON STAINLESS STEEL 2 BURNER IH"],
		["es0004", "AUJBS3202E IRON STAINLESS STEEL 2 PORT IH", "AUJBS3202E IRON STAINLESS STEEL 2 PORT IH", "AUJBS3202E IRON STAINLESS STEEL 2 PORT IH"],
		["gs0001", "AUJSDE12WB", "AUJSDE12WB", "AUJSDE12WB"],
		["gs0002", "AUJGS32V3V", "AUJGS32V3V", "AUJGS32V3V"],
		["gs0003", "AUJS2G(R/L) 3H3 TRIPLE WIDE GAS", "AUJS2G(R/L) 3H3 TRIPLE WIDE GAS", "AUJS2G(R/L) 3H3 TRIPLE WIDE GAS"],
		["gs0004", "AUJE2G(R/L) 3S3 TRIPLE WIDE GAS", "AUJE2G(R/L) 3S3 TRIPLE WIDE GAS", "AUJE2G(R/L) 3S3 TRIPLE WIDE GAS"],
	]},
	{"id":"counter", "title":["Counter Color", "ကောင်တာမျက်နှာပြင်အရောင်", "カウンターカラー"], "options":[
		["dg0001", "OB", "OB", "OB"],
		["mg0001", "OY", "OY", "OY"],
		["wh0001", "OE", "OE", "OE"],
		["my0001", "OG", "OG", "OG"],
		["mb0001", "OH", "OH", "OH"],
		["gw0001", "ON", "ON", "ON"],
		["ss0001", "OL", "OL", "OL"],
	]},
	{"id":"handles", "title":["Door Handle", "တံခါးလက်ကိုင်", "取っ手"], "options":[
		["round0001", "ECH", "ECH", "ECH"],
		["lh0001", "ADH", "ADH", "ADH"],
		["lh0002", "KCL", "KCL", "KCL"],
		["bh0001", "EAH", "EAH", "EAH"],
		["th0001", "DJM", "DJM", "DJM"],
		["th0002", "EJM", "EJM", "EJM"],
		["th0003", "GJM", "GJM", "GJM"],
		["fh0001", "EDH", "EDH", "EDH"],
	]},
	{"id":"floor", "title":["Floor Color", "ကြမ်းခင်းအရောင်", "床カラー"], "options":[
		["dw0001", "Dark Wood", "Dark Wood", "Dark Wood"],
		["mw0001", "White Wood", "White Wood", "White Wood"],
		["lw0001", "Medium Wood", "Medium Wood", "Medium Wood"],
		["ww0001", "Gray Stone Wood", "Gray Stone Wood", "Gray Stone Wood"],
		["gs0001", "Light Wood", "Light Wood", "Light Wood"],
	]},
	{"id":"doors", "title":["Door Color", "တံခါးနှင့် ဗီရိုအရောင်", "扉・キャビネットカラー"], "options":[
		["dg0001", "BA SERIES (Z)", "BA SERIES (Z)", "BA SERIES (Z)"],
		["mg0001", "BI SERIES (Q)", "BI SERIES (Q)", "BI SERIES (Q)"],
		["wh0001", "BB SERIES (Y)", "BB SERIES (Y)", "BB SERIES (Y)"],
		["sb0001", "BJ SERIES (P)", "BJ SERIES (P)", "BJ SERIES (P)"],
		["pg0001", "BC SERIES (X)", "BC SERIES (X)", "BC SERIES (X)"],
		["bo0001", "BK SERIES (O)", "BK SERIES (O)", "BK SERIES (O)"],
		["no0001", "BD SERIES (W)", "BD SERIES (W)", "BD SERIES (W)"],
		["bg0001", "BL SERIES (N)", "BL SERIES (N)", "BL SERIES (N)"],
		["ga0001", "BE SERIES (V)", "BE SERIES (V)", "BE SERIES (V)"],
		["wn0001", "BM SERIES (M)", "BM SERIES (M)", "BM SERIES (M)"],
		["cr0001", "BF SERIES (U)", "BF SERIES (U)", "BF SERIES (U)"],
		["io0001", "BN SERIES (L)", "BN SERIES (L)", "BN SERIES (L)"],
		["go0001", "BG SERIES (T)", "BG SERIES (T)", "BG SERIES (T)"],
		["mw0001", "BO SERIES (K)", "BO SERIES (K)", "BO SERIES (K)"],
		["fg0001", "BH SERIES (S)", "BH SERIES (S)", "BH SERIES (S)"],
		["gw0001", "BP SERIES (J)", "BP SERIES (J)", "BP SERIES (J)"],
	]},
]

const COUNT: int = 8
# First four indices remain stable for legacy four-choice saves.
const PART_INDICES := [4,5,2,6,0,1,3,7]
const MENU_ORDER := [0,1,3,2,7,5,4,6]
const ICONS := ["sink","faucet","hood","cooktop","counter","handle","floor","drawers"]
const FLOOR_COLORS := [Color("70432b"),Color("a26948"),Color("dfc5a0"),Color("e5dfcc"),Color("bbb6ae")]
const DOOR_COLORS := [Color("3c4650"),Color("888c94"),Color("f0ede4"),Color("252929"),Color("c5c1bc"),Color("263335"),Color("1f3a57"),Color("99acb8"),Color("c2b49b"),Color("79513b"),Color("b57741"),Color("dfb27b"),Color("cfb58c"),Color("f4f0e5"),Color("cfceca"),Color("f1f2f2")]
const SCHEMA_VERSION := 7
const FINISH_COLORS := [Color("455358"),Color("919491"),Color("efede5"),Color("c4c4bf"),Color("d4c8ba"),Color("e5e4df"),Color("a3a5a2")]
static func empty_choices() -> Array[String]:
	var result: Array[String] = []
	result.resize(COUNT)
	result.fill("")
	return result

static func migrate_choices(saved: Array, version: int) -> Array[String]:
	var result := empty_choices()
	for i in range(mini(saved.size(),COUNT)):
		if version < 2 and i in [5,6]: continue
		var value: String = str(saved[i])
		if version < 3 and i == 5:
			value = {"bar_chrome":"han","bar_black":"hae","bar_brass":"knob_handle_gold","knob":"mjd","cup":"hcd","recessed":"lca"}.get(value,value)
		if version < 4 and i == 3:
			value = {"ih":"es0001","radiant":"es0002","gas":"gs0002","wide_ih":"es0003","gas_two":"es0004","gas_black":"gs0003"}.get(value,value)
		if version < 5:
			if i == 0: value = {"stainless": "sk001", "compact": "sk002", "workstation": "sk003", "drainer": "sk004", "integrated": "sk005", "double": "sk006"}.get(value,value)
			if i == 1: value = {"single": "mf001", "purifier": "wp001", "touchless": "sf001", "black_gooseneck": "mf002", "white_pullout": "mf004", "pullout": "mf004"}.get(value,value)
			if i == 2: value = {"slim": "rh001", "chimney": "rh002", "island": "rh003", "black_slim": "rh004", "angled": "rh005", "under_cabinet": "rh006"}.get(value,value)
			if i == 5: value = {"lca": "h005", "lck": "h006", "han": "h001", "hae": "h002", "hcd": "h003", "hce": "h004", "hda": "h005", "hde": "h006", "mjd": "h007", "mje": "h008", "knob_handle_gold": "h007"}.get(value,value)
			if i == 7: value = {"white": "wh0001", "ivory": "mw0001", "gray": "mg0001", "charcoal": "dg0001", "sage": "ga0001", "oak": "io0001"}.get(value,value)
		if version < 6 and i == 5:
			value = {"h001":"th0001","h002":"bh0001","h003":"round0001","h004":"round0001","h005":"lh0001","h006":"fh0001","h007":"th0001","h008":"th0002"}.get(value,value)
		if version < 7:
			if i == 4: value = {"white":"wh0001","ivory":"mb0001","gray":"my0001","charcoal":"dg0001","sage":"mg0001","oak":"mb0001"}.get(value,value)
			if i == 6: value = {"oak_light":"lw0001","oak":"mw0001","walnut":"dw0001","gray_tile":"gs0001","white_tile":"ww0001","charcoal_tile":"gs0001"}.get(value,value)
		if valid_selection(i,value): result[i] = value
	return result

static func language_index(language: String) -> int:
	return {"en":0, "mm":1, "jp":2}.get(language, 0)

static func valid_selection(category: int, option_id: String) -> bool:
	if category < 0 or category >= CATEGORIES.size(): return false
	for option in CATEGORIES[category].options:
		if option[0] == option_id: return true
	return false

static func display_name(option: Array, language: String) -> String:
	var original:=str(option[1])
	if language!="jp":return original
	var names={"Stainless steel-Standard":"ステンレス（標準）","Stainless steel-High Quality":"ステンレス（高品質）","Artificial Marble":"人工大理石","Ceramic light":"セラミック（ライト）","Ceramic White":"セラミック（ホワイト）","Composite Material":"複合素材","Dark Wood":"ダークウッド","White Wood":"ホワイトウッド","Medium Wood":"ミディアムウッド","Gray Stone Wood":"グレーストーンウッド","Light Wood":"ライトウッド"}
	return names.get(original,original.replace(" SERIES (","シリーズ（").replace(")","）") if " SERIES (" in original else original)

static func request_texture(language: String) -> Texture2D:
	return load("res://Levels/Level4/Assets/Stage4RequestJP.png" if language=="jp" else "res://Levels/Level4/Assets/Stage4Request.png") as Texture2D
