extends Control
const Tracks = preload("res://scripts/route_tracks.gd")
# Checkpoints remain placeable. Markers never capture taps or drawing gestures.
var exit_dir := -1
var entry_dir := -1
var checkpoint := ""
var lane := 0
var badge_style: StyleBoxFlat
var badge: Label
var badge_rect := Rect2()
func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 if not checkpoint.is_empty():
  badge_style=StyleBoxFlat.new(); badge_style.bg_color=Color("fffcf4"); badge_style.border_color=Color("91a99a")
  badge_style.set_border_width_all(1); badge_style.set_corner_radius_all(5)
  badge=Label.new(); badge.text=checkpoint
  badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  badge.add_theme_color_override("font_color",Tracks.dark(lane))
  badge.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(badge)
 resized.connect(layout_marker); layout_marker()
func layout_marker() -> void:
 if badge!=null:
  var font=clampi(int(size.x*0.29),10,16)
  badge.add_theme_font_size_override("font_size",font)
  badge_rect=Rect2(2,0,minf(size.x-4,maxf(20,checkpoint.length()*font*0.6+6)),font+4)
  badge.position=badge_rect.position-Vector2(0,1); badge.size=badge_rect.size
 queue_redraw()
func _draw() -> void:
 if badge_style!=null: draw_style_box(badge_style,badge_rect)
 var scale=clampf(size.x/50,0.65,1.5)
 if exit_dir>=0:
  var direction=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][exit_dir]
  var span=absf(direction.x)*size.x+absf(direction.y)*size.y
  var outlet=size*0.5+direction*(span*0.5-3)
  draw_line(outlet-direction.orthogonal()*5*scale,outlet+direction.orthogonal()*5*scale,Tracks.dark(lane),3*scale,true)
 if entry_dir<0: return
 var travel=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][entry_dir]
 var extent=absf(travel.x)*size.x+absf(travel.y)*size.y
 var middle=size*0.5-travel*(extent*0.5-2)
 var side=travel.orthogonal()
 var blue=Color("327d9b")
 draw_line(middle-side*8*scale,middle+side*8*scale,blue,4*scale,true)
 draw_colored_polygon(PackedVector2Array([middle+travel*7*scale,middle-travel+side*4*scale,middle-travel-side*4*scale]),blue)
