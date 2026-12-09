extends RefCounted
# The drawing symbols follow the user's example, not a universal drafting standard.
static func requested_spec() -> Dictionary:
 return {"id":"match","middle_symbol":"v"}
static func candidates(seed_value: int) -> Array[Dictionary]:
 var values: Array[Dictionary]=[{"id":"plain_drawer","middle_symbol":"diagonal"},{"id":"middle_drawers","middle_symbol":"drawers"},requested_spec()]
 var rng:=RandomNumberGenerator.new();rng.seed=seed_value
 for i in range(values.size()-1,0,-1):
  var j: int=rng.randi_range(0,i)
  var option: Dictionary=values[i];values[i]=values[j];values[j]=option
 return values
# Change every card's position from the last saved visit, including the correct answer.
static func next_visit_seed(previous_seed: int) -> int:
 var previous: Array[Dictionary]=candidates(previous_seed)
 var rng:=RandomNumberGenerator.new();rng.randomize()
 while true:
  var next_seed: int=rng.randi_range(1,1000000)
  var next: Array[Dictionary]=candidates(next_seed)
  var all_moved: bool=true
  for i in range(previous.size()):
   if previous[i].id==next[i].id:all_moved=false;break
  if all_moved:return next_seed
 return previous_seed
static func drawing_correct(choice: String) -> bool:return choice=="match"
static func differences(option: Dictionary) -> Array[String]:
 var result: Array[String]=[]
 if option.get("middle_symbol")!="v":result.append("middle_symbol")
 return result
