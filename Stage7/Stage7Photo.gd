extends Control
# Fit the entire source image; never crop kitchen features to fill a thumbnail.
var texture: Texture2D
var display_rect: Rect2
var _thumbnail: ImageTexture
func _ready() -> void:
 resized.connect(_render)
 _render.call_deferred()
func _render() -> void:
 if texture==null or size.x<1 or size.y<1:return
 var source:=texture.get_image()
 if source==null or source.is_empty():return
 if source.is_compressed():source.decompress()
 var scale_factor: float=minf(size.x/source.get_width(),size.y/source.get_height())
 var fitted:=Vector2(source.get_width(),source.get_height())*scale_factor
 display_rect=Rect2((size-fitted)*.5,fitted)
 var factor: Vector2=get_viewport_transform().get_scale().abs()
 source.resize(maxi(1,roundi(fitted.x*factor.x)),maxi(1,roundi(fitted.y*factor.y)),Image.INTERPOLATE_LANCZOS)
 _thumbnail=ImageTexture.create_from_image(source);queue_redraw()
func _draw() -> void:
 if _thumbnail!=null:draw_texture_rect(_thumbnail,display_rect,false)
