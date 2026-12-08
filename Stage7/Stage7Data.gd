extends RefCounted
# Lesson geometry and original photographs come from the supplied Presentation1.pptx.
const LESSONS=[
 {
  "photo": "res://Stage7/Assets/lesson-01.jpg",
  "plan": "res://Stage7/Assets/plan-01.svg",
  "crop": [
   0.0,
   0.0,
   0.0,
   0.0
  ],
  "target": [
   0.390267893944347,
   0.025956543963836502
  ],
  "title": [
   "Wall-backed kitchen",
   "နံရံကပ် မီးဖိုချောင်",
   "壁付けキッチン"
  ],
  "note": [
   "A full-height wall runs behind the kitchen.",
   "မီးဖိုချောင်ကျောဘက်တွင် နံရံအပြည့်ရှိပါတယ်။",
   "キッチンの背面全体に壁があります。"
  ],
  "callout": [
   "Full-height wall behind kitchen",
   "ကျောဘက်နံရံအပြည့်",
   "背面全体に壁"
  ]
 },
 {
  "photo": "res://Stage7/Assets/lesson-02.jpg",
  "plan": "res://Stage7/Assets/plan-02.svg",
  "crop": [
   0.0,
   0.0,
   0.23353,
   0.05767
  ],
  "target": [
   0.45500472864235814,
   0.2756668536958047
  ],
  "title": [
   "Built partition",
   "နံရံအကာဖြင့် တပ်ဆင်ပုံ",
   "造作壁のあるキッチン"
  ],
  "note": [
   "Full-height walls surround the stove area; a low partition runs behind the sink.",
   "မီးဖိုအရှေ့နှင့်ဘေးတွင် နံရံအပြည့်ရှိပြီး Sink ဘက်တွင် နံရံအနိမ့်ရှိပါတယ်။",
   "コンロの前と横に壁があり、シンク側には腰壁があります。"
  ],
  "callout": [
   "Full wall by the stove; low partition by the sink",
   "မီးဖိုဘက် နံရံအပြည့်၊ Sink ဘက် နံရံအနိမ့်",
   "コンロ側は壁・シンク側は腰壁"
  ]
 },
 {
  "photo": "res://Stage7/Assets/lesson-03.png",
  "plan": "res://Stage7/Assets/plan-03.svg",
  "crop": [
   0.0,
   0.0,
   0.0,
   0.0
  ],
  "target": [
   0.49515834210478504,
   0.28262648827268977
  ],
  "title": [
   "Side-mounted hood",
   "ဘေးနံရံကပ် အငွေ့စုပ်စက်",
   "サイドフード"
  ],
  "note": [
   "A full-height wall is beside the stove; the remaining partition is low.",
   "မီးဖိုဘေးတွင် နံရံအပြည့်ရှိပြီး ကျန်နေရာတွင် နံရံအနိမ့်ရှိပါတယ်။",
   "コンロの横に壁があり、その他の部分は腰壁です。"
  ],
  "callout": [
   "Full-height wall beside the stove; low partition elsewhere",
   "မီးဖိုဘေး နံရံအပြည့်၊ ကျန်နေရာ နံရံအနိမ့်",
   "コンロの横は壁・その他は腰壁"
  ]
 },
 {
  "photo": "res://Stage7/Assets/lesson-04.png",
  "plan": "res://Stage7/Assets/plan-04.svg",
  "crop": [
   0.00925,
   0.04378,
   0.03833,
   0.02123
  ],
  "target": [
   0.46467048347408746,
   0.2844496630920362
  ],
  "title": [
   "Center-mounted hood",
   "အလယ်မှ တပ်ဆင်သည့် အငွေ့စုပ်စက်",
   "センターフード"
  ],
  "note": [
   "Low partitions surround the straight kitchen counter.",
   "ကောင်တာပတ်ပတ်လည်တွင် နံရံအနိမ့်ရှိပါတယ်။",
   "キッチンカウンターの周囲に腰壁があります。"
  ],
  "callout": [
   "Low partitions around the counter",
   "ပတ်ပတ်လည် နံရံအနိမ့်",
   "周囲に腰壁"
  ]
 },
 {
  "photo": "res://Stage7/Assets/lesson-05.png",
  "plan": "res://Stage7/Assets/plan-05.svg",
  "crop": [
   0.0,
   0.02274,
   0.06246,
   0.09692
  ],
  "target": [
   0.1647880087615871,
   0.2959950777360299
  ],
  "title": [
   "Facing / Peninsula",
   "Facing / Peninsula ပုံစံ",
   "対面・ペニンシュラ"
  ],
  "note": [
   "One end joins a wall. Notice the cookscreen in front of the stove.",
   "ကောင်တာတစ်ဖက်က နံရံနဲ့ကပ်နေပါတယ်။ မီးဖိုအရှေ့က ဆီစင်ကာမှန်ကို သတိပြုကြည့်ပါ။",
   "片側が壁に接しています。コンロ前のクックスクリーンに注目しましょう。"
  ],
  "callout": [
   "Cookscreen",
   "ဆီစင်ကာမှန်",
   "クックスクリーン"
  ]
 },
 {
  "photo": "res://Stage7/Assets/lesson-06.png",
  "plan": "res://Stage7/Assets/plan-06.svg",
  "crop": [
   0.04126,
   0.02634,
   0.14517,
   0.08629
  ],
  "target": [
   0.3802856524535975,
   0.3545480177337154
  ],
  "title": [
   "Island",
   "Island ပုံစံ",
   "アイランド"
  ],
  "note": [
   "The kitchen is open on all sides. This example shows an inline triple-wide cooktop.",
   "ကောင်တာပတ်ပတ်လည်တွင် လွတ်နေပါတယ်။ ဒီဥပမာမှာ တန်းစီမီးဖို ၃ လုံးကို ပြထားပါတယ်။",
   "キッチンの周囲が開いています。この例ではトリプルワイドコンロを示しています。"
  ],
  "callout": [
   "Triple-wide cooktop",
   "တန်းစီမီးဖို ၃ လုံး",
   "トリプルワイドコンロ"
  ]
 },
 {
  "photo": "res://Stage7/Assets/lesson-07.jpg",
  "plan": "res://Stage7/Assets/plan-07.svg",
  "crop": [
   0.0,
   0.0,
   0.0,
   0.0
  ],
  "target": [
   0.62,
   0.30
  ],
  "title": [
   "Parallel / II-shaped",
   "မျက်နှာချင်းဆိုင် ကောင်တာနှစ်ခု",
   "Ⅱ型キッチン"
  ],
  "note": [
   "The sink and stove are arranged on opposing counter runs.",
   "Sink နှင့် မီးဖိုကို မျက်နှာချင်းဆိုင် ကောင်တာနှစ်ခုပေါ်တွင် ခွဲတပ်ထားပါတယ်။",
   "シンクとコンロを向かい合う2列のカウンターに配置しています。"
  ],
  "callout": [
   "Two opposing counter runs",
   "မျက်နှာချင်းဆိုင် ကောင်တာနှစ်ခု",
   "向かい合う2列のカウンター"
  ]
 },
 {
  "photo": "res://Stage7/Assets/lesson-08.jpg",
  "plan": "res://Stage7/Assets/plan-08.svg",
  "crop": [
   0.0,
   0.0,
   0.0,
   0.0
  ],
  "target": [
   0.42,
   0.24
  ],
  "title": [
   "L-shaped",
   "L ပုံစံ မီးဖိုချောင်",
   "L型キッチン"
  ],
  "note": [
   "Two connected counter arms form a right-angle corner.",
   "ကောင်တာနှစ်ဖက်ကို ထောင့်မှန်ဆက်ပြီး L ပုံစံ တပ်ဆင်ထားပါတယ်။",
   "2つのカウンターが直角につながったL字型です。"
  ],
  "callout": [
   "Right-angle corner",
   "ထောင့်မှန်ဆက်ထားသည့်နေရာ",
   "直角につながるコーナー"
  ]
 }
]
const TYPES=[["I-shaped", "I ပုံစံ", "I型"], ["L-shaped", "L ပုံစံ", "L型"], ["Facing / Peninsula", "Facing / Peninsula", "対面・ペニンシュラ"], ["Parallel / II-shaped", "ကောင်တာနှစ်ခု မျက်နှာချင်းဆိုင်", "Ⅱ型"], ["Island", "Island ပုံစံ", "アイランド"]]
const QUIZ_OPTIONS=[[0,1,2,4],[0,1,3,4],[0,1,2,4]]
const CORRECT=[0,4,2]
const EXPLANATIONS=[["The worktop, sink and stove form one straight run against a wall.", "ကောင်တာ၊ Sink နှင့် မီးဖိုကို နံရံတစ်လျှောက် တန်းစီထားတဲ့ I ပုံစံဖြစ်ပါတယ်။", "作業台・シンク・コンロが壁に沿って一直線に並ぶI型です。"], ["The kitchen worktop is separate from the room walls, with space around all four sides.", "ကောင်တာက နံရံနဲ့မကပ်ဘဲ လေးဖက်ပတ်လည် လွတ်နေတဲ့ Island ပုံစံဖြစ်ပါတယ်။", "キッチンが壁から離れ、四方が開いているアイランド型です。"], ["The kitchen in the original plan faces the living and dining area. Its counter is not arranged along the room perimeter wall.", "မူရင်း plan ထဲက မီးဖိုချောင်က ဧည့်ခန်းနဲ့ ထမင်းစားခန်းဘက်ကို မျက်နှာမူထားတဲ့ Facing ပုံစံဖြစ်ပါတယ်။", "元の図面のキッチンは、リビング・ダイニングに向かう対面型です。"]]

static func text(values: Array, language: String) -> String:
 return str(values[{"en":0,"mm":1,"jp":2}.get(language,0)])
