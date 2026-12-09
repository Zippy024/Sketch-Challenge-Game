extends Control
# Resample a thumbnail once at its display resolution instead of stretching
# fine cabinet edges through multiple texture filters. Full view uses the source.
var texture: Texture2D
var _thumbnail: ImageTexture
func _ready() -> void:
 resized.connect(_render)
 _render.call_deferred()
func _render() -> void:
 if texture==null or size.x<1 or size.y<1:return
 var source:=texture.get_image()
 if source==null or source.is_empty():return
 if source.is_compressed():source.decompress()
 var aspect: float=size.x/size.y
 var region:=Rect2i(0,0,source.get_width(),source.get_height())
 if float(source.get_width())/source.get_height()>aspect:
  region.size.x=roundi(source.get_height()*aspect);region.position.x=(source.get_width()-region.size.x)/2
 else:
  region.size.y=roundi(source.get_width()/aspect);region.position.y=(source.get_height()-region.size.y)/2
 var cropped:=source.get_region(region)
 var factor: Vector2=get_viewport_transform().get_scale().abs()
 cropped.resize(maxi(1,roundi(size.x*factor.x)),maxi(1,roundi(size.y*factor.y)),Image.INTERPOLATE_LANCZOS)
 _thumbnail=ImageTexture.create_from_image(cropped);queue_redraw()
func _draw() -> void:
 if _thumbnail!=null:draw_texture_rect(_thumbnail,Rect2(Vector2.ZERO,size),false)
