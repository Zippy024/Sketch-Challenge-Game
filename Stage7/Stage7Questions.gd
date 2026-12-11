extends RefCounted
const VERSION=4
const COUNT=6
const COMMON_REQUEST=["Which installation style matches this kitchen photograph and top view? Please select the most suitable answer.", "ဒီဓာတ်ပုံနဲ့ အပေါ်စီးပုံမှာ ပြထားတဲ့ မီးဖိုချောင်က ဘယ်တပ်ဆင်ပုံစံနဲ့ ကိုက်ညီပါသလဲ။ သင့်တော်တဲ့အဖြေကို ရွေးပေးပါရှင့်။", "このキッチン写真と平面図に合う設置スタイルはどれですか。適切なものを選んでください。"]
const QUESTIONS=[
 {
  "plan": "res://Stage7/Assets/Quiz/pair-01.png",
  "photo_rect": [
   15,
   148,
   868,
   647
  ],
  "plan_rect": [
   930,
   282,
   810,
   380
  ],
  "request": [
   "Which installation style matches this kitchen photograph and top view? Please select the most suitable answer.",
   "ဒီဓာတ်ပုံနဲ့ အပေါ်စီးပုံမှာ ပြထားတဲ့ မီးဖိုချောင်က ဘယ်တပ်ဆင်ပုံစံနဲ့ ကိုက်ညီပါသလဲ။ သင့်တော်တဲ့အဖြေကို ရွေးပေးပါရှင့်။",
   "このキッチン写真と平面図に合う設置スタイルはどれですか。適切なものを選んでください。"
  ],
  "explanation": [
   "The counter sits against a full-height rear wall.",
   "ကောင်တာကျောဘက်မှာ နံရံအပြည့် ရှိပါတယ်။",
   "背面に全面の壁がある設置です。"
  ],
  "correct": 0
 },
 {
  "plan": "res://Stage7/Assets/Quiz/pair-02.png",
  "photo_rect": [
   17,
   199,
   859,
   645
  ],
  "plan_rect": [
   925,
   330,
   810,
   405
  ],
  "request": [
   "Which installation style matches this kitchen photograph and top view? Please select the most suitable answer.",
   "ဒီဓာတ်ပုံနဲ့ အပေါ်စီးပုံမှာ ပြထားတဲ့ မီးဖိုချောင်က ဘယ်တပ်ဆင်ပုံစံနဲ့ ကိုက်ညီပါသလဲ။ သင့်တော်တဲ့အဖြေကို ရွေးပေးပါရှင့်။",
   "このキッチン写真と平面図に合う設置スタイルはどれですか。適切なものを選んでください。"
  ],
  "explanation": [
   "The rear wall combines a full-height section and a half-height section.",
   "ကျောဘက်မှာ နံရံအပြည့်နဲ့ ခါးတဝက်နံရံ နှစ်မျိုး တွဲရှိပါတယ်။",
   "背面に壁と腰壁を組み合わせた設置です。"
  ],
  "correct": 1
 },
 {
  "plan": "res://Stage7/Assets/Quiz/pair-03.png",
  "photo_rect": [
   14,
   244,
   867,
   634
  ],
  "plan_rect": [
   922,
   419,
   820,
   258
  ],
  "request": [
   "Which installation style matches this kitchen photograph and top view? Please select the most suitable answer.",
   "ဒီဓာတ်ပုံနဲ့ အပေါ်စီးပုံမှာ ပြထားတဲ့ မီးဖိုချောင်က ဘယ်တပ်ဆင်ပုံစံနဲ့ ကိုက်ညီပါသလဲ။ သင့်တော်တဲ့အဖြေကို ရွေးပေးပါရှင့်။",
   "このキッチン写真と平面図に合う設置スタイルはどれですか。適切なものを選んでください。"
  ],
  "explanation": [
   "A full-height side wall joins the low rear wall.",
   "ဘေးဘက်နံရံအပြည့်နဲ့ ကျောဘက်ခါးတဝက်နံရံ တွဲရှိပါတယ်။",
   "側面の壁と背面の腰壁を組み合わせた設置です。"
  ],
  "correct": 2
 },
 {
  "plan": "res://Stage7/Assets/Quiz/pair-04.png",
  "photo_rect": [
   8,
   174,
   880,
   639
  ],
  "plan_rect": [
   940,
   374,
   790,
   228
  ],
  "request": [
   "Which installation style matches this kitchen photograph and top view? Please select the most suitable answer.",
   "ဒီဓာတ်ပုံနဲ့ အပေါ်စီးပုံမှာ ပြထားတဲ့ မီးဖိုချောင်က ဘယ်တပ်ဆင်ပုံစံနဲ့ ကိုက်ညီပါသလဲ။ သင့်တော်တဲ့အဖြေကို ရွေးပေးပါရှင့်။",
   "このキッチン写真と平面図に合う設置スタイルはどれですか。適切なものを選んでください。"
  ],
  "explanation": [
   "Low walls wrap around three sides of the counter.",
   "ကောင်တာနောက်နဲ့ ဘေးနှစ်ဖက်ကို ခါးတဝက်နံရံနဲ့ ကာထားပါတယ်။",
   "カウンターの三方を腰壁で囲んだ設置です。"
  ],
  "correct": 3
 },
 {
  "plan": "res://Stage7/Assets/Quiz/pair-05.png",
  "photo_rect": [
   8,
   157,
   872,
   654
  ],
  "plan_rect": [
   920,
   176,
   820,
   611
  ],
  "request": [
   "Which installation style matches this kitchen photograph and top view? Please select the most suitable answer.",
   "ဒီဓာတ်ပုံနဲ့ အပေါ်စီးပုံမှာ ပြထားတဲ့ မီးဖိုချောင်က ဘယ်တပ်ဆင်ပုံစံနဲ့ ကိုက်ညီပါသလဲ။ သင့်တော်တဲ့အဖြေကို ရွေးပေးပါရှင့်။",
   "このキッチン写真と平面図に合う設置スタイルはどれですか。適切なものを選んでください。"
  ],
  "explanation": [
   "The counter stands independently, with no solid partition touching it.",
   "ကောင်တာကို နံရံနဲ့မကပ်ဘဲ ပတ်လည်လွတ်နေအောင် သီးသန့်ထားပါတယ်။",
   "カウンターに壁や腰壁が接していない独立型です。"
  ],
  "correct": 5
 },
 {
  "plan": "res://Levels/Level5/Assets/BuildingPlan.png",
  "reference": true,
  "request": [
   "Which kitchen type is shown in the original reference plan? Please select the most suitable answer.",
   "ဒီအဆောက်အဦပုံမှာ ပြထားတဲ့ မီးဖိုချောင်က ဘယ်အမျိုးအစားနဲ့ ကိုက်ညီပါသလဲ။ သင့်တော်တဲ့အဖြေကို ရွေးပေးပါရှင့်။",
   "元の参考図面にあるキッチンはどのタイプですか。適切なものを選んでください。"
  ],
  "explanation": [
   "The counter faces the living and dining area, with one end attached to the wall: 対面.",
   "ကောင်တာက ဧည့်ခန်းနဲ့ ထမင်းစားခန်းဘက်ကို မျက်နှာမူပြီး အစွန်းတစ်ဖက်က နံရံနဲ့ ကပ်နေလို့ 対面 ပုံစံ ဖြစ်ပါတယ်။",
   "カウンターがリビング・ダイニングに向き、片側が壁に接する対面タイプです。"
  ],
  "correct": 10
 }
]
static func image(index: int, photo: bool) -> Texture2D:
 var entry: Dictionary=QUESTIONS[index]
 if entry.get("reference",false):return load(entry.plan)
 var atlas:=AtlasTexture.new();atlas.atlas=load(entry.plan)
 var bounds: Array=entry.photo_rect if photo else entry.plan_rect
 atlas.region=Rect2(float(bounds[0]),float(bounds[1]),float(bounds[2]),float(bounds[3]))
 atlas.filter_clip=true
 return atlas
