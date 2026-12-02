extends TextureRect
func _init() -> void:
	texture=preload("res://customer_portrait.png")
	custom_minimum_size=Vector2(148,148)
	size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode=TextureRect.STRETCH_SCALE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var frame:=ShaderMaterial.new()
	frame.shader=preload("res://UIAssets/portrait-frame.gdshader")
	material=frame
