extends RefCounted
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
static func allowed(values:Dictionary,id:String) -> bool:
 return not Geometry.product_mount(Geometry.describe(values),id).is_empty()
static func reason(values:Dictionary,id:String) -> String:
 if allowed(values,id):return ""
 var mount:String=Geometry.describe(values).hood_mount
 if mount=="side":return "Side-wall hood required. No matching side-wall product in this catalog."
 if mount=="ceiling":return "Ceiling-mounted hood required."
 if mount=="none":return "This layout does not include a hood."
 return "Rear-wall hood required."
