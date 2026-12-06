extends Control
const Art = preload("res://scripts/game_art.gd")
var decorations: Array=[]
var restored := 0
var owned := 1
var preview := false
func _ready() -> void:
 custom_minimum_size=Vector2(0,240)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
 var w = size.x
 draw_style_box(_style(Color("d4dfca")),Rect2(0,4,w,236))
 draw_style_box(_style(Color("e6eadb")),Rect2(0,0,w,240))
 draw_circle(Vector2(w-46,43),30,Color("f5cd7e",0.18))
 draw_circle(Vector2(w-46,43),22,Color("f5cd7e"))
 for cloud in [Vector2(50,43),Vector2(w/2,30)]:
  draw_circle(cloud,12,Color("faf6e7")); draw_circle(cloud+Vector2(15,-4),16,Color("faf6e7")); draw_circle(cloud+Vector2(30,0),11,Color("faf6e7"))
 draw_rect(Rect2(0,172,w,68),Color("b8ceba"))
 draw_line(Vector2(0,213),Vector2(w,213),Color("eee4ce"),25)
 var count=mini(5,Progress.districts.size())
 var first=clampi(int(restored/20)-2,0,maxi(0,Progress.districts.size()-count))
 var slot=(w-24)/count
 var building_width=slot-8
 for i in range(count):
  var district=first+i
  var x=12+i*slot
  var repaired=restored>district*20
  var tint=Color.WHITE if repaired else Color(0.60,0.69,0.63,0.88)
  var art=Art.building(district)
  var scale=minf((building_width+16)/art.get_width(),116.0/art.get_height())
  var dimensions=art.get_size()*scale
  var position=Vector2(x+building_width*0.5-dimensions.x*0.5,197-dimensions.y-i%2*10)
  draw_texture_rect(Art.texture("grass"),Rect2(x-8,173,building_width+16,40),false)
  draw_texture_rect(art,Rect2(position,dimensions),false,tint)
  if repaired:
   for star in range(mini(5,maxi(0,restored-district*20)/4)):
    draw_circle(Vector2(x+5+star*(building_width-10)/5,203),2,Color("faf1d9"))
 for index in range(9):
  var id="%d_%d"%[index/3,index%3]
  if not id in decorations and not (preview and index==2): continue
  var x=22+index*maxf(30,(w-42)/9)
  if index in [0,1,2,6,8]:
   draw_rect(Rect2(x-7,201,14,12),Color("bd7958"))
   draw_line(Vector2(x,203),Vector2(x,181),Color("517961"),3)
   draw_circle(Vector2(x,179),8,Color("e9a078") if index%2==0 else Color("f5d78f"))
  elif index==3:
   draw_rect(Rect2(x-20,196,40,8),Color("a97555"))
   draw_line(Vector2(x-15,204),Vector2(x-15,216),Color("517961"),3)
   draw_line(Vector2(x+15,204),Vector2(x+15,216),Color("517961"),3)
  elif index==4:
   draw_line(Vector2(20,45),Vector2(w-20,65),Color("517961"),2)
   for i in range(9): draw_circle(Vector2(26+i*(w-52)/8,46+i*2),4,Color("f9d893"))
  elif index==5:
   draw_line(Vector2(x,211),Vector2(x,160),Color("517961"),4)
   draw_rect(Rect2(x-22,162,44,24),Color("f5cd7e"))
  elif index==7:
   draw_circle(Vector2(w/2,97),13,Color("fff0c7"))
   draw_line(Vector2(w/2,97),Vector2(w/2,88),Color("517961"),2)
   draw_line(Vector2(w/2,97),Vector2(w/2+6,97),Color("517961"),2)
func _style(color: Color) -> StyleBoxFlat:
 var s=StyleBoxFlat.new()
 s.bg_color=color
 s.set_corner_radius_all(22)
 return s
