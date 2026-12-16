extends RefCounted
# Observed on Panasonic S-CLASS / sales period 2025-02, 2026-12-15.
# UI-derived compatibility, not a copy of the manufacturer's calculation engine.
const A_MM=[2250,2400,2550,2700,1650,1800,1950,2100,2600,2423,2573,2723,2446,2596,2746,1200,1350,1500,1523,1673,1823,1843,1546,1696,1846,1820,0]
const B_MM=[0,1800,2400,1650,1200,1350,1500]
const DEPTH_MM=[650,750,933]
const UPPER_MM=[0,500,600,700]
const COUNTER_MM=[800,850,900]
static func choices(key:String,values:Dictionary) -> Array:
 var layout:int=int(values.get("layout",0));var detail:int=int(values.get("details",1));var low:bool=int(values.get("floor",0))==1
 var tier:int=int(values.get("plan",0)) if layout==0 else 0
 match key:
  "floor":return [0] if layout==1 or detail==8 or tier in [1,2] else [0,1]
  "width":return [2] if tier==1 else ([0,1] if tier==2 or layout==1 else [0,1,2])
  "depth":return [2] if detail==8 else ([0] if layout in [0,1] or (layout==3 and detail==10) else [1,2])
  "counter":return [1,2] if low or detail==8 else [0,1,2]
  "upper":return [1,2,3] if (layout==0 and detail in [0,1,5]) or layout in [1,3] or (layout==2 and detail==7) else [0]
  "dishwasher":return [1] if detail in [5,8] else ([0] if low else [0,1])
  "a":
   var mm:Array=[]
   if layout==0:
    if tier==1:mm=[2400,2550]
    elif tier==2:mm=[2100,2250,2400,2550,2600,2700]
    else:mm=[1950,2100,2250,2400,2550,2700] if low else [1650,1800,1950,2100,2250,2400,2550,2600,2700]
   elif layout==1:mm=[1800,1950,2100,2250,2400,2550]
   elif layout==2:mm=[2423,2573,2723]
   elif layout==4:mm=[2446,2596,2746]
   elif detail==10:mm=[1820] if low else [1200,1350,1500,1650,1800]
   elif detail==9:mm=[1843] if low else [1523,1673,1823]
   else:mm=[1846] if low else [1546,1696,1846]
   var ids:Array=mm.map(func(n):return A_MM.find(n))
   if layout==1 or (layout==0 and int(values.get("plan",3)) in [0,1,2]):ids.append(26)
   return ids
  "b":
   if layout==1:return [3,1]
   if layout==3:return [1] if low else [4,5,6,3,1]
   return [0]
 return []
static func unit_name(values:Dictionary) -> String:
 return "Low Type Stocker" if int(values.get("floor",0))==1 else "Door Pattern Stocker"
static func legal(key:String,value:int,values:Dictionary) -> bool:
 var allowed:Array=choices(key,values)
 return allowed.is_empty() or value in allowed

static func custom_a_range(values:Dictionary) -> Vector2i:
 if int(values.get("layout",0))==1:return Vector2i(1800,2690)
 match int(values.get("plan",0)):
  1:return Vector2i(2400,2690)
  2:return Vector2i(2100,2840)
 return Vector2i(1650,2840)

static func custom_a_valid(values:Dictionary) -> bool:
 if int(values.get("a",-1))!=26:return true
 var limits:=custom_a_range(values)
 var mm:int=int(values.get("a_mm",0))
 return mm>=limits.x and mm<=limits.y and mm%10==0
