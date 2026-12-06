extends Control
# One permanently restored component per first-time campaign clear.
var district := 0
var completed_parts := 0
var animate_new_part := false
var visible_parts := 0.0
var elapsed := 0.0
var highlight_strength := 0.0
const GUIDE_COLOR = Color(0.43,0.51,0.45,0.38)
const NEW_PART_COLOR = Color("e7b63f")
var reduced_motion := false
var parts: Array = []

static func line_piece(name: String, a: Vector2, b: Vector2, color: String, width: float=8) -> Dictionary:
 return {"name":name,"shape":"line","a":a,"b":b,"color":Color(color),"width":width}
static func rect_piece(name: String, rect: Rect2, color: String) -> Dictionary:
 return {"name":name,"shape":"rect","rect":rect,"color":Color(color)}
static func arc_piece(name: String, center: Vector2, radius: float, start: float, end: float, color: String, width: float=5) -> Dictionary:
 return {"name":name,"shape":"arc","center":center,"radius":radius,"start":start,"end":end,"color":Color(color),"width":width}
static func disc_piece(name: String, center: Vector2, radius: float, color: String) -> Dictionary:
 return {"name":name,"shape":"disc","center":center,"radius":radius,"color":Color(color)}
static func build_parts(which: int) -> Array:
 var result: Array=[]
 match which:
  0:
   # Start with exactly half a leg; build supporting legs, seat, then the back.
   for leg in [Vector2(-43,50),Vector2(40,50),Vector2(-27,36),Vector2(24,36)]:
    var top=Vector2(leg.x,0)
    var middle=leg.lerp(top,0.5)
    var side=["Front left","Front right","Back left","Back right"][int(result.size()/2)]
    result.append(line_piece(side+" leg · lower half",leg,middle,"bc7954",8))
    result.append(line_piece(side+" leg · upper half",middle,top,"bc7954",8))
   for i in range(4): result.append(rect_piece("Seat · board %d"%(i+1),Rect2(-55+i*28,-6,28,14),"eab57c"))
   for x in [-43,40]:
    result.append(line_piece("Back support · lower half",Vector2(x,-4),Vector2(x,-31),"bc7954",7))
    result.append(line_piece("Back support · upper half",Vector2(x,-31),Vector2(x,-58),"bc7954",7))
   for i in range(4): result.append(rect_piece("Backrest · slat %d"%(i+1),Rect2(-47,-58+i*10,91,7),"eab57c"))
  1:
   for x in [-65,65]:
    for i in range(4): result.append(arc_piece("Wheel · section %d"%(i+1),Vector2(x,19),31,-PI/2+i*PI/2,-PI/2+(i+1)*PI/2,"294e46",5))
   var points=[Vector2(-65,19),Vector2(-28,-27),Vector2(7,19),Vector2(-65,19),Vector2(35,-27),Vector2(65,19),Vector2(35,-27),Vector2(-28,-27)]
   for i in range(points.size()-1): result.append(line_piece("Frame · tube %d"%(i+1),points[i],points[i+1],"de8d67",5))
   result.append(line_piece("Seat",Vector2(-39,-33),Vector2(-16,-33),"bc7954",6))
   result.append(line_piece("Handlebar stem",Vector2(35,-27),Vector2(31,-46),"bc7954",5))
   result.append(line_piece("Handlebar",Vector2(31,-46),Vector2(49,-46),"bc7954",5))
   result.append(line_piece("Pedal crank",Vector2(7,19),Vector2(17,26),"294e46",3))
   result.append(line_piece("Pedal",Vector2(13,26),Vector2(23,26),"294e46",4))
  2:
   for i in range(4): result.append(rect_piece("Base · section %d"%(i+1),Rect2(-20+i*10,49,10,10),"bc7954"))
   for i in range(8): result.append(line_piece("Lamp post · section %d"%(i+1),Vector2(0,49-i*12),Vector2(0,37-i*12),"31594e",9))
   for i in range(3): result.append(line_piece("Lamp arm · section %d"%(i+1),Vector2(i*10,-47),Vector2((i+1)*10,-47),"31594e",7))
   for i in range(3): result.append(arc_piece("Shade · section %d"%(i+1),Vector2(30,-28),19,-PI/2+i*TAU/3,-PI/2+(i+1)*TAU/3,"c19755",5))
   result.append(line_piece("Lamp hook",Vector2(30,-47),Vector2(30,-40),"31594e",5))
   result.append(disc_piece("Warm light",Vector2(30,-28),15,"f7ce78"))
  3:
   for i in range(4): result.append(rect_piece("Radio case · panel %d"%(i+1),Rect2(-68+(i%2)*68,-40+int(i/2)*46,68,46),"bf8767"))
   for i in range(4): result.append(arc_piece("Speaker · section %d"%(i+1),Vector2(-26,7),26,i*PI/2,(i+1)*PI/2,"31594e",5))
   for i in range(4): result.append(line_piece("Speaker grille · strip %d"%(i+1),Vector2(-44,-6+i*9),Vector2(-8,-6+i*9),"31594e",4))
   for i in range(2): result.append(rect_piece("Tuning display · half %d"%(i+1),Rect2(14+i*20,-25,20,20),"f5d58c"))
   result.append(disc_piece("Volume dial",Vector2(25,20),9,"f5d58c"))
   result.append(disc_piece("Tuning dial",Vector2(49,20),6,"e2b1c5"))
   result.append(line_piece("Antenna · lower half",Vector2(42,-40),Vector2(54,-53),"31594e",3))
   result.append(line_piece("Antenna · upper half",Vector2(54,-53),Vector2(65,-65),"31594e",3))
   for x in [-50,42]: result.append(rect_piece("Radio foot",Rect2(x,52,12,6),"31594e"))
  4:
   for i in range(4): result.append(rect_piece("Basin · section %d"%(i+1),Rect2(-58+i*29,22,29,16),"a8c9be"))
   for i in range(4): result.append(line_piece("Pedestal · section %d"%(i+1),Vector2(0,22-i*15),Vector2(0,7-i*15),"648d81",12))
   for i in range(4): result.append(arc_piece("Upper bowl · section %d"%(i+1),Vector2(0,-30),34,i*PI/4,(i+1)*PI/4,"a8c9be",8))
   for x in [-25,25]:
    for i in range(2): result.append(line_piece("Water stream · half %d"%(i+1),Vector2(x,-27+i*23),Vector2(x,-4+i*23),"8cbcc2",3))
   for i in range(4): result.append(arc_piece("Finial · section %d"%(i+1),Vector2(0,-45),9,i*PI/2,(i+1)*PI/2,"e2b1c5",5))
  5:
   for x in [-66,66]:
    for y in [7,29]: result.append(line_piece("Table leg · section",Vector2(x,y),Vector2(x,y+22),"bc7954",9))
   for x in [-48,48]:
    for y in [0,22]: result.append(line_piece("Rear leg · section",Vector2(x,y),Vector2(x,y+22),"8e644b",7))
   for i in range(8): result.append(rect_piece("Worktop · board %d"%(i+1),Rect2(-80+i*20,-10,20,18),"eab57c"))
   for x in [-66,66]:
    result.append(line_piece("Cross brace",Vector2(x,20),Vector2(0,40),"bc7954",5))
    result.append(line_piece("Shelf support",Vector2(x,40),Vector2(0,40),"8e644b",6))
  6:
   for x in [-61,61]:
    for y in [-56,0]: result.append(rect_piece("Bookcase side",Rect2(x,y,8,56),"bc7954"))
   for y in [-56,-20,16,52]:
    for x in [-61,0]: result.append(rect_piece("Shelf · half",Rect2(x,y,65,7),"eab57c"))
   for i in range(8): result.append(rect_piece("Book %d"%(i+1),Rect2(-45+(i%4)*25,-47+int(i/4)*36,13,27),["789d7c","d9abc1","a8c9be","d7a74f"][i%4]))
  7:
   for x in [-39,0]:
    for y in [-55,0]: result.append(rect_piece("Clock case · panel",Rect2(x,y,39,55),"bc7954"))
   for i in range(8): result.append(arc_piece("Clock face · section",Vector2(0,-22),29,i*TAU/8,(i+1)*TAU/8,"f5d58c",6))
   result.append(line_piece("Hour hand",Vector2(0,-22),Vector2(-12,-29),"294e46",4))
   result.append(line_piece("Minute hand",Vector2(0,-22),Vector2(0,-42),"294e46",3))
   result.append(line_piece("Pendulum rod",Vector2(0,11),Vector2(0,32),"d7a74f",4))
   result.append(disc_piece("Pendulum bob",Vector2(0,36),10,"f5d58c"))
   for x in [-38,24]: result.append(rect_piece("Clock foot",Rect2(x,55,14,8),"294e46"))
   for x in [-43,0]: result.append(rect_piece("Clock crown · half",Rect2(x,-63,43,8),"eab57c"))
  8:
   for x in [-58,58]:
    for y in [11,31]: result.append(line_piece("Bench leg · half",Vector2(x,y),Vector2(x,y+20),"31594e",8))
   for i in range(6): result.append(rect_piece("Seat · slat %d"%(i+1),Rect2(-76+i*26,2,26,14),"eab57c"))
   for i in range(6): result.append(rect_piece("Back · slat %d"%(i+1),Rect2(-76+i*26,-44,24,36),"bc7954"))
   for x in [-58,58]:
    result.append(line_piece("Back support",Vector2(x,-48),Vector2(x,4),"31594e",6))
    result.append(line_piece("Armrest",Vector2(x-12,-5),Vector2(x+12,-5),"31594e",6))
  9:
   for i in range(4): result.append(rect_piece("Foundation · board %d"%(i+1),Rect2(-72+i*36,46,36,10),"bc7954"))
   for x in [-65,65]:
    for y in [-13,17]: result.append(line_piece("Glasshouse upright",Vector2(x,y),Vector2(x,y+30),"648d81",6))
   var roof=[Vector2(-70,-13),Vector2(-35,-43),Vector2(0,-73),Vector2(35,-43),Vector2(70,-13)]
   for i in range(4): result.append(line_piece("Roof · section",roof[i],roof[i+1],"648d81",6))
   for x in [-33,33]:
    result.append(line_piece("Window frame",Vector2(x,-13),Vector2(x,46),"a8c9be",3))
    result.append(line_piece("Glass panel edge",Vector2(x-32,16),Vector2(x+32,16),"a8c9be",3))
   for x in [-48,-16,16,48]: result.append(line_piece("Growing plant",Vector2(x,43),Vector2(x-7,23),"789d7c",8))
  10:
   for x in [-66,-44,44,66]: result.append(rect_piece("Stone footing",Rect2(x-8,20,16,30),"a8b9ae"))
   for i in range(8): result.append(rect_piece("Bridge deck · plank %d"%(i+1),Rect2(-80+i*20,10,20,12),"d8a674"))
   for x in [-72,-24,24,72]: result.append(line_piece("Railing post",Vector2(x,10),Vector2(x,-32),"648d81",5))
   for i in range(4): result.append(line_piece("Handrail · section",Vector2(-78+i*39,-32),Vector2(-39+i*39,-32),"648d81",6))
  11:
   for x in [-48,48]:
    for i in range(4): result.append(arc_piece("Cart wheel · quarter",Vector2(x,37),17,i*PI/2,(i+1)*PI/2,"31594e",5))
   for i in range(4): result.append(rect_piece("Fruit crate · panel",Rect2(-65+i*33,-2,33,30),"d8a674"))
   for x in [-59,59]: result.append(line_piece("Canopy support",Vector2(x,-2),Vector2(x,-52),"bc7954",5))
   for i in range(4): result.append(rect_piece("Striped canopy",Rect2(-72+i*36,-58,36,16),"e3a29a" if i%2==0 else "f5d58c"))
   for x in [-25,25]: result.append(disc_piece("Fresh orchard fruit",Vector2(x,-11),12,"c46d58" if x<0 else "91ad68"))
  12:
   for i in range(4): result.append(rect_piece("Cabinet case · panel",Rect2(-60+(i%2)*60,-52+int(i/2)*52,60,52),"bc7954"))
   for y in [-18,22]:
    for x in [-60,0]: result.append(rect_piece("Shelf · half",Rect2(x,y,60,5),"eab57c"))
   for x in [-52,8]:
    for y in [-43,0]: result.append(rect_piece("Glass door · pane",Rect2(x,y,44,38),"a8c9be"))
   for x in [-12,12]:
    for y in [-7,10]: result.append(disc_piece("Door pull",Vector2(x,y),3,"31594e"))
   for x in [-51,39]: result.append(rect_piece("Cabinet foot",Rect2(x,52,12,8),"31594e"))
   for x in [-66,0]: result.append(rect_piece("Cabinet crown · half",Rect2(x,-60,66,8),"eab57c"))
  13:
   for i in range(4): result.append(rect_piece("Kiosk base · board",Rect2(-64+i*32,45,32,10),"bc7954"))
   for x in [-56,56]:
    for y in [-35,5]: result.append(line_piece("Kiosk post · half",Vector2(x,y),Vector2(x,y+40),"648d81",6))
   for i in range(4): result.append(line_piece("Canopy · section",Vector2(-76+i*38,-39),Vector2(-38+i*38,-39),"de8d67",12))
   for i in range(4): result.append(arc_piece("Clock rim · quarter",Vector2(0,-15),21,i*PI/2,(i+1)*PI/2,"f5d58c",6))
   result.append(line_piece("Hour hand",Vector2(0,-15),Vector2(-10,-21),"31594e",3))
   result.append(line_piece("Minute hand",Vector2(0,-15),Vector2(0,-29),"31594e",3))
   for x in [-58,0]: result.append(rect_piece("Counter · half",Rect2(x,27,58,8),"eab57c"))
  14:
   for i in range(4): result.append(rect_piece("Pavilion foundation",Rect2(-76+i*38,47,38,9),"a8b9ae"))
   for x in [-68,-23,23,68]: result.append(line_piece("Glass pillar",Vector2(x,-15),Vector2(x,47),"648d81",5))
   var roof=[Vector2(-76,-15),Vector2(-38,-43),Vector2(0,-70),Vector2(38,-43),Vector2(76,-15)]
   for i in range(4): result.append(line_piece("Glass roof · section",roof[i],roof[i+1],"648d81",6))
   for i in range(4): result.append(line_piece("Window crossbar",Vector2(-68+i*34,16),Vector2(-34+i*34,16),"a8c9be",4))
   for x in [-51,-17,17,51]: result.append(line_piece("Pavilion fern",Vector2(x,44),Vector2(x-8,25),"789d7c",9))
 return result

func _ready() -> void:
 custom_minimum_size=Vector2(0,150)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 reduced_motion=get_node("/root/Progress").data.settings.reduced_motion
 parts=build_parts(district)
 completed_parts=clampi(completed_parts,0,parts.size())
 visible_parts=completed_parts
 if animate_new_part and completed_parts>0 and not reduced_motion:
  visible_parts=completed_parts-1
  highlight_strength=0.65
  var fill=create_tween()
  fill.tween_method(func(value: float): visible_parts=value; queue_redraw(),float(completed_parts-1),float(completed_parts),0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
  fill.tween_method(func(value: float): highlight_strength=value; queue_redraw(),0.65,0.0,0.4)
func _process(delta: float) -> void:
 if reduced_motion: return
 elapsed+=delta
 if elapsed<2 and completed_parts==parts.size(): queue_redraw()
func _draw() -> void:
 var center=Vector2(size.x/2,76)
 var shadow=PackedVector2Array()
 for i in range(40): shadow.append(center+Vector2(cos(i*TAU/40)*100,52+sin(i*TAU/40)*8))
 draw_colored_polygon(shadow,Color("e6e7dc"))
 if guide_visible():
  for piece in parts: draw_guide_piece(center,piece)
 for i in range(parts.size()):
  var fraction=clampf(visible_parts-i,0.0,1.0)
  if fraction<=0: break
  var piece: Dictionary=parts[i]
  var color: Color=piece.color
  if i==completed_parts-1: color=color.lerp(NEW_PART_COLOR,highlight_strength)
  match piece.shape:
   "line": draw_line(center+piece.a,center+piece.a.lerp(piece.b,fraction),color,piece.width,true)
   "rect":
    var rect: Rect2=piece.rect
    draw_rect(Rect2(center+rect.position,Vector2(rect.size.x*fraction,rect.size.y)),color)
   "arc": draw_arc(center+piece.center,piece.radius,piece.start,lerpf(piece.start,piece.end,fraction),24,color,piece.width,true)
   "disc": draw_circle(center+piece.center,piece.radius*sqrt(fraction),color)
 if completed_parts==parts.size() and visible_parts>=parts.size():
  for i in range(7):
   var angle=float(i)*TAU/7
   var point=center+Vector2(cos(angle)*125,sin(angle)*57)
   var radius=3.0 if reduced_motion else 3+sin(elapsed*4+i)*1.5
   draw_line(point-Vector2(radius,0),point+Vector2(radius,0),Color("d7a74f"),2)
   draw_line(point-Vector2(0,radius),point+Vector2(0,radius),Color("d7a74f"),2)

func guide_visible() -> bool:
 return visible_parts<float(parts.size())

func draw_guide_piece(center: Vector2, piece: Dictionary) -> void:
 match piece.shape:
  "line":
   var side=(piece.b-piece.a).normalized().orthogonal()*piece.width*0.5
   var points=PackedVector2Array([center+piece.a+side,center+piece.b+side,center+piece.b-side,center+piece.a-side,center+piece.a+side])
   draw_polyline(points,GUIDE_COLOR,1.1,true)
  "rect": draw_rect(Rect2(center+piece.rect.position,piece.rect.size),GUIDE_COLOR,false,1.1)
  "arc":
   for offset in [-piece.width*0.5,piece.width*0.5]:
    draw_arc(center+piece.center,piece.radius+offset,piece.start,piece.end,24,GUIDE_COLOR,1.1,true)
   for angle in [piece.start,piece.end]:
    var direction=Vector2(cos(angle),sin(angle))
    draw_line(center+piece.center+direction*(piece.radius-piece.width*0.5),center+piece.center+direction*(piece.radius+piece.width*0.5),GUIDE_COLOR,1.1,true)
  "disc": draw_arc(center+piece.center,piece.radius,0,TAU,32,GUIDE_COLOR,1.1,true)
