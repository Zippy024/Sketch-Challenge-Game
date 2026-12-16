extends RefCounted
# Training rule from the supplied front-open/stockers reference explanation.
# Width alone does not determine a floor unit: the opening system does.
const FRONT_OPEN="front_open"
const PULL_OUT="pull_out"
static func required_floor(request:Dictionary) -> int:
 if not bool(request.get("install",false)):return -1
 match str(request.get("opening","")):
  FRONT_OPEN:return 1
  PULL_OUT:return 0
 return -1
static func matches(request:Dictionary,selected_floor:int) -> bool:
 var required:int=required_floor(request)
 return required<0 or selected_floor==required
