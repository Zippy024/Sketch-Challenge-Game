extends RefCounted

const STEP_LEARN := 0
const STEP_QUIZ := 1
const STEP_REVIEW := 2
const QUESTION_COUNT := 8

const RESULT_SPEECH := {
	"wrong": [
		"A few things still seem a little off.",
		"နည်းနည်းလွဲနေတာတွေ ရှိသေးသလိုပဲနော်။",
		"少し違うところがあるようですね。"
	],
	"correct": [
		"You understand it well now.",
		"ကောင်းကောင်းနားလည်ပါပြီရှင်။",
		"よく理解できましたね。"
	]
}

const LESSONS := [
	{
		"id": "door_meaning",
		"title": [
			"1. Door symbols",
			"1. တံခါး သင်္ကေတ",
			"1. ドアの記号"
		],
		"speech": [
			"These symbols on the drawing represent the positions of doors that open and close.",
			"Drawing ပုံထဲက ဒီသင်္ကေတလေးတွေဟာ အဖွင့်အပိတ် တံခါးရှိတဲ့ နေရာကို ကိုယ်စားပြုပြီး ရေးဆွဲထားတာ ဖြစ်ပါတယ်။",
			"図面のこの記号は、開閉するドアの位置を表しています。"
		],
		"rule": [
			"How the door symbol is formed",
			"တံခါး သင်္ကေတ ဖြစ်ပေါ် လာပုံ",
			"ドア記号ができるまで"
		]
	},
	{
		"id": "door_kitchen_check",
		"title": [
			"2. Check clearance before placing objects",
			"2. တံခါး သင်္ကေတထည့်ထားရခြင်း ရည်ရွယ်ချက်",
			"2. 配置前に開閉範囲を確認"
		],
		"speech": [
			"The door opening path is drawn so that, when placing a kitchen or cupboard, you can check whether it stays clear of the door.",
			"ဘာလို့ အခုပုံစံလိုမျိုး ပြထားရသလဲဆိုရင် ပစ္စည်းတစ်ခုခု၊ ဥပမာ မီးဖိုချောင်၊ ဗီရိုကို နေရာချတော့မယ်ဆိုရင် အဲဒီနေရာတွေနဲ့ လွတ်ကင်းရဲ့လားဆိုတာ သိနိုင်အောင် ပြထားပေးခြင်း ဖြစ်ပါတယ်။",
			"キッチンや収納などを配置するときに、ドアの開閉範囲に当たらないか確認できるよう、この形で描かれています。"
		],
		"rule": [
			"No objects in the door opening area.",
			"တံခါးဖွင့်ဧရိယာအတွင်း ဘာပစ္စည်းမှ မထားပါနှင့်။",
			"ドアの開閉範囲には何も置かない。"
		]
	},
	{
		"id": "drawing_units",
		"title": [
			"3. Myanmar and Japanese drawing units",
			"3. မြန်မာနှင့် ဂျပန် အတိုင်းတာယူနစ်",
			"3. ミャンマーと日本の寸法単位"
		],
		"speech": [
			"Traditional Myanmar house dimensions are often shown in feet and inches, while Japanese house drawings usually show dimensions in millimeters.",
			"မြန်မာ့ရိုးရာ အိမ်အတိုင်းအတာတွေကို ပေ၊ လက်မ အစရှိသဖြင့် ဖော်ပြလေ့ရှိပေမယ့် ဂျပန်အိမ်ပုံစံတွေမှာတော့ မီလီမီတာနဲ့ ဖော်ပြလေ့ရှိကြပါတယ်။",
			"ミャンマーの伝統的な住宅寸法はフィート・インチで、日本の住宅図面は主にミリメートルで表されます。"
		],
		"rule": [
			"Myanmar: feet / inches | Japan: mm",
			"မြန်မာ — ပေ / လက်မ | ဂျပန် — mm",
			"ミャンマー：ft / in｜日本：mm"
		]
	},
	{
		"id": "unit_conversion_values",
		"title": [
			"4. Inches, feet and millimeters",
			"4. လက်မ၊ ပေနှင့် မီလီမီတာဆက်သွယ်ချက်",
			"4. インチ・フィートとミリメートル"
		],
		"speech": [
			"One inch equals 25.4 millimeters. One foot equals 304.8 millimeters.",
			"တစ်လက်မရဲ့ အရွယ်အစားဟာ 25.4 မီလီမီတာနဲ့ ညီမျှပါတယ်။ တစ်ပေဆိုရင် 304.8 မီလီမီတာနဲ့ ညီမျှပါတယ်။",
			"1インチは25.4ミリメートル、1フィートは304.8ミリメートルです。"
		],
		"rule": [
			"1 inch = 25.4 mm | 1 foot = 12 inches = 304.8 mm",
			"၁ လက်မ = 25.4 mm | ၁ ပေ = ၁၂ လက်မ = 304.8 mm",
			"1インチ＝25.4mm｜1フィート＝12インチ＝304.8mm"
		]
	},
	{
		"id": "house_15ft",
		"title": [
			"5. A 15-foot-high house",
			"5. လက်တွေ့ မြင်ယောင်ကြည့်ခြင်း",
			"5. 高さ15フィートの家"
		],
		"speech": [
			"To picture this in real life, a house measuring 15 feet from the ground to the roof ridge is 4572 millimeters high.",
			"လက်တွေ့ မြင်ယောင်ကြည့်မယ်ဆိုရင် ၁၅ ပေမြင့်တဲ့ အိမ်တစ်လုံးရဲ့ အမြင့်ဟာ မီလီမီတာအားဖြင့် 4572 မီလီမီတာ ရှိပါတယ်။",
			"実際の大きさを想像してみましょう。地面から屋根の頂点まで15フィートの家は、高さ4572ミリメートルです。"
		],
		"rule": [
			"15 ft × 304.8 = 4572 mm",
			"၁၅ ပေ × 304.8 = 4572 mm",
			"15フィート × 304.8 = 4572mm"
		]
	}
]

const QUESTIONS := [
	{
		"id": "v2_count",
		"topic": "door",
		"title": [
			"Count the door symbols",
			"တံခါးသင်္ကေတ ရေတွက်ပါ",
			"ドア記号を数える"
		],
		"prompt": [
			"How many swinging door openings are shown in this drawing?",
			"ဒီ Drawing ထဲမှာ အဖွင့်အပိတ် တံခါးပေါက် စုစုပေါင်း ဘယ်နှစ်ခုရှိသလဲ။",
			"この図面の開き戸の出入口は全部でいくつありますか。"
		],
		"hint": [
			"Count each opening once, including closets and the bathroom.",
			"ဗီရိုနဲ့ ရေချိုးခန်းတံခါးတွေအပါအဝင် တံခါးပေါက်တစ်ပေါက်ကို တစ်ခုစီ ရေတွက်ပါ။",
			"収納と浴室も含め、出入口を一つずつ数えましょう。"
		],
		"explanation": [
			"There are ten swing-door openings, including the bathroom door. Count each double-leaf opening once.",
			"ရေချိုးခန်းတံခါးအပါအဝင် တံခါးပေါက် ၁၀ ပေါက် ရှိပါတယ်။ ရွက်နှစ်ဖက်ပါတဲ့ တံခါးပေါက်ကို တစ်ပေါက်အဖြစ် ရေတွက်ထားပါတယ်။",
			"浴室のドアを含めて出入口は10か所です。両開きの扉は1か所と数えます。"
		],
		"input": "choice",
		"expected": 10,
		"tolerance": 0,
		"unit": "",
		"correct": 2,
		"options": [
			{
				"kind": "answer_0",
				"label": [
					"8",
					"8",
					"8"
				],
				"desc": [
					"8",
					"8",
					"8"
				]
			},
			{
				"kind": "answer_1",
				"label": [
					"9",
					"9",
					"9"
				],
				"desc": [
					"9",
					"9",
					"9"
				]
			},
			{
				"kind": "answer_2",
				"label": [
					"10",
					"10",
					"10"
				],
				"desc": [
					"10",
					"10",
					"10"
				]
			},
			{
				"kind": "answer_3",
				"label": [
					"12",
					"12",
					"12"
				],
				"desc": [
					"12",
					"12",
					"12"
				]
			}
		]
	},
	{
		"id": "v2_cupboard",
		"topic": "door",
		"title": [
			"Place the cupboard",
			"ဗီရိုကို နေရာချပါ",
			"収納の配置"
		],
		"prompt": [
			"I would like to place a cupboard here. Choose a position that does not block the door opening or passage.",
			"ဒီအနားမှာ ဗီရိုတစ်ခု ထားချင်ပါတယ်။ တံခါးဖွင့်ရာနဲ့ လမ်းကြောင်း မပိတ်တဲ့နေရာကို ရွေးပါ။",
			"ここに収納を置きたいです。ドアの開閉や通路を塞がない位置を選んでください。"
		],
		"hint": [
			"Check whether the door can open all the way.",
			"တံခါးကို အပြည့်ဖွင့်နိုင်ရဲ့လား စစ်ကြည့်ပါ။",
			"ドアを全開にできるか確認しましょう。"
		],
		"explanation": [
			"Position B avoids the entrance door and the wardrobe access.",
			"နေရာ B က ဝင်ပေါက်တံခါးနဲ့ ဗီရိုဖွင့်သုံးမယ့် လမ်းကြောင်းကို မပိတ်ပါဘူး။",
			"位置Bは入口ドアと収納の使用範囲を塞ぎません。"
		],
		"input": "choice",
		"expected": 0,
		"tolerance": 0,
		"unit": "",
		"correct": 1,
		"options": [
			{
				"kind": "answer_0",
				"label": [
					"Position A",
					"နေရာ A",
					"位置A"
				],
				"desc": [
					"Position A",
					"နေရာ A",
					"位置A"
				]
			},
			{
				"kind": "answer_1",
				"label": [
					"Position B",
					"နေရာ B",
					"位置B"
				],
				"desc": [
					"Position B",
					"နေရာ B",
					"位置B"
				]
			},
			{
				"kind": "answer_2",
				"label": [
					"Position C",
					"နေရာ C",
					"位置C"
				],
				"desc": [
					"Position C",
					"နေရာ C",
					"位置C"
				]
			}
		]
	},
	{
		"id": "v2_inch",
		"topic": "units",
		"title": [
			"One inch in millimeters",
			"၁ လက်မကို mm ပြောင်းပါ",
			"1インチをmmに換算"
		],
		"prompt": [
			"How many millimeters are in one inch?",
			"တစ်လက်မမှာ မီလီမီတာ ဘယ်လောက်ရှိသလဲ။",
			"1インチは何ミリメートルですか。"
		],
		"hint": [
			"Use the inch and millimeter relationship you learned.",
			"သင်ခဲ့တဲ့ လက်မနဲ့ mm ဆက်သွယ်ချက်ကို အသုံးပြုပါ။",
			"学んだインチとmmの関係を使いましょう。"
		],
		"explanation": [
			"1 inch equals 25.4 mm.",
			"၁ လက်မ = 25.4 mm ဖြစ်ပါတယ်။",
			"1インチ＝25.4mmです。"
		],
		"input": "number",
		"expected": 25.4,
		"tolerance": 0.001,
		"unit": "mm",
		"correct": 0,
		"options": [
			{
				"kind": "answer_0",
				"label": [
					"25.4 mm",
					"25.4 mm",
					"25.4 mm"
				],
				"desc": [
					"25.4 mm",
					"25.4 mm",
					"25.4 mm"
				]
			},
			{
				"kind": "answer_1",
				"label": [
					"Entered value",
					"ဖြည့်ထားသောတန်ဖိုး",
					"入力値"
				],
				"desc": [
					"Entered value",
					"ဖြည့်ထားသောတန်ဖိုး",
					"入力値"
				]
			}
		]
	},
	{
		"id": "v2_3400",
		"topic": "units",
		"title": [
			"3400 mm in inches",
			"3400 mm ကို လက်မပြောင်းပါ",
			"3400mmをインチに換算"
		],
		"prompt": [
			"How many inches are in 3400 millimeters?",
			"၃၄၀၀ မီလီမီတာမှာ ဘယ်နှစ်လက်မရှိသလဲ။",
			"3400ミリメートルは何インチですか。"
		],
		"hint": [
			"Convert millimeters to inches; round to two decimal places.",
			"mm ကနေ လက်မကို ပြောင်းပြီး ဒဿမ ၂ နေရာအထိ ယူပါ။",
			"mmをインチに換算し、小数第2位に丸めます。"
		],
		"explanation": [
			"3400 ÷ 25.4 = 133.858… ≈ 133.86 inches.",
			"3400 ÷ 25.4 = 133.858… ≈ 133.86 လက်မ ဖြစ်ပါတယ်။",
			"3400 ÷ 25.4 ≈ 133.86インチです。"
		],
		"input": "choice",
		"expected": 133.86,
		"tolerance": 0.005,
		"unit": "in",
		"correct": 1,
		"options": [
			{
				"kind": "answer_0",
				"label": [
					"133.85 inches",
					"133.85 inches",
					"133.85 inches"
				],
				"desc": [
					"133.85 inches",
					"133.85 inches",
					"133.85 inches"
				]
			},
			{
				"kind": "answer_1",
				"label": [
					"133.86 inches",
					"133.86 inches",
					"133.86 inches"
				],
				"desc": [
					"133.86 inches",
					"133.86 inches",
					"133.86 inches"
				]
			},
			{
				"kind": "answer_2",
				"label": [
					"134.00 inches",
					"134.00 inches",
					"134.00 inches"
				],
				"desc": [
					"134.00 inches",
					"134.00 inches",
					"134.00 inches"
				]
			},
			{
				"kind": "answer_3",
				"label": [
					"13.39 inches",
					"13.39 inches",
					"13.39 inches"
				],
				"desc": [
					"13.39 inches",
					"13.39 inches",
					"13.39 inches"
				]
			}
		]
	},
	{
		"id": "v2_compare",
		"topic": "units",
		"title": [
			"Compare the lengths",
			"အရှည်နှစ်ခု နှိုင်းယှဉ်ပါ",
			"長さを比べる"
		],
		"prompt": [
			"Which is longer: 10 millimeters or one inch?",
			"10 mm နဲ့ 1 inch ရဲ့ အရွယ်အစား ဘယ်ဟာက ပိုကြီးသလဲ။",
			"10mmと1インチでは、どちらが長いですか。"
		],
		"hint": [
			"Compare both using the same unit.",
			"နှစ်ခုလုံးကို ယူနစ်တူအောင် ပြောင်းပြီး နှိုင်းယှဉ်ပါ။",
			"同じ単位にそろえて比べましょう。"
		],
		"explanation": [
			"1 inch is 25.4 mm, so it is longer than 10 mm.",
			"၁ လက်မက 25.4 mm ဖြစ်လို့ 10 mm ထက် ပိုရှည်ပါတယ်။",
			"1インチは25.4mmなので10mmより長いです。"
		],
		"input": "choice",
		"expected": 0,
		"tolerance": 0,
		"unit": "",
		"correct": 2,
		"options": [
			{
				"kind": "answer_0",
				"label": [
					">",
					">",
					">"
				],
				"desc": [
					">",
					">",
					">"
				]
			},
			{
				"kind": "answer_1",
				"label": [
					"=",
					"=",
					"="
				],
				"desc": [
					"=",
					"=",
					"="
				]
			},
			{
				"kind": "answer_2",
				"label": [
					"<",
					"<",
					"<"
				],
				"desc": [
					"<",
					"<",
					"<"
				]
			}
		]
	},
	{
		"id": "v2_direction",
		"topic": "door",
		"title": [
			"Which way does the door open?",
			"တံခါးဖွင့်ဘက်ကို ကြည့်ပါ",
			"ドアが開く向き"
		],
		"prompt": [
			"Does this door push open into the room or pull open out of the room?",
			"ဒီတံခါးက အထဲကို တွန်းဖွင့်ရတာလား၊ အပြင်ကို ဆွဲဖွင့်ရတာလား။",
			"このドアは、室内へ押して開きますか。室外へ引いて開きますか。"
		],
		"hint": [
			"Stand on the corridor side and follow the arc.",
			"စင်္ကြံဘက်မှာ ရပ်နေတယ်လို့ ယူဆပြီး မျဉ်းကွေးကို ကြည့်ပါ။",
			"廊下側から見て、円弧の位置を確認しましょう。"
		],
		"explanation": [
			"From the corridor side, push the door into the room. The arc is inside.",
			"စင်္ကြံဘက်က ကြည့်ရင် အခန်းအတွင်းကို တွန်းဖွင့်ရပါတယ်။ အဖွင့်လမ်းကြောင်းက အခန်းအတွင်းမှာ ရှိပါတယ်။",
			"廊下側から室内へ押して開きます。円弧は室内にあります。"
		],
		"input": "choice",
		"expected": 0,
		"tolerance": 0,
		"unit": "",
		"correct": 0,
		"options": [
			{
				"kind": "answer_0",
				"label": [
					"Push into room",
					"အတွင်းကို တွန်းဖွင့်",
					"室内へ押す"
				],
				"desc": [
					"Push into room",
					"အတွင်းကို တွန်းဖွင့်",
					"室内へ押す"
				]
			},
			{
				"kind": "answer_1",
				"label": [
					"Pull out to corridor",
					"အပြင်ကို ဆွဲဖွင့်",
					"廊下へ引く"
				],
				"desc": [
					"Pull out to corridor",
					"အပြင်ကို ဆွဲဖွင့်",
					"廊下へ引く"
				]
			}
		]
	},
	{
		"id": "v2_person",
		"topic": "units",
		"title": [
			"A five-foot-tall person",
			"အရပ် ၅ ပေကို mm ပြောင်းပါ",
			"身長5フィートをmmに換算"
		],
		"prompt": [
			"How many millimeters is the height of a five-foot-tall person?",
			"အရပ် ၅ ပေရှိတဲ့ လူတစ်ယောက်ကို မီလီမီတာနဲ့ ဖော်ပြရင် ဘယ်လောက်ဖြစ်မလဲ။",
			"身長5フィートの人の身長は何ミリメートルですか。"
		],
		"hint": [
			"Use the millimeters in one foot.",
			"၁ ပေမှာရှိတဲ့ မီလီမီတာတန်ဖိုးကို အသုံးပြုပါ။",
			"1フィートのmmの値を使いましょう。"
		],
		"explanation": [
			"5 × 304.8 = 1524 mm.",
			"5 × 304.8 = 1524 mm ဖြစ်ပါတယ်။",
			"5 × 304.8＝1524mmです。"
		],
		"input": "number",
		"expected": 1524,
		"tolerance": 0.001,
		"unit": "mm",
		"correct": 0,
		"options": [
			{
				"kind": "answer_0",
				"label": [
					"1524 mm",
					"1524 mm",
					"1524 mm"
				],
				"desc": [
					"1524 mm",
					"1524 mm",
					"1524 mm"
				]
			},
			{
				"kind": "answer_1",
				"label": [
					"Entered value",
					"ဖြည့်ထားသောတန်ဖိုး",
					"入力値"
				],
				"desc": [
					"Entered value",
					"ဖြည့်ထားသောတန်ဖိုး",
					"入力値"
				]
			}
		]
	},
	{
		"id": "v2_priority",
		"topic": "door",
		"title": [
			"Check the door clearance",
			"တံခါးလွတ်ကင်းမှု စစ်ဆေးပါ",
			"ドアの開閉範囲を確認"
		],
		"prompt": [
			"What should you do in the situation shown?",
			"ပုံထဲကအတိုင်းဆိုရင် ဘာဆက်လုပ်သင့်သလဲ။",
			"図の状況では、どうすればよいですか。"
		],
		"hint": [
			"First consider a solution that keeps the door usable.",
			"တံခါးကို လွတ်လပ်စွာ သုံးနိုင်အောင် လုပ်မယ့်နည်းကို စဉ်းစားပါ။",
			"ドアを安全に使える配置を考えましょう。"
		],
		"explanation": [
			"The 150 mm overlap can be cleared by moving the counter into the 200 mm space above, keeping the required 2400 mm length.",
			"အပေါ်ဘက်မှာ 200 mm လွတ်နေပါတယ်။ ကောင်တာကို အပေါ်ဘက် 150 mm ရွှေ့ရင် တံခါးလမ်းကြောင်းနဲ့ လွတ်ပြီး လိုအပ်တဲ့ 2,400 mm အရှည်ကိုလည်း ထိန်းထားနိုင်ပါတယ်။",
			"上側の空きは200mmです。上へ150mm移動すれば、必要な長さ2400mmを保ったままドアの開閉範囲を確保できます。"
		],
		"input": "choice",
		"expected": 0,
		"tolerance": 0,
		"unit": "",
		"correct": 0,
		"options": [
			{
				"kind": "answer_0",
				"label": [
					"Move the kitchen toward the free wall space",
					"မီးဖိုချောင်ကို လွတ်နေတဲ့ နံရံဘက် ကပ်ရွှေ့မယ်။",
					"空いている壁側へキッチンを移動する"
				],
				"desc": [
					"Move the kitchen toward the free wall space",
					"မီးဖိုချောင်ကို လွတ်နေတဲ့ နံရံဘက် ကပ်ရွှေ့မယ်။",
					"空いている壁側へキッチンを移動する"
				]
			},
			{
				"kind": "answer_1",
				"label": [
					"Leave it as it is",
					"ဒီအတိုင်းထားလိုက်မယ်။",
					"そのままにする"
				],
				"desc": [
					"Leave it as it is",
					"ဒီအတိုင်းထားလိုက်မယ်။",
					"そのままにする"
				]
			},
			{
				"kind": "answer_2",
				"label": [
					"Make the counter longer",
					"ကောင်တာအရှည်ကို ပိုရှည်လိုက်မယ်။",
					"カウンターを長くする"
				],
				"desc": [
					"Make the counter longer",
					"ကောင်တာအရှည်ကို ပိုရှည်လိုက်မယ်။",
					"カウンターを長くする"
				]
			},
			{
				"kind": "answer_3",
				"label": [
					"Make the counter shorter",
					"ကောင်တာအရှည်ကို ပိုတိုလိုက်မယ်။",
					"カウンターを短くする"
				],
				"desc": [
					"Make the counter shorter",
					"ကောင်တာအရှည်ကို ပိုတိုလိုက်မယ်။",
					"カウンターを短くする"
				]
			}
		]
	}
]

static func text(value: Array, language: String) -> String:
	var idx: int = int({"en": 0, "mm": 1, "jp": 2}.get(language, 0))
	return str(value[clampi(idx, 0, value.size() - 1)])
