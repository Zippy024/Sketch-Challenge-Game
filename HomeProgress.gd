extends Control

const UI = preload("res://KitchenUI.gd")
const Progress = preload("res://GameProgress.gd")
const Rating = preload("res://StageRating.gd")
const INK = Color("08235a")

func _ready() -> void:
	name = "HomeStageProgress"
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var pill := HBoxContainer.new()
	pill.name = "HomeProgressCombinedPill"
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_theme_constant_override("separation", 0)
	add_child(pill)
	pill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var total := 0
	for stage in Progress.available_stage_ids():
		total += int(Rating.best(stage).get("stars",0))

	var stars := _group(pill, "HomeBestStars")
	stars.set_meta("stars", total)
	var icon := TextureRect.new()
	icon.name = "ProgressIcon"
	icon.texture = UI.icon("star",96)
	icon.modulate = Color("ffb400")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(34,34)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stars.add_child(icon)
	var star_caption: String = {"en":"%d / %d stars","mm":"ကြယ် %d / %d","jp":"スター %d / %d"}.get(Progress.get_language(), "%d / %d stars") % [total, Rating.TARGET_SECONDS.size() * 3]
	_caption(stars, "ProgressCaption", star_caption, 24, true)

	var divider := ColorRect.new()
	divider.name = "HomeProgressDivider"
	divider.color = Color("175dbb")
	divider.custom_minimum_size = Vector2(2,31)
	divider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(divider)

	var last_played := _group(pill, "HomeLastPlayed")
	var stage := Progress.last_played() if Progress.has_session() else 0
	last_played.set_meta("stage", stage)
	var font_size := 17 if Progress.get_language() == "mm" else 20
	_caption(last_played, "ProgressCaption", "Last played:", font_size, false)
	_caption(last_played, "ProgressValue", UI.text("Stage %d") % Progress.display_number(stage) if stage > 0 else "Not started", font_size, true)

func _group(pill: HBoxContainer, group_name: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = group_name
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	pill.add_child(row)
	return row

func _caption(row: HBoxContainer, node_name: String, message: String, font_size: int, bold: bool) -> void:
	var caption := UI.inline_label(message, font_size, bold)
	caption.name = node_name
	caption.add_theme_color_override("font_color", INK)
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(caption)
