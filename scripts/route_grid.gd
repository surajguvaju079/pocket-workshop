extends GridContainer
# One drag is one edit. Touch gestures stay inside the board, away from page scrolling.
signal route_drawn(path: Array)
signal path_changed(path: Array)
signal gesture_started
signal gesture_finished
var path: Array[String] = []
var tracking := false
var suppress_tap := false
var finger := -1
var last_touch_ms := -1000
func cell_at(point: Vector2) -> String:
 for child in get_children():
  if child.get_global_rect().has_point(point): return child.get_meta("cell","")
 return ""
func begin(point: Vector2) -> void:
 var cell=cell_at(point)
 if cell.is_empty(): return
 path=[cell]; tracking=true; suppress_tap=false
 gesture_started.emit()
func move(point: Vector2) -> void:
 if not tracking: return
 var cell=cell_at(point)
 if cell.is_empty() or cell==path.back(): return
 var a=path.back().split(","); var b=cell.split(",")
 var delta=Vector2i(int(b[0])-int(a[0]),int(b[1])-int(a[1]))
 if delta.x!=0 and delta.y!=0: return
 var distance=absi(delta.x)+absi(delta.y)
 var step=Vector2i(signi(delta.x),signi(delta.y))
 var origin=Vector2i(int(a[0]),int(a[1]))
 for i in range(1,distance+1):
  var next=origin+step*i
  var next_key="%d,%d"%[next.x,next.y]
  if next_key in path: path.resize(path.find(next_key)+1)
  else: path.append(next_key)
 suppress_tap=true
 path_changed.emit(path.duplicate())
func finish() -> void:
 if not tracking: return
 tracking=false
 if path.size()>1: route_drawn.emit(path.duplicate())
 gesture_finished.emit()
 call_deferred("clear_gesture")
func clear_gesture() -> void:
 suppress_tap=false; path.clear()
func _input(event: InputEvent) -> void:
 if not is_visible_in_tree(): return
 if event is InputEventScreenTouch:
  last_touch_ms=Time.get_ticks_msec()
  if event.pressed and finger==-1:
   finger=event.index; begin(event.position)
  elif event.index==finger:
   if event.canceled: tracking=false; gesture_finished.emit(); call_deferred("clear_gesture")
   else: finish()
   finger=-1
 elif event is InputEventScreenDrag and event.index==finger:
  move(event.position)
  if tracking: get_viewport().set_input_as_handled()
 elif Time.get_ticks_msec()-last_touch_ms>100:
  if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
   if event.pressed: begin(event.position)
   else: finish()
  elif event is InputEventMouseMotion and tracking:
   move(event.position)
   get_viewport().set_input_as_handled()
func _exit_tree() -> void:
 if tracking: gesture_finished.emit()
