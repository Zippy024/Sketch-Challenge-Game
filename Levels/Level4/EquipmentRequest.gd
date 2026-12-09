extends RefCounted
# Fixed customer brief, independent of the player's current choices.
const CHOICES: Array[String] = ["sk002","wp001","rh002","gs0002","mb0001","round0001","dw0001","dg0001"]

static func variant(category: int) -> int:
 var catalog = preload("res://Levels/Level4/EquipmentCatalog.gd")
 for i in range(catalog.CATEGORIES[category].options.size()):
  if catalog.CATEGORIES[category].options[i][0] == CHOICES[category]: return i
 return 0

static func evaluate(selected: Array) -> Dictionary:
 var mismatches: Array[int] = []
 for category in range(CHOICES.size()):
  if category >= selected.size() or str(selected[category]) != CHOICES[category]:
   mismatches.append(category)
 return {"correct":mismatches.is_empty(),"matched":CHOICES.size()-mismatches.size(),"mismatches":mismatches}
