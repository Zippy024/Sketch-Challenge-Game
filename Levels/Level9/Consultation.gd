extends RefCounted
const Hood=preload("res://Levels/Level6/HoodCompatibility.gd")
const ITEMS=["sk001","mf001","rh003","es0002","wh0001","lh0001","dw0001","io0001"]

static func title(language:String) -> String:
	return {"en":"Kitchen Consultation","mm":"မီးဖိုချောင်အတွက် ညှိနှိုင်းခြင်း","jp":"キッチンのご相談"}.get(language,"Kitchen Consultation")

static func island() -> Dictionary:
	var values:=preload("res://Levels/Level6/Mission.gd").defaults()
	values.merge({"consultation":true,"dishwasher":1,"layout":4,"details":6,"plan":4,"depth":1,"a":26,"a_mm":2580,"b":0,"upper":0,"width":0},true)
	return values

static func passed(state:Dictionary) -> bool:
	return state.get("items",[])==ITEMS and state.get("hood",false) and Hood.allowed(island(),ITEMS[2])
