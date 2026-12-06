extends RefCounted
# Curated, locally bundled Kenney CC0 art. No network is needed at runtime.
const ROOT = "res://assets/kenney/"
static var textures: Dictionary = {}
static func texture(name: String) -> Texture2D:
 if not textures.has(name): textures[name]=load(ROOT+name+".png")
 return textures[name]
static func building(index: int) -> Texture2D:
 return texture("building-%d"%posmod(index,10))
static func sprite(name: String, dimensions: Vector2=Vector2(80,80)) -> TextureRect:
 var view=TextureRect.new(); view.texture=texture(name)
 view.custom_minimum_size=dimensions
 view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 view.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return view
