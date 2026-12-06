class_name WorkshopPuzzle
extends RefCounted
const PAIRS = ["A","B","C","D","E"]
static func source_label(lane: int) -> String: return PAIRS[clampi(lane,0,4)]
static func target_label(lane: int) -> String: return source_label(lane).to_lower()
const STEPS = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const MACHINES = ["cut","polish","paint"]
static func key(pos: Vector2i) -> String:
 return "%d,%d" % [pos.x,pos.y]
static func pos(cell: String) -> Vector2i:
 var xy = cell.split(",")
 return Vector2i(int(xy[0]),int(xy[1]))
static func failure(cell: String, message: String, trails: Array) -> Dictionary:
 return {"ok":false,"cell":cell,"message":message,"trails":trails}
static func simulate(level: Dictionary, board: Dictionary) -> Dictionary:
 if board.size()>int(level.inventory): return failure("","Too many conveyors.",[])
 for cell in board:
  if not cell is String or cell.split(",").size()!=2: return failure("","Invalid conveyor position.",[])
  var xy=cell.split(",")
  if not xy[0].is_valid_int() or not xy[1].is_valid_int(): return failure("","Invalid conveyor position.",[])
  var location=pos(cell)
  if location.x<0 or location.y<0 or location.x>=int(level.size) or location.y>=int(level.size): return failure(cell,"Conveyors must stay inside the workshop.",[])
  if level.fixed.has(cell) or not (board[cell] is int or board[cell] is float) or board[cell]!=int(board[cell]) or board[cell]<0 or board[cell]>3:
   return failure(cell,"Invalid conveyor placement.",[])
 var owners: Dictionary={}
 for delivery in level.deliveries:
  for cell in delivery.get("checkpoints",[]): owners[cell]=int(delivery.lane)
 var trails: Array = []
 var used: Dictionary={}
 for delivery in level.deliveries:
  var cell: String = delivery.start
  var seen: Array = []
  var recipe: Array = []
  var checks: Array=delivery.get("checkpoints",[])
  var next_check=0
  var incoming=-1
  var trail: Array = []
  var done := false
  for _step in range(100):
   if cell in seen: return failure(cell,"This route loops back. Try another direction.",trails+[trail])
   seen.append(cell); trail.append(cell)
   if owners.has(cell):
    if owners[cell]!=int(delivery.lane): return failure(cell,"This checkpoint belongs to %s."%source_label(int(owners[cell])),trails+[trail])
    if next_check>=checks.size() or checks[next_check]!=cell: return failure(cell,"Visit checkpoint %d first, in the shown order."%(next_check+1),trails+[trail])
    next_check+=1
   var tile: Dictionary = level.fixed.get(cell,{})
   var kind: String = tile.get("kind", "belt")
   if kind == "bench":
    if int(tile.lane)!=int(delivery.lane): return failure(cell,"Connect each uppercase source to its matching lowercase target.",trails+[trail])
    if recipe!=delivery.recipe: return failure(cell,"Use the machines in the shown recipe order.",trails+[trail])
    if next_check!=checks.size(): return failure(cell,"Visit all of this material’s checkpoints before the bench.",trails+[trail])
    done = true
    break
   if kind=="obstacle" or (kind=="source" and cell!=delivery.start): return failure(cell,"The material is blocked here.",trails+[trail])
   if kind in MACHINES:
    if tile.has("entry_dir") and incoming!=int(tile.entry_dir):
     return failure(cell,"Enter this machine from %s, at its blue edge."%["below","the left","above","the right"][int(tile.entry_dir)],trails+[trail])
    recipe.append(kind)
   if kind=="belt": used[cell]=true
   var direction: int = int(tile.get("dir",board.get(cell,-1)))
   if direction<0 or direction>3: return failure(cell,"Add a conveyor here to continue.",trails+[trail])
   var next: Vector2i = pos(cell)+STEPS[direction]
   if next.x<0 or next.y<0 or next.x>=int(level.size) or next.y>=int(level.size): return failure(cell,"This conveyor points outside the workshop.",trails+[trail])
   incoming=direction; cell=key(next)
  if not done: return failure(cell,"Route too long.",trails)
  trails.append(trail)
 if level.get("exact_inventory",false):
  if board.size()!=int(level.inventory): return failure("","Use all %d belts to complete this repair."%int(level.inventory),trails)
  if used.size()!=board.size(): return failure("","Every belt must be part of a delivery route. Remove unused pieces.",trails)
 return {"ok":true,"cell":"","message":"Beautiful work. Another piece restored!","trails":trails}
