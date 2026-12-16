extends Node
# In-memory editor preview only: never loads, resets or writes player save files.
const Progress = preload("res://GameProgress.gd")
const Catalog = preload("res://Levels/Level4/EquipmentCatalog.gd")
const Level = preload("res://Levels/Level4/Level4.gd")

class PreviewLevel:
 extends "res://Levels/Level4/Level4.gd"
 func _ready() -> void:
  _editor_preview = true
  _view_mode="3d"
  theme = UI.make_theme()
  _build()

func _ready() -> void:
 call_deferred("_run")

func _run() -> void:
 Progress._loaded = true
 var game := PreviewLevel.new()
 get_tree().root.add_child(game)
 await get_tree().process_frame
 assert(not game._speech_ready and game.find_child("EquipmentOption_sk001",true,false).disabled)
 game._select("sk001")
 assert(game.selections[0].is_empty())
 game._voice.seek(game._voice.stream.get_length()-0.05)
 await game._voice.finished
 await get_tree().process_frame
 assert(game._speech_ready and not game.find_child("EquipmentOption_sk001",true,false).disabled)
 var sidebar: Control = game.find_child("EquipmentSidebar",true,false)
 assert(sidebar.get_parent().name == "EquipmentWorkspace")
 assert(game.find_child("EquipmentLayout",true,false).get_theme_constant("separation")==14)
 assert(game.find_child("ReferencePlanHeading",true,false).text=="Customer Request Form")
 assert(game.find_child("Stage4WorkspaceHeading",true,false).has_meta("heading_decoration"))
 assert(game.find_child("EquipmentReferenceCard",true,false).get_theme_stylebox("panel").content_margin_top==4)
 assert(game.find_child("EquipmentAnswerCard",true,false).get_theme_stylebox("panel").content_margin_left==8)
 assert(game.find_child("EquipmentKitchenReview",true,false) != null)
 assert(not game.find_child("EquipmentSave",true,false).disabled)
 var request_texture: Texture2D = game.find_child("EquipmentReferencePlan",true,false).texture
 assert(request_texture.resource_path == Catalog.request_texture(Progress.get_language()).resource_path)
 game._open_reference()
 await get_tree().process_frame
 var request_overlay = game.find_child("Stage4RequestOverlay",true,false)
 assert(request_overlay != null and request_overlay.viewer.texture == request_texture)
 request_overlay.viewer.zoom_by(1.25)
 assert(request_overlay.viewer.zoom > 1.0)
 request_overlay.queue_free()
 await get_tree().process_frame
 game._go_step(0)
 game._select("sk001")
 game._go_step(1)
 game._select(Catalog.CATEGORIES[1].options[0][0])
 game._go_step(0)
 assert(game.find_child("EquipmentOption_sk001",true,false).get_meta("selected"))
 game._select(Catalog.CATEGORIES[0].options[1][0])
 assert(not game.find_child("EquipmentOption_sk001",true,false).get_meta("selected"))
 assert(game.find_children("EquipmentSelectedCheck","TextureRect",true,false).is_empty())
 var chosen=game.find_child("EquipmentOption_"+Catalog.CATEGORIES[0].options[1][0],true,false)
 assert(chosen.get_meta("selected") and chosen.get_theme_stylebox("normal").bg_color==Color("daf7ed"))
 # Any category is available before the others have been answered.
 for category in [7,3,0,6,2,5,1,4]:
  game._go_step(category)
  var id: String = Catalog.CATEGORIES[category].options[2][0]
  game._select(id)
  assert(game.step == category)
  assert(game.selections[category] == id)
  var part: int = Catalog.PART_INDICES[category]
  assert(game._review_model._groups[part].get_meta("equipment_id") == id)
 assert(not game.find_child("EquipmentSave",true,false).disabled)
 game._go_step(5)
 var last_handle: Button = game.find_child("EquipmentOption_th0002",true,false)
 assert(last_handle != null)
 last_handle.pressed.emit()
 assert(game.selections[5] == "th0002")
 assert(game._review_model._groups[1].find_children("HandleKnob","MeshInstance3D",true,false).is_empty())
 game._go_step(3)
 assert(game.find_children("EquipmentOption_*","Button",true,false).size() == 8)
 game.find_child("EquipmentOption_gs0004",true,false).pressed.emit()
 assert(game.selections[3] == "gs0004")
 assert(game._review_model._groups[6].get_meta("burner_count") == 3)
 game.find_child("EquipmentOption_es0001",true,false).pressed.emit()
 assert(game._review_model._groups[6].get_meta("burner_count") == 2)
 game._go_step(7)
 assert(game.find_children("EquipmentOption_*","Button",true,false).size() == 16)
 game.find_child("EquipmentOption_gw0001",true,false).pressed.emit()
 assert(game.selections[7] == "gw0001")
 for entry in game._review_model._materials[7]:
  assert(entry.material is ShaderMaterial)
  assert(is_equal_approx(entry.material.get_shader_parameter("roughness"),0.18))
 game._go_step(4)
 assert(game.find_children("EquipmentOption_*","Button",true,false).size() == 7)
 game.find_child("EquipmentOption_ss0001",true,false).pressed.emit()
 for entry in game._review_model._materials[0]:
  assert(is_equal_approx(entry.material.get_shader_parameter("metallic"),0.65))
 game._go_step(6)
 assert(game.find_children("EquipmentOption_*","Button",true,false).size() == 5)
 game.find_child("EquipmentOption_gs0001",true,false).pressed.emit()
 for entry in game._review_model._materials[3]:
  assert(entry.material.get_shader_parameter("use_source"))
  assert(not entry.material.get_shader_parameter("wood"))
 var kitchen: Control = game._review_model
 assert(kitchen.find_children("RoomCutawayWall","MeshInstance3D",true,false).is_empty())
 assert(kitchen.find_children("RoomOutlineEdge*","MeshInstance3D",true,false).size()==12)
 kitchen.apply_view_state({"flat_view":false,"yaw":-0.65,"pitch":0.48,"zoom":1.95,"pan":Vector2(0.18,-0.12)})
 game._go_step(0)
 game._select("sk002")
 assert(is_equal_approx(game._review_model.yaw,-0.65) and is_equal_approx(game._review_model.pitch,0.48))
 assert(is_equal_approx(game._review_model.zoom,1.95) and game._review_model._pan_offset==Vector2(0.18,-0.12))
 assert(game.find_child("Kitchen3DSpinner",true,false).visible)
 kitchen = game._review_model
 sidebar.set_open(false,false)
 await get_tree().process_frame
 await get_tree().process_frame
 assert(not sidebar._reveal.visible)
 assert(game._review_model == kitchen)
 sidebar.set_open(true,false)
 await get_tree().process_frame
 await get_tree().process_frame
 assert(sidebar._reveal.visible and game._review_model == kitchen)
 var request = preload("res://Levels/Level4/EquipmentRequest.gd")
 assert(not game.find_child("Stage4RequestOverlay",true,false))
 game._open_reference()
 request_overlay = game.find_child("Stage4RequestOverlay",true,false)
 assert(not request_overlay.viewer.show_boundary)
 request_overlay.queue_free()
 await get_tree().process_frame
 var before_finish := game.selections.duplicate()
 game._finish()
 assert(not game._preview_completed and not game._last_result.correct)
 assert(game.selections == before_finish)
 assert(game._customer_question.visible and not game._feedback_scroll.visible)
 assert(game._finish_button.text==game.UI.answer_caption() and game._blink==null)
 assert(game._review_model._error_meshes.is_empty())
 game._voice.stop();await game._on_voice_finished()
 for category in range(Catalog.COUNT):
  game._go_step(category)
  game._select(request.CHOICES[category])
 game._finish()
 assert(game._preview_completed and game._last_result.correct and game._last_result.matched==8)
 assert(game.find_child("Stage4CompleteOverlay",true,false)==null)
 game._voice.stop();game._on_voice_finished()
 await get_tree().create_timer(2.0).timeout
 var complete_popup=game.find_child("Stage4CompleteOverlay",true,false)
 assert(complete_popup!=null and complete_popup.find_child("CompletionNext",true,false)!=null)
 for category in range(Catalog.COUNT):
  var changed: Array[String] = request.CHOICES.duplicate()
  changed[category] = Catalog.CATEGORIES[category].options[(request.variant(category)+1)%Catalog.CATEGORIES[category].options.size()][0]
  var result: Dictionary = request.evaluate(changed)
  assert(not result.correct and result.matched == 7 and result.mismatches == [category])
 print("EQUIPMENT_WORKSPACE_OK: live 3D, independent categories, collapse/expand and Finish; no save writes")
 game.queue_free()
 get_tree().quit()
