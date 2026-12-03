extends Control
# Checkpoints remain placeable. Markers never capture taps or drawing gestures.
var entry_dir := -1
var checkpoint := ""
var lane := 0
var badge_style: StyleBoxFlat
func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 if not checkpoint.is_empty():
  badge_style=StyleBoxFlat.new(); badge_style.bg_color=Color("fffcf4"); badge_style.border_color=Color("91a99a")
  badge_style.set_border_width_all(1); badge_style.set_corner_radius_all(5)
  var badge=Label.new(); badge.text=checkpoint; badge.position=Vector2(2,-1)
  badge.size=Vector2(maxf(20,checkpoint.length()*9+6),22)
  badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  badge.add_theme_font_size_override("font_size",16)
  badge.add_theme_color_override("font_color",Color("28584d") if lane==0 else Color("326681"))
  badge.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(badge)
func _draw() -> void:
 if badge_style!=null: draw_style_box(badge_style,Rect2(2,0,maxf(20,checkpoint.length()*9+6),20))
 if entry_dir<0: return
 var travel=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][entry_dir]
 var extent=absf(travel.x)*size.x+absf(travel.y)*size.y
 var middle=size*0.5-travel*(extent*0.5-2)
 var side=travel.orthogonal()
 var blue=Color("327d9b")
 draw_line(middle-side*8,middle+side*8,blue,4,true)
 draw_colored_polygon(PackedVector2Array([middle+travel*7,middle-travel+side*4,middle-travel-side*4]),blue)
