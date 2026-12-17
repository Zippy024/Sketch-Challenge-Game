extends RefCounted
const Appliance=preload("res://Levels/Level6/DishwasherRules.gd")
const Hood=preload("res://Levels/Level6/HoodCompatibility.gd")
const ITEMS=["sk001","mf001","rh003","es0002","wh0001","lh0001","dw0001","io0001"]

static func title(language:String) -> String:
	return {"en":"Kitchen Consultation","mm":"မီးဖိုချောင်အတွက် ညှိနှိုင်းခြင်း","jp":"キッチンのご相談"}.get(language,"Kitchen Consultation")

static func island() -> Dictionary:
	var values:=preload("res://Levels/Level6/Mission.gd").defaults()
	values.merge({"consultation":true,"layout":4,"details":6,"plan":4,"depth":1,"a":26,"a_mm":2580,"b":0,"upper":0,"width":0},true)
	return values

static func compatible(floor_unit:int,opening:int) -> bool:
	if floor_unit not in [0,1] or opening not in [0,1]:return false
	var system=Appliance.PULL_OUT if opening==0 else Appliance.FRONT_OPEN
	return Appliance.matches({"install":true,"opening":system,"width_mm":450},floor_unit)

static func passed(state:Dictionary) -> bool:
	return state.get("items",[])==ITEMS and state.get("hood",false) and Hood.allowed(island(),ITEMS[2]) and state.get("confirmed",false) and state.get("floor",-1)==0 and compatible(0,state.get("opening",-1))
