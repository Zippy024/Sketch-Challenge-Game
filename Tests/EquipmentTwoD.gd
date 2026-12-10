extends Node
const Progress=preload("res://GameProgress.gd")
class Preview:
	extends "res://Levels/Level4/Level4.gd"
	func _ready() -> void:
		_editor_preview=true;theme=UI.make_theme();_build()
func _ready() -> void:call_deferred("run")
func run() -> void:
	Progress._loaded=true
	var game:=Preview.new();add_child(game)
	await get_tree().process_frame
	game._voice.stop();game._on_voice_finished()
	assert(game._view_mode=="2d" and game._technical_plan.visible)
	assert(not is_instance_valid(game._review_model))
	assert(game.find_children("*","SubViewport",true,false).is_empty())
	game.find_child("RenderedElevation",true,false).pressed.emit()
	assert(game._technical_controls.visible and game._review_model.visible)
	game.find_child("TechnicalDrawing",true,false).pressed.emit()
	assert(game._technical_plan.visible and not game._review_model.visible)
	assert(game._technical_plan.module_widths==[.750,.750,1.050])
	assert(game._technical_plan.dishwasher_column==-1)
	game._go_step(0);game._select("sk002")
	assert(game._technical_plan.choices[0]=="sk002" and game._technical_plan.visible)
	for side in range(4):
		game._elevation_side=side;game._update_elevation_controls()
		assert(game._technical_plan.elevation_side==side)
		await get_tree().process_frame
	game._build()
	assert(game._technical_plan.visible and game._technical_mode)
	game.find_child("KitchenView3D",true,false).pressed.emit()
	assert(is_equal_approx(game._review_model.yaw,0.04))
	assert(is_equal_approx(game._review_model.pitch,0.12))
	assert(not game._technical_plan.visible and not game._technical_controls.visible and game._review_model.visible)
	game.find_child("KitchenView2D",true,false).pressed.emit()
	assert(game._technical_plan.visible)
	game.find_child("RenderedElevation",true,false).pressed.emit()
	assert(not game._technical_plan.visible and game._review_model.visible)
	print("EQUIPMENT_TWO_D_OK: rendered and technical drawings, 750/750/1050 modules, drawers without a fictitious dishwasher, four elevations, selection and rebuild; no save writes")
	get_tree().quit()
