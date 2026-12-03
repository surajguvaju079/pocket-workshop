extends Control
var district := 0
var fixed_object := false
var elapsed := 0.0
func _ready() -> void:
 custom_minimum_size=Vector2(0,150)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(delta: float) -> void:
 if Progress.data.settings.reduced_motion: return
 elapsed+=delta
 if elapsed<2: queue_redraw()
func _draw() -> void:
 var center=Vector2(size.x/2,76)
 draw_ellipse_shadow(center+Vector2(0,52))
 var c=Color("bc7954")
 if district==0:
  draw_line(center+Vector2(-46,0),center+Vector2(-46,50),c,9)
  if fixed_object: draw_line(center+Vector2(38,0),center+Vector2(38,50),c,9)
  else: draw_line(center+Vector2(55,32),center+Vector2(88,45),c,9)
  draw_rect(Rect2(center+Vector2(-55,-6),Vector2(104,14)),Color("eab57c"))
  draw_line(center+Vector2(-46,-2),center+Vector2(-46,-58),c,8)
  draw_line(center+Vector2(38,-2),center+Vector2(38,-58),c,8)
  draw_rect(Rect2(center+Vector2(-50,-57),Vector2(92,26)),Color("eab57c"))
 elif district==1:
  for offset in [-65,65]: draw_arc(center+Vector2(offset,19),32,0,TAU,40,Color("294e46"),5,true)
  var points=[Vector2(-65,19),Vector2(-28,-27),Vector2(7,19),Vector2(-65,19),Vector2(35,-27),Vector2(65,19),Vector2(35,-27),Vector2(-28,-27)]
  for i in range(points.size()-1): draw_line(center+points[i],center+points[i+1],Color("de8d67"),5,true)
  draw_line(center+Vector2(-36,-33),center+Vector2(-16,-33),c,6)
  draw_line(center+Vector2(35,-27),center+Vector2(31,-46),c,5)
  draw_line(center+Vector2(31,-46),center+Vector2(49,-46),c,5)
 elif district==3:
  var body=StyleBoxFlat.new(); body.bg_color=Color("bf8767"); body.set_corner_radius_all(12)
  draw_style_box(body,Rect2(center+Vector2(-68,-40),Vector2(136,92)))
  draw_circle(center+Vector2(-26,7),26,Color("31594e"))
  for i in range(5): draw_line(center+Vector2(-43,i*8-9),center+Vector2(-9,i*8-9),Color("8da58a"),2)
  draw_rect(Rect2(center+Vector2(14,-25),Vector2(39,20)),Color("f5d58c"))
  draw_circle(center+Vector2(25,20),9,Color("f5d58c")); draw_circle(center+Vector2(49,20),6,Color("e2b1c5"))
  draw_line(center+Vector2(42,-40),center+Vector2(65,-65),Color("31594e"),3)
 elif district==4:
  draw_ellipse_shadow(center+Vector2(0,32))
  draw_rect(Rect2(center+Vector2(-58,22),Vector2(116,16)),Color("a8c9be"))
  draw_line(center+Vector2(0,22),center+Vector2(0,-38),Color("648d81"),12)
  draw_arc(center+Vector2(0,-30),34,0,PI,24,Color("a8c9be"),8,true)
  for offset in [-25,25]:
   draw_line(center+Vector2(offset,-30),center+Vector2(offset,18),Color("8cbcc2"),3)
  draw_circle(center+Vector2(0,-45),9,Color("e2b1c5"))
 else:
  draw_line(center+Vector2(0,55),center+Vector2(0,-48),Color("31594e"),9)
  draw_line(center+Vector2(0,-48),center+Vector2(30,-48),Color("31594e"),7)
  draw_circle(center+Vector2(30,-32),19,Color("f7ce78"))
  draw_rect(Rect2(center+Vector2(-20,51),Vector2(40,9)),c)
 if fixed_object:
  for i in range(7):
   var angle=float(i)*TAU/7
   var p=center+Vector2(cos(angle)*125,sin(angle)*57)
   var radius=3+sin(elapsed*4+i)*1.5
   draw_line(p-Vector2(radius,0),p+Vector2(radius,0),Color("d7a74f"),2)
   draw_line(p-Vector2(0,radius),p+Vector2(0,radius),Color("d7a74f"),2)
func draw_ellipse_shadow(center: Vector2) -> void:
 var points=PackedVector2Array()
 for i in range(40): points.append(center+Vector2(cos(i*TAU/40)*100,sin(i*TAU/40)*8))
 draw_colored_polygon(points,Color("dedfd0"))
