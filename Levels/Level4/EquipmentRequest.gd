extends RefCounted
# Fixed customer brief, independent of the player's current choices.
const CHOICES: Array[String] = ["sk004","mf002","rh004","es0004","my0001","lh0002","lw0001","bg0001"]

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
