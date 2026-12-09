extends RefCounted
const KEYS: Array[String]=["right_cabinet","left_cabinet","hood_width","wall_from_floor","overall_height"]
const EXPECTED={"left_cabinet":1050,"right_cabinet":1050,"hood_width":900,"wall_from_floor":1200,"overall_height":2400}
const PROMPTS={
 "left_cabinet":["And what is the width of the section to the left of the dishwasher?","ပန်းကန်ဆေးစက်ရဲ့ ဘယ်ဘက်အခြမ်းကရော အကျယ် ဘယ်လောက်ရှိသလဲ။","食洗機の左側の幅はどのくらいですか？"],
 "right_cabinet":["What is the width of the section to the right of the dishwasher?","ပန်းကန်ဆေးစက်ရဲ့ ညာဘက်အခြမ်းက အကျယ်ဘယ်လောက်ရှိသလဲ။","食洗機の右側の幅はどのくらいですか？"],
 "hood_width":["How wide is the hood?","Hood ရဲ့ အကျယ်ကရော ဘယ်လောက်ရှိပါသလဲ။","レンジフードの幅はどのくらいですか？"],
 "wall_from_floor":["How high is the top of the half-height wall above the floor?","ခါးတစ်ဝက်နံရံရဲ့ အမြင့်ကရော ဘယ်လောက်ရှိပါသလဲ။","腰壁の床からの高さはどのくらいですか？"],
 "overall_height":["What is the total height of the wall?","နံရံတစ်ခုလုံးရဲ့ စုစုပေါင်းအမြင့်ကရော ဘယ်လောက်လဲ။","壁全体の高さはどのくらいですか？"],
 "total":["Find the total kitchen length. Take care: the two 1500 mm spans overlap at the dishwasher.","မီးဖိုချောင် စုစုပေါင်းအလျားကို တွက်ပေးပါ။ 1500 mm နှစ်ပိုင်းမှာ Dishwasher နေရာ ထပ်နေတယ်ဆိုတာ သတိထားပါ။","全長を求めてください。1500 mmの2区間は食洗機部分で重なっています。"]}
const HINTS={
 "left_cabinet":["The total includes both cabinets and the dishwasher. Remove the two known widths.","စုစုပေါင်းထဲမှာ ဗီရိုနှစ်ခုနဲ့ Dishwasher ပါပါတယ်။ သိပြီးသား အကျယ်နှစ်ခုကို ဖယ်ကြည့်ပါ။","全長には左右のキャビネットと食洗機が含まれます。分かっている2つの幅を引きましょう。"],
 "right_cabinet":["The second span also includes the dishwasher.","နောက်အလျားထဲမှာလည်း Dishwasher အကျယ် ပါနေပါတယ်။","もう一方の区間にも食洗機が含まれます。"],
 "hood_width":["The hood ends 150 mm before the cabinet edge.","Hood က ဗီရိုအစွန်းထက် 150 mm စောပြီးဆုံးနေတာပါ။","フードはキャビネット端より150 mm手前で終わります。"],
 "wall_from_floor":["350 mm starts above the counter; include the counter height.","350 mm က ကောင်တာအပေါ်ကနေ စတိုင်းတာပါ။ ကောင်တာအမြင့်ကိုပါ ထည့်တွက်ပါ။","350 mmはカウンター上からです。カウンター高さも含めましょう。"],
 "overall_height":["The upper and lower vertical sections join at the wall top.","အပေါ်နဲ့အောက် အမြင့်နှစ်ပိုင်းက နံရံထိပ်မှာ ဆက်နေတာပါ။","上下の高さ区間は腰壁上端でつながります。"],
 "total":["Add the two cabinet widths and one dishwasher width, or subtract the overlap from the two spans.","ဗီရိုနှစ်ခုနဲ့ Dishwasher တစ်ခုကို ပေါင်းပါ။ ဒါမှမဟုတ် အလျားနှစ်ပိုင်းပေါင်းပြီး ထပ်နေတဲ့နေရာကို နုတ်ပါ။","キャビネット2台と食洗機1台を足すか、2区間の合計から重複分を引きましょう。"]}
static func prompt(key: String) -> Array:return PROMPTS[key]
static func hint(key: String) -> Array:return HINTS[key]
static func answer_correct(key: String,value: Variant) -> bool:
 var text: String=str(value).strip_edges()
 return text.is_valid_int() and int(text)==EXPECTED.get(key,-1)
static func evaluate(values: Dictionary) -> Dictionary:
 var mismatches: Array[String]=[]
 for key in KEYS:
  if not answer_correct(key,values.get(key,"")):mismatches.append(key)
 return {"correct":mismatches.is_empty(),"mismatches":mismatches}
