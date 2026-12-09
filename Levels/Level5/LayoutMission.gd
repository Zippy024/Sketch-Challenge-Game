extends RefCounted
# Supplied floor plan: kitchen run = 1040 + 1510 = 2550 mm.
const PLAN_SEGMENTS=[1040,1510]
const TARGET_LENGTH=PLAN_SEGMENTS[0]+PLAN_SEGMENTS[1]
static func requested_spec() -> Dictionary:
 return {"id":"layout_match","type":"I","length":TARGET_LENGTH,"depth":652,"return_length":1800,"mirrored":false,"hood_mount":"wall","half_wall":true}
static func candidates(seed_value: int) -> Array[Dictionary]:
 var values: Array[Dictionary]=[requested_spec()]
 var changes: Array[Dictionary]=[
  {"id":"layout_2250","length":2250},
  {"id":"layout_2400","length":2500},
  {"id":"layout_2700","length":2500,"hood_mount":"ceiling"},
  {"id":"layout_2250_open","length":2250,"half_wall":false},
  {"id":"layout_l","type":"L"},
  {"id":"layout_ii","type":"II"},
  {"id":"layout_ceiling_hood","hood_mount":"ceiling"}]
 for change in changes:
  var option:=requested_spec();option.merge(change,true);values.append(option)
 var rng:=RandomNumberGenerator.new();rng.seed=seed_value
 for i in range(values.size()-1,0,-1):
  var j: int=rng.randi_range(0,i);var option: Dictionary=values[i];values[i]=values[j];values[j]=option
 return values
static func correct(choice: String) -> bool:return choice=="layout_match"
