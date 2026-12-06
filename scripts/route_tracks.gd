extends Node2D
# Presentation reads visible tiles and player placements, never the reference solution.
const Puzzle = preload("res://scripts/puzzle.gd")
const LIGHT = [Color("aad9bd"),Color("edbeb9"),Color("f2dda0"),Color("b6d6ec"),Color("d8c4ec")]
const DARK = [Color("268459"),Color("b34c50"),Color("a87820"),Color("347aad"),Color("8650a5")]
var level: Dictionary = {}
var board: Dictionary = {}
var cells: Dictionary = {}
var view: Dictionary = {}
var preview: Array = []
var preview_erase := false
var completed_flows: Array = []
var active_flow: Dictionary = {}
var flow_tween: Tween
var error_cell := ""

static func light(lane: int) -> Color: return LIGHT[posmod(lane,LIGHT.size())]
static func dark(lane: int) -> Color: return DARK[posmod(lane,DARK.size())]
static func outgoing(stage: Dictionary, placements: Dictionary, cell: String) -> int:
 var tile: Dictionary=stage.fixed.get(cell,{})
 if tile.get("kind","") in ["source","cut","polish","paint"]: return int(tile.dir)
 return int(placements.get(cell,-1)) if tile.is_empty() else -1
static func build_view(stage: Dictionary, placements: Dictionary) -> Dictionary:
 var owners={}; var incoming={}
 var active=placements.keys()
 for cell in stage.fixed:
  if stage.fixed[cell].kind in ["source","cut","polish","paint"]: active.append(cell)
 for cell in active:
  var dir=outgoing(stage,placements,cell)
  if dir<0: continue
  var next=Puzzle.key(Puzzle.pos(cell)+Puzzle.STEPS[dir])
  if stage.fixed.get(next,{}).get("kind","")=="obstacle": continue
  if not incoming.has(next): incoming[next]=[]
  var entry=(dir+2)%4
  if not entry in incoming[next]: incoming[next].append(entry)
 for delivery in stage.deliveries:
  var cell: String=delivery.start; var seen={}
  for _step in range(100):
   var p=Puzzle.pos(cell)
   if p.x<0 or p.y<0 or p.x>=int(stage.size) or p.y>=int(stage.size) or seen.has(cell): break
   var kind=stage.fixed.get(cell,{}).get("kind","")
   if kind=="obstacle" or (kind=="source" and cell!=delivery.start): break
   seen[cell]=true
   if not owners.has(cell): owners[cell]=int(delivery.lane)
   var dir=outgoing(stage,placements,cell)
   if dir<0: break
   cell=Puzzle.key(p+Puzzle.STEPS[dir])
 # An isolated checkpoint still identifies its material. Other loose tracks stay neutral.
 for delivery in stage.deliveries:
  for cell in delivery.get("checkpoints",[]):
   if not owners.has(cell): owners[cell]=int(delivery.lane)
 return {"owners":owners,"incoming":incoming}

func sync(stage: Dictionary, placements: Dictionary, tile_controls: Dictionary) -> void:
 if level.get("id",-1)!=stage.get("id",-1) or board!=placements:
  clear_flow()
 level=stage; board=placements.duplicate(); cells=tile_controls
 view=build_view(level,board)
 preview=[]
 queue_redraw()
func set_preview(path: Array, erasing: bool=false) -> void:
 preview=path.duplicate(); preview_erase=erasing; queue_redraw()
func clear_flow() -> void:
 if flow_tween!=null: flow_tween.kill(); flow_tween=null
 completed_flows.clear(); active_flow.clear(); error_cell=""
 queue_redraw()
func start_flow(trail: Array, lane: int, duration: float, reduced_motion: bool) -> void:
 if flow_tween!=null: flow_tween.kill(); flow_tween=null
 active_flow={"trail":trail.duplicate(),"lane":lane,"progress":float(trail.size()) if reduced_motion else 0.0}
 if not reduced_motion:
  flow_tween=create_tween()
  flow_tween.tween_method(func(value: float): active_flow.progress=value; queue_redraw(),0.0,float(trail.size()),duration)
 queue_redraw()
func finish_flow() -> void:
 if active_flow.is_empty(): return
 if flow_tween!=null: flow_tween.kill(); flow_tween=null
 active_flow.progress=float(active_flow.trail.size())
 completed_flows.append(active_flow.duplicate(true)); active_flow.clear()
 queue_redraw()
func mark_error(cell: String) -> void:
 error_cell=cell; queue_redraw()
func cell_rect(cell: String) -> Rect2:
 var tile: Control=cells[cell]
 return Rect2(tile.position,tile.size)
func paths_for(cell: String, entries: Array, exit_dir: int) -> Array:
 if not cells.has(cell): return []
 var rect=cell_rect(cell); var center=rect.get_center(); var parts: Array=[]
 var fixed=level.fixed.has(cell)
 var inner=minf(rect.size.x,rect.size.y)*(0.4 if level.fixed.get(cell,{}).get("kind","")=="bench" else 0.28)
 var exit=Vector2(Puzzle.STEPS[exit_dir]) if exit_dir>=0 else Vector2.ZERO
 var edge=minf(rect.size.x,rect.size.y)*0.5+(2.0 if int(level.size)==6 else 1.5)
 if fixed:
  for entry in entries:
   var incoming=Vector2(Puzzle.STEPS[int(entry)])
   parts.append(PackedVector2Array([center+incoming*edge,center+incoming*inner]))
  if exit_dir>=0: parts.append(PackedVector2Array([center+exit*inner,center+exit*edge]))
 elif entries.size()==1 and exit_dir>=0:
  var incoming=Vector2(Puzzle.STEPS[int(entries[0])])
  var path=PackedVector2Array([center+incoming*edge])
  var radius=minf(12,rect.size.x*0.23)
  path.append(center+incoming*radius)
  for i in range(1,9):
   var t=float(i)/8
   path.append((center+incoming*radius)*(1-t)*(1-t)+center*2*(1-t)*t+(center+exit*radius)*t*t)
  path.append(center+exit*edge); parts.append(path)
 else:
  for entry in entries: parts.append(PackedVector2Array([center+Vector2(Puzzle.STEPS[int(entry)])*edge,center]))
  if exit_dir>=0: parts.append(PackedVector2Array([center,center+exit*edge]))
 return parts
func track_scale() -> float:
 if cells.is_empty(): return 1.0
 var cell: Control=cells.values()[0]
 return clampf(minf(cell.size.x,cell.size.y)/50.0,0.6,1.6)
func stroke(path: PackedVector2Array, color: Color, width: float) -> void:
 if path.size()<2: return
 width*=track_scale()
 draw_polyline(path,color,width,true)
 draw_circle(path[0],width*0.5,color); draw_circle(path[-1],width*0.5,color)
func partial(path: PackedVector2Array, fraction: float) -> PackedVector2Array:
 if fraction>=1.0: return path
 var total=0.0
 for i in range(1,path.size()): total+=path[i-1].distance_to(path[i])
 var remaining=total*maxf(0,fraction); var result=PackedVector2Array([path[0]])
 for i in range(1,path.size()):
  var length=path[i-1].distance_to(path[i])
  if remaining>=length: result.append(path[i]); remaining-=length
  else:
   result.append(path[i-1].lerp(path[i],remaining/maxf(0.001,length))); break
 return result
func trace_parts(trail: Array, index: int, respect_outlets: bool=false) -> Array:
 var cell: String=trail[index]; var entries: Array=[]; var exit=-1
 if index>0: entries.append(Puzzle.STEPS.find(Puzzle.pos(trail[index-1])-Puzzle.pos(cell)))
 if index<trail.size()-1: exit=Puzzle.STEPS.find(Puzzle.pos(trail[index+1])-Puzzle.pos(cell))
 if respect_outlets:
  var tile: Dictionary=level.fixed.get(cell,{})
  if tile.has("dir"): exit=int(tile.dir)
  if index>0:
   var previous: Dictionary=level.fixed.get(trail[index-1],{})
   if previous.has("dir") and Puzzle.pos(trail[index-1])+Puzzle.STEPS[int(previous.dir)]!=Puzzle.pos(cell): entries=[]
 return paths_for(cell,entries,exit)
func draw_flow(flow: Dictionary) -> void:
 for i in range(flow.trail.size()):
  var fraction=clampf(float(flow.progress)-i,0,1)
  if fraction<=0: break
  var parts=trace_parts(flow.trail,i)
  for j in range(parts.size()):
   var local=clampf(fraction*parts.size()-j,0,1)
   if local<=0: continue
   var path=partial(parts[j],local)
   stroke(path,dark(int(flow.lane)),7)
   if local<1 and path.size()>1: draw_circle(path[-1],4.5*track_scale(),dark(int(flow.lane)).lightened(0.3))
func _draw() -> void:
 if level.is_empty(): return
 for cell in cells:
  var tile: Dictionary=level.fixed.get(cell,{})
  if not board.has(cell) and tile.get("kind","") not in ["source","bench","cut","polish","paint"]: continue
  var lane=int(view.owners.get(cell,-1))
  var color=light(lane) if lane>=0 else Color("c5cfc8")
  var paths=paths_for(cell,view.incoming.get(cell,[]),outgoing(level,board,cell))
  for path in paths:
   stroke(path,Color("f8faf4"),15)
   stroke(path,color,11)
  # A small outlet cap makes reversed segments readable without an arrow glyph.
  if board.has(cell):
   var rect=cell_rect(cell); var dir=Vector2(Puzzle.STEPS[int(board[cell])])
   draw_circle(rect.get_center()+dir*(minf(rect.size.x,rect.size.y)*0.5-3),2,color.darkened(0.18))
 for flow in completed_flows: draw_flow(flow)
 if not active_flow.is_empty(): draw_flow(active_flow)
 if preview.size()>1:
  var lane=0
  for cell in preview:
   if view.owners.has(cell): lane=int(view.owners[cell]); break
  var color=Color("e5b4ab") if preview_erase else light(lane).lightened(0.1)
  for i in range(preview.size()):
   for path in trace_parts(preview,i,true): stroke(path,Color(color,0.9),13)
 if cells.has(error_cell):
  var center=cell_rect(error_cell).get_center()
  draw_arc(center,minf(18,cell_rect(error_cell).size.x*0.36),0,TAU,28,Color("a53b68"),3,true)
  draw_line(center-Vector2(5,5),center+Vector2(5,5),Color("a53b68"),3,true)
  draw_line(center-Vector2(-5,5),center+Vector2(-5,5),Color("a53b68"),3,true)
func _exit_tree() -> void:
 if flow_tween!=null: flow_tween.kill()
