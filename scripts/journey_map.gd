extends Control
const Art = preload("res://scripts/game_art.gd")
const Icons = preload("res://scripts/ui_icons.gd")
signal stage_selected(id: int)
signal gate_selected(area: int)
const HEIGHT = 1740.0
const GAP = 76.0
var district := 0
var district_count := 15
var current := 1
var completed: Array = []
var records: Dictionary = {}
var arrival_from := -1
var reduced_motion := false
var elapsed := 0.0
var stage_nodes: Dictionary = {}
var star_strips: Array = []
var gate: Button
func point(index: float) -> Vector2:
 return Vector2(size.x*0.5+sin(index*PI/3.0)*maxf(0,size.x*0.5-54),HEIGHT-100-index*GAP)
func _ready() -> void:
 custom_minimum_size=Vector2(0,HEIGHT)
 mouse_filter=Control.MOUSE_FILTER_PASS
 clip_contents=true
 for i in range(20):
  var id=district*20+i+1
  var done=id in completed
  var active=id==current and not done
  var b=Button.new(); b.text=str(id); b.size=Vector2(64,64)
  b.mouse_filter=Control.MOUSE_FILTER_PASS
  b.add_theme_font_size_override("font_size",20)
  b.disabled=id>current
  b.tooltip_text="Repair %d · %s"%[id,"Restored" if done else "Your next stop" if active else "Keep repairing to reach this stop"]
  for state in ["normal","disabled","hover","pressed"]:
   var tile=StyleBoxTexture.new()
   tile.texture=Art.texture("node-green" if done else "node-yellow" if active else "node-grey")
   tile.modulate_color=Color(1.08,1.08,1.08) if state=="hover" else Color(0.9,0.9,0.9) if state=="pressed" else Color.WHITE
   tile.set_content_margin_all(6)
   b.add_theme_stylebox_override(state,tile)
  b.add_theme_color_override("font_color",Color("173e35")); b.add_theme_color_override("font_disabled_color",Color("52665e"))
  b.pressed.connect(func(): stage_selected.emit(id))
  add_child(b); stage_nodes[id]=b
  var stars=HBoxContainer.new(); stars.add_theme_constant_override("separation",2); stars.mouse_filter=Control.MOUSE_FILTER_IGNORE
  var earned=int(records.get(str(id),{}).get("stars",0))
  for n in range(3):
   var star=TextureRect.new(); star.texture=Icons.get_icon("star_filled" if n<earned else "star",Icons.GOLD if n<earned else Color("8da18e"))
   star.custom_minimum_size=Vector2(13,13); star.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; star.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; star.mouse_filter=Control.MOUSE_FILTER_IGNORE
   stars.add_child(star)
  stars.visible=done; add_child(stars); star_strips.append(stars)
 gate=Button.new(); gate.text="Next area" if district<district_count-1 else "Your town · Journey complete"
 gate.icon=Icons.get_icon("lock" if district<district_count-1 else "town"); gate.expand_icon=true; gate.add_theme_constant_override("icon_max_width",18)
 gate.custom_minimum_size=Vector2(0,48); gate.mouse_filter=Control.MOUSE_FILTER_PASS
 gate.clip_text=true; gate.add_theme_font_size_override("font_size",14)
 gate.pressed.connect(func(): gate_selected.emit(district+1))
 add_child(gate)
 resized.connect(layout)
 layout()
func layout() -> void:
 for i in range(stage_nodes.size()):
  stage_nodes[district*20+i+1].position=point(i)-Vector2(32,32)
  star_strips[i].position=point(i)+Vector2(-22,36)
 gate.position=Vector2(18,20); gate.size=Vector2(maxf(48,size.x-36),48)
 queue_redraw()
func _process(delta: float) -> void:
 if arrival_from<district*20+1 or reduced_motion or elapsed>=0.8: return
 elapsed+=delta; queue_redraw()
func _draw() -> void:
 var background=StyleBoxFlat.new(); background.bg_color=Color(["dce7cc","e5e3cb","d2e5cf","eadbdc","d5e8df","e7dfce","deddd0","d6e3dd","e9dfce","d0e5db","cfe3df","e4e8c8","d0e1eb","eadfc9","d6e7d7"][district % 15]); background.set_corner_radius_all(26)
 draw_style_box(background,Rect2(Vector2.ZERO,size))
 # Gentle meadows connect the workshops, with bundled art used as real landmarks.
 for i in range(10):
  var side=-1 if i%2==0 else 1
  var center=Vector2(size.x*0.5+side*size.x*0.39,150+i*153)
  draw_circle(center,62,Color("d2dfbd"))
 var road=PackedVector2Array()
 for i in range(191): road.append(point(float(i)/10.0))
 draw_polyline(road,Color("f4efd9"),44,true)
 draw_polyline(road,Color("c8b790"),34,true)
 var finished=clampi(completed.size()-district*20,0,20)
 if finished>1:
  var restored=PackedVector2Array()
  for i in range((finished-1)*10+1): restored.append(point(float(i)/10.0))
  draw_polyline(restored,Color("88af7c"),24,true)
 for i in range(5):
  var node=i*4+2
  var side=-1 if point(node).x>size.x*0.5 else 1
  var center=Vector2(size.x*0.5+side*(size.x*0.5-51),point(node).y)
  var tint=Color.WHITE if finished>node else Color(0.86,0.91,0.79,0.9)
  draw_texture_rect(Art.texture("grass"),Rect2(center-Vector2(52,-8),Vector2(104,54)),false)
  draw_texture_rect(Art.building(district+i),Rect2(center-Vector2(45,50),Vector2(90,90)),false,tint)
  var pond=Vector2(10 if side==1 else size.x-75,point(node).y-110)
  draw_texture_rect(Art.texture("pond" if i%2==0 else "bridge"),Rect2(pond,Vector2(65,40)),false)
 var active_index=current-district*20-1
 if active_index>=0 and active_index<20 and not current in completed:
  var center=point(active_index)
  draw_arc(center,39,0,TAU,40,Color("d7a343"),3,true)
 if arrival_from>=district*20+1 and active_index>=0 and active_index<20:
  var from=clampf(arrival_from-district*20-1,0,19)
  var fraction=1.0 if reduced_motion else minf(1.0,elapsed/0.8)
  var traveler=point(lerpf(from,float(active_index),fraction))
  draw_circle(traveler+Vector2(0,-44),8,Color("28584d"))
  draw_circle(traveler+Vector2(0,-44),3,Color("fff4d8"))
