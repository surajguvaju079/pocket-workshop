extends Control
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
 for i in range(3):
  var x = 18+i*(w-30)/3
  var y = 104-i%2*17
  var repaired = restored>i*20
  var color = Color("edb98d") if repaired else Color("a6b5aa")
  draw_rect(Rect2(x+4,y+5,94,88),Color("426653",0.12))
  draw_rect(Rect2(x,y,94,88),color)
  draw_colored_polygon(PackedVector2Array([Vector2(x-7,y),Vector2(x+47,y-39),Vector2(x+101,y)]),Color("ce795c") if repaired else Color("879b91"))
  draw_rect(Rect2(x+36,y+43,23,45),Color("28554d"))
  for offset in [12,65]:
   draw_rect(Rect2(x+offset,y+18,17,23),Color("fff0c7") if repaired else Color("c7d1c6"))
  if repaired:
   for b in range(mini(5,maxi(0,restored-i*20)/4)):
    draw_circle(Vector2(x+9+b*18,y+87),4,Color("faf1d9"))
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
