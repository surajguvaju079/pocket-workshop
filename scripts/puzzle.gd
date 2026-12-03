class_name WorkshopPuzzle
extends RefCounted
const STEPS = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
static func key(pos: Vector2i) -> String:
 return "%d,%d" % [pos.x,pos.y]
static func pos(cell: String) -> Vector2i:
 var xy = cell.split(",")
 return Vector2i(int(xy[0]),int(xy[1]))
static func simulate(level: Dictionary, board: Dictionary) -> Dictionary:
 if board.size()>int(level.inventory): return {"ok":false,"cell":"","message":"Too many conveyors.","trails":[]}
 for cell in board:
  if level.fixed.has(cell) or not (board[cell] is int or board[cell] is float) or board[cell]<0 or board[cell]>3:
   return {"ok":false,"cell":cell,"message":"Invalid conveyor placement.","trails":[]}
 var trails: Array = []
 for delivery in level.deliveries:
  var cell: String = delivery.start
  var seen: Array = []
  var recipe: Array = []
  var trail: Array = []
  var done := false
  for _step in range(100):
   if cell in seen:
    return {"ok":false,"cell":cell,"message":"This route loops back. Try another direction.","trails":trails+[trail]}
   seen.append(cell)
   trail.append(cell)
   var tile: Dictionary = level.fixed.get(cell,{})
   var kind: String = tile.get("kind", "belt")
   if kind == "bench":
    if int(tile.lane) != int(delivery.lane) or recipe != delivery.recipe:
     return {"ok":false,"cell":cell,"message":"Use the matching bench and machines in the shown order.","trails":trails+[trail]}
    done = true
    break
   if kind == "obstacle" or (kind == "source" and cell != delivery.start):
    return {"ok":false,"cell":cell,"message":"The material is blocked here.","trails":trails+[trail]}
   if kind in ["cut","polish","paint"]: recipe.append(kind)
   var direction: int = int(tile.get("dir",board.get(cell,-1)))
   if direction < 0 or direction > 3:
    return {"ok":false,"cell":cell,"message":"Add a conveyor here to continue.","trails":trails+[trail]}
   var next: Vector2i = pos(cell)+STEPS[direction]
   if next.x<0 or next.y<0 or next.x>=int(level.size) or next.y>=int(level.size):
    return {"ok":false,"cell":cell,"message":"This conveyor points outside the workshop.","trails":trails+[trail]}
   cell = key(next)
  if not done: return {"ok":false,"cell":cell,"message":"Route too long.","trails":trails}
  trails.append(trail)
 return {"ok":true,"cell":"","message":"Beautiful work. Another object ready for a new life!","trails":trails}
