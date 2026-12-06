extends ScrollContainer
# Fit the whole puzzle first; two fingers enlarge and move it without laying tracks.
var grid: GridContainer
var cells: Dictionary = {}
var board_size := 6
var zoom := 1.0
var pending_scroll := Vector2.ZERO
var scroll_pending := false
func _ready() -> void:
 horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
 vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
 scroll_deadzone=100000
 size_flags_horizontal=Control.SIZE_EXPAND_FILL
 mouse_filter=Control.MOUSE_FILTER_PASS
 resized.connect(layout_board)
func configure(value: GridContainer, controls: Dictionary, count: int) -> void:
 grid=value; cells=controls; board_size=count
 grid.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
 grid.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
 layout_board.call_deferred()
func layout_board() -> void:
 if not is_instance_valid(grid) or size.x<=0: return
 var gap=4 if board_size==6 else 3
 grid.add_theme_constant_override("h_separation",gap); grid.add_theme_constant_override("v_separation",gap)
 custom_minimum_size.y=size.x
 var side=floorf((size.x*zoom-gap*(board_size-1))/board_size)
 for cell in cells.values():
  cell.custom_minimum_size=Vector2(side,side)
  var checkpoint=cell.has_meta("checkpoint")
  cell.add_theme_font_size_override("font_size",clampi(int(side*(0.38 if checkpoint else 0.44)),13,30))
  for state in ["normal","hover","pressed","disabled"]:
   var style=cell.get_theme_stylebox(state).duplicate()
   style.content_margin_top=clampf(side*0.38,14,24) if checkpoint else 0
   style.content_margin_bottom=0; style.content_margin_left=2; style.content_margin_right=2
   cell.add_theme_stylebox_override(state,style)
 grid.custom_minimum_size=Vector2.ONE*(side*board_size+gap*(board_size-1))
 grid.queue_sort()
func transform_board(factor: float, center: Vector2, pan: Vector2) -> void:
 if not is_instance_valid(grid): return
 var old_zoom=zoom
 zoom=clampf(zoom*factor,1.0,2.2)
 var local=center-get_global_rect().position
 var offset=pending_scroll if scroll_pending else Vector2(scroll_horizontal,scroll_vertical)
 var target=(offset+local-pan)*(zoom/old_zoom)-local
 layout_board()
 pending_scroll=target.clamp(Vector2.ZERO,(grid.custom_minimum_size-size).max(Vector2.ZERO))
 if not scroll_pending:
  scroll_pending=true; _apply_scroll.call_deferred()
func _apply_scroll() -> void:
 # Containers settle their minimum sizes before the new scroll bounds are applied.
 await get_tree().process_frame
 if not is_inside_tree(): return
 scroll_horizontal=roundi(pending_scroll.x); scroll_vertical=roundi(pending_scroll.y)
 scroll_pending=false
 if is_instance_valid(grid): grid.queue_redraw()
func _gui_input(event: InputEvent) -> void:
 if event is InputEventMagnifyGesture:
  transform_board(event.factor,get_global_mouse_position(),Vector2.ZERO); accept_event()
 elif event is InputEventMouseButton and event.ctrl_pressed and event.pressed:
  if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   transform_board(1.2 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/1.2,get_global_mouse_position(),Vector2.ZERO)
   accept_event()
