extends RefCounted
# Stove ES/GS codes and pictures follow the user-supplied eight-choice board.
# Existing option IDs remain accepted to preserve local saves.
const CATEGORIES := [
	{"id":"sink", "title":["Sink", "ဘေစင်", "シンク"], "options":[
		["sk001", "Stainless sink M", "Stainless sink M", "ステンレス M\nSK-001"],
		["sk002", "G sink 76", "G sink 76", "Gシンク76\nSK-002"],
		["sk003", "White sink", "White sink", "ホワイトシンク\nSK-003"],
		["sk004", "Mist beige sink", "Mist beige sink", "ミストベージュ\nSK-004"],
		["sk005", "Mist gray sink", "Mist gray sink", "ミストグレー\nSK-005"],
		["sk006", "Stainless M type", "Stainless M type", "ステンレス Mタイプ\nSK-006"],
	]},
	{"id":"faucet", "title":["Faucet", "ရေပိုက်ခေါင်း", "水栓"], "options":[
		["mf001", "Mixing long spout chrome", "Mixing long spout chrome", "混合水栓 ロング\nMF-001"],
		["wp001", "Integrated purifier chrome", "Integrated purifier chrome", "浄水器一体水栓\nWP-001"],
		["sf001", "Sensor chrome", "Sensor chrome", "センサー クロム\nSF-001"],
		["mf002", "Round neck matte black", "Round neck matte black", "ラウンド ブラック\nMF-002"],
		["sf002", "Sensor matte black", "Sensor matte black", "センサー ブラック\nSF-002"],
		["mf003", "Mixing foam chrome", "Mixing foam chrome", "混合水栓 泡沫\nMF-003"],
		["wp002", "Dedicated purifier", "Dedicated purifier", "浄水器専用水栓\nWP-002"],
		["mf004", "Hand shower chrome", "Hand shower chrome", "ハンドシャワー\nMF-004"],
	]},
	{"id":"hood", "title":["Range hood", "Hood", "レンジフード"], "options":[
		["rh001", "Clean hood", "Clean hood", "クリーンフード\nRH-001"],
		["rh002", "Smart hood", "Smart hood", "スマートフード\nRH-002"],
		["rh003", "Stylish hood", "Stylish hood", "スタイリッシュ\nRH-003"],
		["rh004", "Slim hood", "Slim hood", "薄型フード\nRH-004"],
		["rh005", "Boot hood", "Boot hood", "ブーツ型フード\nRH-005"],
		["rh006", "Side hood", "Side hood", "サイドフード\nRH-006"],
	]},
	{"id":"cooktop", "title":["Stove", "မီးဖို", "加熱機器"], "options":[
		["es0001", "Electric Stove (2 Burner)", "Electric Stove (2 Burner)", "電気コンロ 2口\nES-0001"],
		["es0002", "Electric Stove (2 Burner)", "Electric Stove (2 Burner)", "電気コンロ 2口\nES-0002"],
		["es0003", "Electric Stove (2 Burner)", "Electric Stove (2 Burner)", "電気コンロ 2口\nES-0003"],
		["es0004", "Electric Stove (2 Burner)", "Electric Stove (2 Burner)", "電気コンロ 2口\nES-0004"],
		["gs0001", "Gas Stove (3 Burner)", "Gas Stove (3 Burner)", "ガスコンロ 3口\nGS-0001"],
		["gs0002", "Gas Stove (3 Burner)", "Gas Stove (3 Burner)", "ガスコンロ 3口\nGS-0002"],
		["gs0003", "Gas Stove (3 Burner)", "Gas Stove (3 Burner)", "ガスコンロ 3口\nGS-0003"],
		["gs0004", "Gas Stove (3 Burner)", "Gas Stove (3 Burner)", "ガスコンロ 3口\nGS-0004"],
	]},
	{"id":"counter", "title":["Counter Color", "ကောင်တာမျက်နှာပြင်အရောင်", "カウンターカラー"], "options":[
		["dg0001", "Dark Gray", "Dark Gray", "ダークグレー\nDG-0001"],
		["mg0001", "Middle Gray", "Middle Gray", "ミドルグレー\nMG-0001"],
		["wh0001", "White", "White", "ホワイト\nWH-0001"],
		["my0001", "Mist Gray", "Mist Gray", "ミストグレー\nMY-0001"],
		["mb0001", "Mist Beige", "Mist Beige", "ミストベージュ\nMB-0001"],
		["gw0001", "Granite White", "Granite White", "グラニットホワイト\nGW-0001"],
		["ss0001", "Stainless Silver", "Stainless Silver", "ステンレスシルバー\nSS-0001"],
	]},
	{"id":"handles", "title":["Door Handle", "တံခါးလက်ကိုင်", "取っ手"], "options":[
		["round0001", "Round Handle", "Round Handle", "丸棒 ブラック\nRH-0001"],
		["lh0001", "Line Handle Silver", "Line Handle Silver", "ライン シルバー\nLH-0001"],
		["lh0002", "Line Handle Black", "Line Handle Black", "ライン ブラック\nLH-0002"],
		["bh0001", "Bar Handle Black", "Bar Handle Black", "バー ブラック\nBH-0001"],
		["th0001", "Knob and Bar Silver", "Knob and Bar Silver", "つまみ＋バー 銀\nTH-0001"],
		["th0002", "Knob and Bar Black", "Knob and Bar Black", "つまみ＋バー 黒\nTH-0002"],
		["th0003", "Knob and Bar Gold", "Knob and Bar Gold", "つまみ＋バー 金\nTH-0003"],
		["fh0001", "Flat Handle Black", "Flat Handle Black", "フラット ブラック\nFH-0001"],
	]},
	{"id":"floor", "title":["Floor Color", "ကြမ်းခင်းအရောင်", "床カラー"], "options":[
		["dw0001", "Dark Wood", "Dark Wood", "ダークウッド\nDW-0001"],
		["mw0001", "Medium Wood", "Medium Wood", "ミディアムウッド\nMW-0001"],
		["lw0001", "Light Wood", "Light Wood", "ライトウッド\nLW-0001"],
		["ww0001", "White Wood", "White Wood", "ホワイトウッド\nWW-0001"],
		["gs0001", "Gray Stone", "Gray Stone", "グレーストーン\nGS-0001"],
	]},
	{"id":"doors", "title":["Door Color", "တံခါးနှင့် ဗီရိုအရောင်", "扉・キャビネットカラー"], "options":[
		["dg0001", "Dark Gray", "Dark Gray", "ダークグレー\nDG-0001"],
		["mg0001", "Medium Gray", "Medium Gray", "ミディアムグレー\nMG-0001"],
		["wh0001", "White", "White", "ホワイト\nWH-0001"],
		["sb0001", "Soil Black", "Soil Black", "ソイルブラック\nSB-0001"],
		["pg0001", "Pearl Gray", "Pearl Gray", "パールグレー\nPG-0001"],
		["bo0001", "Black Oak", "Black Oak", "ブラックオーク\nBO-0001"],
		["no0001", "Navy Oak", "Navy Oak", "ネイビーオーク\nNO-0001"],
		["bg0001", "Blue Gray Oak", "Blue Gray Oak", "ブルーグレーオーク\nBG-0001"],
		["ga0001", "Greige Ash", "Greige Ash", "グレージュアッシュ\nGA-0001"],
		["wn0001", "Walnut", "Walnut", "ウォールナット\nWN-0001"],
		["cr0001", "Cherry", "Cherry", "チェリー\nCR-0001"],
		["io0001", "Idea Oak", "Idea Oak", "イデアオーク\nIO-0001"],
		["go0001", "Greige Oak", "Greige Oak", "グレージュオーク\nGO-0001"],
		["mw0001", "Moist White", "Moist White", "モイストホワイト\nMW-0001"],
		["fg0001", "Fog Gray", "Fog Gray", "フォググレー\nFG-0001"],
		["gw0001", "Glossy White", "Glossy White", "グロッシーホワイト\nGW-0001"],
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
