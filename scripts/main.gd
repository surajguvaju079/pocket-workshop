extends Control
const Icons = preload("res://scripts/ui_icons.gd")
const TileMarker = preload("res://scripts/tile_marker.gd")
const CHECK_NUMBERS = ["1","2","3","4","5","6","7","8","9","10"]
const RouteGrid = preload("res://scripts/route_grid.gd")
const Puzzle = preload("res://scripts/puzzle.gd")
const Repair = preload("res://scripts/repair.gd")
const Town = preload("res://scripts/town.gd")
const INK = Color("234b44")
const ARROWS = ["↑","→","↓","←"]
var margin: MarginContainer
var scroll: ScrollContainer
var tool_buttons: Array[Button] = []
var undo_button: Button
var reset_button: Button
var run_button: Button
var hint_button: Button
var map_district := -1
var route_grid: GridContainer
var run_attempts := 0
var hints_taken := 0
var earned_stars := 0
var page_tween: Tween
var preview_item := ""
var content: VBoxContainer
var level: Dictionary
var board: Dictionary = {}
var history: Array = []
var cells: Dictionary = {}
var checkpoint_tiles: Dictionary = {}
var direction := 1
var erase := false
var daily := false
var running := false
var screen := "home"
var status: Label
var inventory_label: Label
var coin_label: Label
var rewarded_button: Button
var preview := false
var completed_first := false
var run_id := 0
var tone: AudioStreamPlayer
func _ready() -> void:
 RenderingServer.set_default_clear_color(Color("f7f3e9"))
 var theme = Theme.new()
 theme.default_font_size=17
 theme.set_color("font_disabled_color","Button",Color("6c776d"))
 theme.set_color("font_focus_color","Button",INK)
 for state in ["normal","hover","pressed","disabled"]:
  var s=StyleBoxFlat.new()
  s.bg_color=Color("e7e9de") if state=="normal" else Color("d0ded0")
  if state=="disabled": s.bg_color=Color("eeece5")
  s.set_corner_radius_all(14)
  s.border_color=Color("9cae9e"); s.set_border_width_all(1)
  s.content_margin_top=12; s.content_margin_bottom=12
  s.content_margin_left=8; s.content_margin_right=8
  theme.set_stylebox(state,"Button",s)
  var option_style=s.duplicate(); option_style.content_margin_right=32
  theme.set_stylebox(state,"OptionButton",option_style)
 theme.set_color("font_color","Button",INK)
 theme.set_color("font_hover_color","Button",INK)
 theme.set_color("font_pressed_color","Button",INK)
 theme.set_color("font_color","Label",INK)
 var focus=StyleBoxFlat.new(); focus.bg_color=Color.TRANSPARENT; focus.border_color=Color("b87832"); focus.set_border_width_all(3); focus.set_corner_radius_all(14)
 theme.set_stylebox("focus","Button",focus)
 var popup=StyleBoxFlat.new(); popup.bg_color=Color("f7f3e9"); popup.border_color=Color("9cae9e")
 popup.set_border_width_all(2); popup.set_corner_radius_all(14); popup.expand_margin_top=32
 theme.set_stylebox("embedded_border","Window",popup)
 var dialog_panel=StyleBoxFlat.new(); dialog_panel.bg_color=Color("f7f3e9")
 dialog_panel.set_content_margin_all(12)
 theme.set_stylebox("panel","AcceptDialog",dialog_panel)
 theme.set_stylebox("panel","ConfirmationDialog",dialog_panel)
 theme.set_color("title_color","Window",INK)
 for color_name in ["font_color","font_hover_color","font_pressed_color"]: theme.set_color(color_name,"OptionButton",INK)
 var menu=StyleBoxFlat.new(); menu.bg_color=Color("fffcf4"); menu.set_corner_radius_all(12); menu.set_content_margin_all(12)
 theme.set_stylebox("panel","PopupMenu",menu)
 theme.set_color("font_color","PopupMenu",INK); theme.set_color("font_hover_color","PopupMenu",INK)
 self.theme=theme
 margin=MarginContainer.new()
 margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["left","right"]: margin.add_theme_constant_override("margin_"+side,20)
 margin.add_theme_constant_override("margin_top",20)
 margin.add_theme_constant_override("margin_bottom",20)
 add_child(margin)
 scroll=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
 scroll.follow_focus=true
 scroll.scroll_deadzone=8
 margin.add_child(scroll)
 content=VBoxContainer.new()
 content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 content.add_theme_constant_override("separation",12)
 scroll.add_child(content)
 tone=AudioStreamPlayer.new(); add_child(tone)
 if OS.get_name()=="Android":
  var safe=DisplayServer.get_display_safe_area()
  var pixels=DisplayServer.window_get_size()
  if pixels.y>0:
   var ratio=get_viewport_rect().size.y/float(pixels.y)
   margin.add_theme_constant_override("margin_top",maxi(20,int(safe.position.y*ratio)))
   margin.add_theme_constant_override("margin_bottom",maxi(20,int((pixels.y-safe.end.y)*ratio)))
 Ads.banner_height_changed.connect(_banner_height)
 get_viewport().size_changed.connect(func(): _resize_board(); Ads.resize_banner())
 Ads.changed.connect(_ad_changed)
 Ads.result.connect(_ad_result)
 home()
func clear_page(name: String) -> void:
 run_id+=1
 running=false
 screen=name
 content.add_theme_constant_override("separation",6 if name=="puzzle" else 12)
 Ads.set_context(name)
 scroll.scroll_deadzone=8
 scroll.scroll_vertical=0
 tool_buttons.clear()
 content.modulate.a=1
 for child in content.get_children():
  content.remove_child(child); child.queue_free()
 cells.clear()
 rewarded_button=null
 if page_tween!=null: page_tween.kill()
 if not Progress.data.settings.reduced_motion:
  content.modulate.a=0
  page_tween=create_tween()
  page_tween.tween_property(content,"modulate:a",1.0,0.18)
func label(text: String, font_size: int=17, parent: Node=null) -> Label:
 var l=Label.new()
 l.text=text; l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 l.add_theme_font_size_override("font_size",font_size)
 (content if parent==null else parent).add_child(l)
 return l
func button(text: String, action: Callable, parent: Node=null, icon_name: String="") -> Button:
 var b=Button.new(); b.text=text
 b.custom_minimum_size=Vector2(48,48)
 b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 b.pressed.connect(action)
 b.focus_mode=Control.FOCUS_ALL
 if not icon_name.is_empty():
  b.set_meta("icon_name",icon_name)
  b.icon=Icons.get_icon(icon_name)
  b.expand_icon=true; b.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_constant_override("icon_max_width",20)
  b.add_theme_constant_override("h_separation",8)
 if parent==null: content.add_child(b)
 else: parent.add_child(b)
 return b
func primary(b: Button) -> Button:
 var style=StyleBoxFlat.new(); style.bg_color=Color("28584d"); style.set_corner_radius_all(16)
 style.content_margin_top=16; style.content_margin_bottom=16
 b.add_theme_stylebox_override("normal",style)
 for state in ["hover","pressed"]:
  var active=style.duplicate(); active.bg_color=Color("356a59") if state=="hover" else Color("1d443a")
  b.add_theme_stylebox_override(state,active)
 for state in ["font_color","font_hover_color","font_pressed_color"]: b.add_theme_color_override(state,Color("fff5df"))
 if b.has_meta("icon_name"): b.icon=Icons.get_icon(b.get_meta("icon_name"),Color("fff5df"))
 return b
func row(parent: Node=null) -> HBoxContainer:
 var r=HBoxContainer.new(); r.add_theme_constant_override("separation",8)
 (content if parent==null else parent).add_child(r)
 return r
func card(parent: Node=null) -> VBoxContainer:
 var panel=PanelContainer.new(); panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var style=StyleBoxFlat.new(); style.bg_color=Color("fffcf4"); style.set_corner_radius_all(18)
 style.border_color=Color("e1e5d8"); style.set_border_width_all(1); style.set_content_margin_all(14)
 style.shadow_color=Color(0.12,0.23,0.18,0.05); style.shadow_size=4; style.shadow_offset=Vector2(0,2)
 panel.add_theme_stylebox_override("panel",style)
 (content if parent==null else parent).add_child(panel)
 var box=VBoxContainer.new(); box.add_theme_constant_override("separation",10); panel.add_child(box)
 return box
func icon_label(text: String, icon_name: String, parent: Node=null, font_size: int=16, icon_color: Color=INK) -> Label:
 var r=row(parent)
 var icon=TextureRect.new(); icon.texture=Icons.get_icon(icon_name,icon_color)
 icon.custom_minimum_size=Vector2(20,20); icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 r.add_child(icon)
 var l=label(text,font_size,r); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 return l
func header(kicker: String, title: String) -> void:
 var r=row()
 if screen=="home":
  var settings_button=button("",settings,r,"settings"); settings_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN; settings_button.tooltip_text="Settings"
 else:
  var back_button=button("Town",home,r,"back")
  back_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN; back_button.custom_minimum_size.x=88
 var spacer=Control.new(); spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL; r.add_child(spacer)
 var purse=PanelContainer.new(); var style=StyleBoxFlat.new(); style.bg_color=Color("eee5cb"); style.set_corner_radius_all(24); style.set_content_margin_all(10)
 purse.add_theme_stylebox_override("panel",style); r.add_child(purse)
 coin_label=icon_label("%d coins"%Progress.data.coins,"coin",purse,15)
 coin_label.autowrap_mode=TextServer.AUTOWRAP_OFF
 if screen!="puzzle":
  var eyebrow=label(kicker.to_upper(),13); eyebrow.add_theme_color_override("font_color",Color("587466"))
  label(title,30)
 else:
  var title_row=row()
  label(title,23,title_row).size_flags_horizontal=Control.SIZE_EXPAND_FILL
  var badge=label("DAILY" if daily else "%02d / %d"%[int(level.id),Progress.levels.size()],13,title_row)
  badge.autowrap_mode=TextServer.AUTOWRAP_OFF
  badge.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
func home() -> void:
 clear_page("home"); header("A little care, every day","Pocket Workshop")
 var town=Town.new(); town.restored=Progress.data.completed.size(); town.decorations=Progress.visible_decorations(); town.owned=Progress.data.owned.size(); town.preview=preview; content.add_child(town)
 var progress_card=card()
 icon_label("Your neighborhood","town",progress_card,18)
 label("%d / %d repairs · %d mastery stars"%[Progress.data.completed.size(),Progress.levels.size(),Progress.star_count()],14,progress_card)
 var bar=ProgressBar.new(); bar.max_value=Progress.levels.size(); bar.value=Progress.data.completed.size(); bar.show_percentage=false; bar.custom_minimum_size.y=6
 var track=StyleBoxFlat.new(); track.bg_color=Color("e4e8dc"); track.set_corner_radius_all(3)
 var fill=track.duplicate(); fill.bg_color=Color("789d7c")
 bar.add_theme_stylebox_override("background",track); bar.add_theme_stylebox_override("fill",fill); progress_card.add_child(bar)
 var next=Progress.unlocked()
 if Progress.data.completed.size()==Progress.levels.size():
  primary(button("Revisit your workshops",open_workshops,null,"repairs"))
 else:
  primary(button("Start repairing" if Progress.data.completed.is_empty() else "Continue repair %02d"%next,func(): open_level(next),null,"play"))
 var explore=row()
 button("Repairs",open_workshops,explore,"repairs")
 button("Decorate",shop,explore,"flower")
 if Progress.unlocked()>=10:
  var b=button("Daily replay · +100 coins",func(): open_level(Progress.daily_id(),true),null,"calendar")
  b.disabled=Progress.data.daily==Progress.date()
  if b.disabled: b.text="Daily complete · back tomorrow"; b.icon=Icons.get_icon("check")
 else:
  icon_label("Daily replay unlocks at repair 10","lock",null,13)
 var extras=row()
 var ready=Progress.ready_milestones()
 button("Milestones"+(" (%d)"%ready if ready>0 else ""),milestones,extras,"star").add_theme_font_size_override("font_size",15)
 button("Help",how_to_play,extras,"help")
 icon_label("No timers. Unlimited retries.","shield",null,13)
func open_workshops() -> void:
 map_district=-1
 level_map()
func level_map() -> void:
 clear_page("map"); header("Find your next little project","The workshops")
 if map_district<0: map_district=mini(Progress.districts.size()-1,int((Progress.unlocked()-1)/20))
 var picker=OptionButton.new(); picker.custom_minimum_size.y=48; picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 for i in range(Progress.districts.size()): picker.add_item("%02d · %s"%[i+1,Progress.districts[i].name])
 picker.add_theme_constant_override("modulate_arrow",1)
 picker.select(map_district)
 picker.item_selected.connect(func(index): map_district=index; level_map())
 content.add_child(picker)
 var district=map_district
 var info=Progress.districts[district]
 var section=card()
 icon_label(info.name,info.icon,section,21)
 label(info.description,14,section)
 var completed=0
 for id in Progress.data.completed:
  if int(id)>district*20 and int(id)<=(district+1)*20: completed+=1
 label("%d / 20 restored · %d stages in all"%[completed,Progress.levels.size()],14,section)
 var grid=GridContainer.new(); grid.columns=5; grid.add_theme_constant_override("h_separation",6); grid.add_theme_constant_override("v_separation",6); section.add_child(grid)
 for j in range(20):
  var id=district*20+j+1
  var b=button(str(id),func(): open_level(id),grid)
  b.add_theme_font_size_override("font_size",15)
  if id in Progress.data.completed:
   var stars=int(Progress.data.records.get(str(id),{}).get("stars",0))
   b.icon=Icons.get_icon("star_filled" if stars>=2 else "check",Icons.GOLD if stars>=2 else INK); b.expand_icon=true; b.add_theme_constant_override("icon_max_width",12)
   var done=StyleBoxFlat.new(); done.bg_color=Color("f1e3bb") if stars==3 else Color("dce9d9"); done.set_corner_radius_all(12); done.set_content_margin_all(4)
   b.add_theme_stylebox_override("normal",done)
  elif id==Progress.unlocked(): primary(b)
  b.disabled=id>Progress.unlocked()
  b.tooltip_text="Repair %d · %s"%[id,Progress.levels[id-1].name]
 icon_label("Gold tiles mark your best 3-star repairs.","star_filled",null,14,Icons.GOLD)
 label("Mastery is optional: restore, try without hints, then aim for a smooth first run.",14)
func milestones() -> void:
 clear_page("milestones"); header("Little wins, lasting progress","Your milestones")
 icon_label("%d mastery stars collected"%Progress.star_count(),"star_filled",null,18,Icons.GOLD)
 label("Mastery: 1 star for a repair, 2 without hints, 3 on your first Run without hints in a visit. Replay any restored stage to improve.",15)
 for goal in Progress.MILESTONES:
  var section=card()
  icon_label(goal.name,"star" if goal.metric=="stars" else "repairs",section,19)
  var value=Progress.milestone_value(goal)
  var claimed="milestone:"+str(goal.id) in Progress.data.transactions
  label("%d / %d %s · %d coins"%[mini(value,int(goal.target)),int(goal.target),"stars" if goal.metric=="stars" else "repairs",int(goal.coins)],14,section)
  var claim=button("Collected" if claimed else "Collect reward" if value>=int(goal.target) else "Keep repairing",func():
   if Progress.claim_milestone(goal.id): refresh_milestones()
  ,section,"check" if claimed else "coin")
  claim.disabled=claimed or value<int(goal.target)
func open_level(id: int, is_daily: bool=false) -> void:
 daily=is_daily; level=Progress.levels[id-1]
 board=Progress.data.boards.get(str(id),{}).duplicate()
 # A rules update can add walls; preserve all other saved placements and rewards.
 var stale=[]
 for cell in board:
  if level.fixed.has(cell): stale.append(cell)
 for cell in stale: board.erase(cell)
 if not stale.is_empty(): persist_board()
 history.clear(); direction=1; erase=false
 run_attempts=0; hints_taken=0; earned_stars=0
 Telemetry.event("level_start",{"level":id,"daily":daily})
 puzzle_page()
func puzzle_page() -> void:
 clear_page("puzzle")
 header("Daily replay" if daily else "Repair %02d / %d"%[int(level.id),Progress.levels.size()],level.name)
 var recipes: Array=[]
 for delivery in level.deliveries:
  var steps: Array=[("Material %d" if int(level.id)<=5 else "%d")%(int(delivery.lane)+1)]
  for machine in delivery.recipe: steps.append({"cut":"Saw","polish":"Polish","paint":"Tint"}.get(machine,machine))
  steps.append("Bench %d"%(int(delivery.lane)+1)); recipes.append(" → ".join(steps))
 icon_label("\n".join(recipes),"route",null,14)
 checkpoint_tiles.clear()
 var rules: Array=[]
 for delivery in level.deliveries:
  var checks: Array=delivery.get("checkpoints",[])
  var names: Array=[]
  for i in range(checks.size()):
   var marker=(str(int(delivery.lane)+1)+":" if level.deliveries.size()>1 else "")+CHECK_NUMBERS[i]
   checkpoint_tiles[checks[i]]={"label":marker,"lane":int(delivery.lane),"index":i}
   names.append(marker)
  if not names.is_empty(): rules.append(" → ".join(names))
 if not rules.is_empty(): icon_label("Checks: "+"  ·  ".join(rules),"check",null,14)
 if int(level.id)<=3:
  label(["Drag from material 1 to bench 1 to build a route. Tap a belt to turn it.", "Tap an existing conveyor to rotate it. Undo and Reset let you experiment freely.", "Match each numbered material to its bench. Run when your route is connected."][int(level.id)-1],15)
 if int(level.id) in [4,6,21,26,41,61,81]:
  label({4:"Place belts on the checks. Visit them in order before the bench.",26:"Blue edges are machine entrances. Arrows show exits.",6:"The saw is fixed. Guide material in, then follow its exit arrow.",21:"Machine exits are fixed. Follow the recipe order.",41:"1:1 means material 1, check 1. Keep the two routes separate.",61:"T adds a tint. Feed the tinting station, then follow its fixed exit.",81:"Both routes need tint. Check each material’s recipe."}[int(level.id)],14)
 var grid=RouteGrid.new(); grid.columns=6
 route_grid=grid
 grid.route_drawn.connect(draw_route)
 grid.path_changed.connect(preview_route)
 grid.gesture_started.connect(func(): scroll.scroll_deadzone=100000)
 grid.gesture_finished.connect(func():
  scroll.scroll_deadzone=8
  if screen=="puzzle": refresh_board())
 grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 grid.add_theme_constant_override("h_separation",4); grid.add_theme_constant_override("v_separation",4)
 content.add_child(grid)
 for y in range(6):
  for x in range(6):
   var key="%d,%d"%[x,y]
   var b=button("",func():
    if not grid.suppress_tap: edit_cell(key)
   ,grid)
   b.set_meta("cell",key)
   b.custom_minimum_size=Vector2(48,48)
   b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
   b.add_theme_font_size_override("font_size",22)
   cells[key]=b
   var tile: Dictionary=level.fixed.get(key,{})
   if checkpoint_tiles.has(key) or tile.has("entry_dir"):
    var marker=TileMarker.new(); marker.entry_dir=int(tile.get("entry_dir",-1))
    if checkpoint_tiles.has(key):
     marker.checkpoint=checkpoint_tiles[key].label; marker.lane=int(checkpoint_tiles[key].lane)
     b.add_theme_constant_override("outline_size",0)
    b.add_child(marker)
 inventory_label=label("",13)
 var tools=row()
 for i in range(4): tool_buttons.append(button(ARROWS[i],func(): direction=i; erase=false; update_tools(),tools))
 tool_buttons.append(button("Erase",func(): erase=true; update_tools(),tools,"erase"))
 tool_buttons.back().custom_minimum_size.x=96
 var actions=row()
 undo_button=button("Undo",undo,actions,"undo")
 reset_button=button("Reset",confirm_reset,actions,"reset")
 run_button=primary(button("Run",run_puzzle,actions,"play"))
 status=label("Build a route, then press Run.",14)
 var help_row=row()
 button("",how_to_play,help_row,"help").size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
 var used=int(Progress.data.hints.get(str(int(level.id)),0))
 hint_button=button("Hint · "+("free" if used==0 else ("use credit (%d)"%Progress.data.hint_credits if Progress.data.hint_credits>0 else "50 coins")),hint,help_row,"hint")
 
 if int(level.id)>5:
  rewarded_button=button("+1 hint · Watch ad",func():
   Telemetry.event("ad_offer",{"placement":"hint"})
   Ads.show_reward("hint","hint:%s"%Time.get_ticks_usec())
  ,null,"video")
  _ad_changed()
 refresh_board()
 update_tools()
 _resize_board()
func refresh_board() -> void:
 for key in cells:
  var b: Button=cells[key]
  var tile: Dictionary=level.fixed.get(key,{})
  var kind=tile.get("kind","")
  var text="·"; var color=Color("e7e9de")
  b.tooltip_text="Empty tile: place a conveyor"
  if kind=="source": text="%d%s"%[int(tile.lane)+1,ARROWS[int(tile.dir)]]; color=Color("f1c986")
  elif kind=="bench": text="⌂%d"%(int(tile.lane)+1); color=Color("b4d6c0")
  elif kind=="cut": text="S"+ARROWS[int(tile.dir)]; color=Color("e8ba99")
  elif kind=="polish": text="P"+ARROWS[int(tile.dir)]; color=Color("c5bfd9")
  elif kind=="paint": text="T"+ARROWS[int(tile.dir)]; color=Color("e4b6c7")
  elif kind=="obstacle": text="▧"; color=Color("d3d2c6")
  elif board.has(key): text=ARROWS[int(board[key])]; color=Color("c9ded3")
  b.text=text
  if checkpoint_tiles.has(key):
   b.add_theme_font_size_override("font_size",20)
   b.tooltip_text="Material %d · Checkpoint %d · Place a belt here"%[int(checkpoint_tiles[key].lane)+1,int(checkpoint_tiles[key].index)+1]
   if not board.has(key): color=Color("dce9e4")
  if kind!="": b.tooltip_text={"source":"Material source", "bench":"Delivery bench", "cut":"Saw: fixed exit direction", "polish":"Polish: fixed exit direction", "obstacle":"Blocked tile", "paint":"Tint: fixed exit direction"}.get(kind,kind)
  elif board.has(key): b.tooltip_text="Conveyor: tap to rotate"
  var s=StyleBoxFlat.new(); s.bg_color=color; s.set_corner_radius_all(9)
  if checkpoint_tiles.has(key):
   s.content_margin_top=22; s.content_margin_bottom=0
   s.content_margin_left=4; s.content_margin_right=4
  s.border_color=Color("284c42") if Progress.data.settings.contrast else color.darkened(0.1)
  s.set_border_width_all(2 if Progress.data.settings.contrast else 1)
  b.add_theme_stylebox_override("normal",s)
  var hover=s.duplicate(); hover.bg_color=color.lightened(0.06); hover.border_color=Color("789d7c")
  b.add_theme_stylebox_override("hover",hover)
  var pressed=s.duplicate(); pressed.bg_color=color.darkened(0.08)
  b.add_theme_stylebox_override("pressed",pressed)
  b.modulate=Color.WHITE
 if is_instance_valid(undo_button): undo_button.disabled=history.is_empty() or running
 if is_instance_valid(reset_button): reset_button.disabled=board.is_empty() or running
 if is_instance_valid(run_button): run_button.disabled=running
 if is_instance_valid(hint_button):
  var used=int(Progress.data.hints.get(str(int(level.id)),0))
  hint_button.text="Hint · "+("free" if used==0 else ("use credit (%d)"%Progress.data.hint_credits if Progress.data.hint_credits>0 else "50 coins"))
 var legend=""
 for tile in level.fixed.values():
  if tile.kind=="cut" and not "S saw" in legend: legend+="  ·  S saw"
  if tile.kind=="polish" and not "P polish" in legend: legend+="  ·  P polish"
  if tile.kind=="paint" and not "T tint" in legend: legend+="  ·  T tint"
 inventory_label.text=("USE ALL BELTS  %d / %d" if level.get("exact_inventory",false) else "BELTS  %d / %d")%[board.size(),int(level.inventory)]+legend
func edit_cell(key: String) -> void:
 if running: return
 if level.fixed.has(key):
  inspect_tile(key); return
 if erase and not board.has(key): return
 if not board.has(key) and not erase and board.size()>=int(level.inventory):
  status.text="All conveyors are in use. Erase one or try Undo."; return
 history.append(board.duplicate())
 if erase: board.erase(key)
 elif board.has(key): board[key]=(int(board[key])+1)%4
 else: board[key]=direction
 persist_board(); refresh_board()
 if Progress.data.settings.haptics and OS.get_name()=="Android": Input.vibrate_handheld(12)
func undo() -> void:
 if running or history.is_empty(): return
 board=history.pop_back(); persist_board(); refresh_board()
func persist_board() -> void:
 Progress.data.boards[str(int(level.id))]=board.duplicate(); Progress.save()
func hint() -> void:
 if running: return
 var id=str(int(level.id)); var used=int(Progress.data.hints.get(id,0))
 if used>0 and Progress.data.hint_credits<=0 and Progress.data.coins<50: status.text="You need 50 coins. Keep exploring or use an optional ad."; return
 var target=""
 for key in level.solution:
  if int(board.get(key,-1))!=int(level.solution[key]): target=key; break
 if target.is_empty(): status.text="Your route is ready. Press Run!"; return
 history.append(board.duplicate())
 hints_taken+=1
 if used>0:
  if Progress.data.hint_credits>0: Progress.data.hint_credits-=1
  else: Progress.data.coins-=50
 Progress.data.hints[id]=used+1
 # Remove a misplaced surplus piece if inventory is full.
 if not board.has(target) and board.size()>=int(level.inventory):
  for key in board.keys():
   if not level.solution.has(key): board.erase(key); break
 board[target]=int(level.solution[target]); persist_board(); refresh_board()
 cells[target].modulate=Color("f5c270")
 status.text="A helpful placement is highlighted. Follow the machine order."
 coin_label.text="%d coins"%Progress.data.coins
 Telemetry.event("hint",{"level":int(level.id),"free":used==0})
func run_puzzle() -> void:
 if running: return
 running=true
 run_attempts+=1
 refresh_board()
 var token=run_id
 var result=Puzzle.simulate(level,board)
 for trail in result.trails:
  for key in trail:
   if token!=run_id: return
   if cells.has(key): cells[key].modulate=Color("f4ca83")
   await get_tree().create_timer(0.02 if Progress.data.settings.reduced_motion else 0.12).timeout
 if token!=run_id: return
 running=false
 refresh_board()
 status.text=result.message
 if not result.ok:
  if cells.has(result.cell): cells[result.cell].modulate=Color("ed927a")
  Telemetry.event("level_retry",{"level":int(level.id)})
  return
 completed_first=Progress.complete(int(level.id),daily)
 earned_stars=0 if daily else Progress.record_clear(int(level.id),run_attempts,hints_taken)
 Telemetry.event("level_complete",{"level":int(level.id),"daily":daily})
 if int(level.id)==3: Telemetry.event("tutorial_complete")
 chime()
 completion()
func chime() -> void:
 if not Progress.data.settings.sound: return
 var wav=AudioStreamWAV.new(); wav.mix_rate=22050; wav.format=AudioStreamWAV.FORMAT_16_BITS
 var samples=PackedByteArray(); samples.resize(11025*2)
 for i in range(11025):
  var sample=int(sin(float(i)*TAU*(660.0 if i<5500 else 880.0)/22050.0)*4000*(1.0-float(i)/11025))
  samples.encode_s16(i*2,sample)
 wav.data=samples; tone.stream=wav; tone.play()
func completion() -> void:
 var district=int(level.district)
 var count=Progress.project_parts(district)
 var project_name: String=Progress.districts[district].project
 clear_page("completion"); header("Daily replay complete" if daily else "Repair %02d complete"%int(level.id),project_name)
 var celebration=card()
 var repair=Repair.new(); repair.district=district; repair.completed_parts=count; repair.animate_new_part=completed_first and not daily; celebration.add_child(repair)
 if count==20:
  icon_label("20 / 20 parts · Project complete!","check",celebration,16)
 elif completed_first and not daily:
  var piece: Dictionary=repair.parts[maxi(0,count-1)]
  label("%d / 20 parts · %s"%[count,piece.name],14,celebration)
 else:
  label("%d / 20 parts · %s"%[count,"Daily replays keep your project progress." if daily else "Complete new repairs to add a part."],14,celebration)
 var bar=ProgressBar.new(); bar.max_value=20; bar.value=count; bar.show_percentage=false; bar.custom_minimum_size.y=6
 var track=StyleBoxFlat.new(); track.bg_color=Color("e4e8dc"); track.set_corner_radius_all(3)
 var fill=track.duplicate(); fill.bg_color=Color("789d7c")
 bar.add_theme_stylebox_override("background",track); bar.add_theme_stylebox_override("fill",fill); celebration.add_child(bar)
 if not daily:
  var stars_row=row(celebration)
  for i in range(3):
   var star=TextureRect.new(); star.texture=Icons.get_icon("star_filled" if i<earned_stars else "star",Icons.GOLD if i<earned_stars else Color("b5beb1"))
   star.custom_minimum_size=Vector2(26,26); star.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; star.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; stars_row.add_child(star)
  label("%d / 3 mastery"%earned_stars,15,stars_row).autowrap_mode=TextServer.AUTOWRAP_OFF
 icon_label("100 coins earned" if completed_first else "Replay complete · Progress saved","coin" if completed_first else "check",celebration,15)
 if daily or int(level.id)==Progress.levels.size():
  if int(level.id)==Progress.levels.size() and not daily: label("All %d repairs complete. Enjoy your town!"%Progress.levels.size(),21)
  primary(button("Return to town",home,null,"town"))
 else:
  primary(button("Next repair",func(): Ads.next_repair(completed_first,int(level.id),func(): open_level(int(level.id)+1)),null,"play"))
  button("Visit your town",home,null,"town")
 if completed_first and not daily and int(level.id)>5:
  rewarded_button=button("+100 coins · Watch ad",func():
   Telemetry.event("ad_offer",{"placement":"double"})
   Ads.show_reward("double","double:%d"%int(level.id))
  ,null,"video")
  _ad_changed()
func refresh_shop() -> void:
 var position=scroll.scroll_vertical
 shop()
 if page_tween!=null: page_tween.kill()
 content.modulate.a=1
 scroll.set_deferred("scroll_vertical",position)
func shop() -> void:
 clear_page("shop"); header("Small details, your own style","Decorate your town")
 var town=Town.new(); town.restored=Progress.data.completed.size(); town.decorations=Progress.visible_decorations(); town.owned=Progress.data.owned.size(); town.preview=preview; content.add_child(town)
 if not preview_item.is_empty():
  if not preview_item in town.decorations: town.decorations.append(preview_item)
  icon_label("Previewing · buy below to keep it","eye",null,14)
  button("Clear preview",func(): preview_item=""; shop(),null,"reset")
 label("YOUR COLLECTION · %d / 9 OWNED"%Progress.data.owned.size(),13)
 var names=["Flower boxes","Garden pots","Street planters","Reading bench","Market lights","Workshop sign","Courtyard garden","Clock garland","Festival flowers"]
 for i in range(9):
  var id="%d_%d"%[i/3,i%3]; var price=[300,600,1000][i%3]
  var bought=id in Progress.data.owned
  var item=card()
  icon_label(names[i],["flower","flower","flower","town","spark","saw","flower","calendar","flower"][i],item,19)
  if bought:
   var hidden=id in Progress.data.hidden_decorations
   label("Owned · Hidden" if hidden else "Owned · In your town",14,item)
   button("Show in town" if hidden else "Hide from town",func(): Progress.toggle_decoration(id); refresh_shop(),item,"eye" if hidden else "hidden")
  else:
   label("%d coins"%price,14,item)
   var actions=row(item)
   button("Preview",func(): preview_item=id; shop(),actions,"eye")
   var buy=button("Buy",func():
    if Progress.purchase(id,price): preview_item=""; Telemetry.event("decoration_purchase",{"item":id}); refresh_shop()
   ,actions,"bag")
   buy.disabled=Progress.data.coins<price
   if buy.disabled: buy.tooltip_text="%d more coins needed"%(price-Progress.data.coins)
 if Progress.unlocked()>5:
  rewarded_button=button("Flower preview · Watch ad",func(): Ads.show_reward("preview","preview:%s"%Time.get_ticks_usec()),null,"video")
  _ad_changed()
func settings() -> void:
 clear_page("settings"); header("Make yourself comfortable","Settings")
 var play=card()
 icon_label("Play your way","settings",play,20)
 for option in ["sound","haptics","reduced_motion","contrast"]:
  var r=row(play)
  icon_label({"sound":"Repair sounds","haptics":"Gentle haptics","reduced_motion":"Reduced motion","contrast":"Stronger contrast"}[option],{"sound":"sound","haptics":"haptics","reduced_motion":"motion","contrast":"contrast"}[option],r,16).get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
  var c=CheckButton.new(); c.custom_minimum_size=Vector2(64,48)
  c.tooltip_text={"sound":"Repair sounds","haptics":"Gentle haptics","reduced_motion":"Reduced motion","contrast":"Stronger contrast"}[option]
  c.button_pressed=Progress.data.settings[option]
  c.toggled.connect(func(value): Progress.data.settings[option]=value; Progress.save())
  r.add_child(c)
 var privacy=card()
 icon_label("Privacy & help","shield",privacy,20)
 label("Your progress stays on this device.",15,privacy)
 var policy_url: String=ProjectSettings.get_setting("gameplay/privacy_policy_url","")
 if policy_url.begins_with("https://"): button("Privacy policy",func(): OS.shell_open(policy_url),privacy,"shield")
 if Ads.privacy_required(): button("Advertising choices",func(): Ads.privacy(),privacy,"settings")
 button("How to play",how_to_play,privacy,"help")
 label("Rewarded ads are optional. Town banners and occasional ads between repairs support the workshop.",14,privacy)
 label("Pocket Workshop · 0.4.0",13)
 if ProjectSettings.get_setting("gameplay/ads/test_tools",false):
  button("Ad diagnostics · Test build",ad_diagnostics,null,"settings")
func _ad_changed() -> void:
 if not is_instance_valid(rewarded_button): return
 if not rewarded_button.has_meta("offer_text"): rewarded_button.set_meta("offer_text",rewarded_button.text)
 var collected=screen=="completion" and "double:%d"%int(level.id) in Progress.data.transactions
 rewarded_button.disabled=not Ads.available() or collected
 if collected:
  rewarded_button.text="Bonus collected"; rewarded_button.icon=Icons.get_icon("check")
 else:
  var offer: String=rewarded_button.get_meta("offer_text")
  rewarded_button.text=offer if Ads.available() else offer.replace("Watch ad","Loading ad" if Ads.loading else "Ad unavailable")
 rewarded_button.tooltip_text="Optional reward" if Ads.available() else "Ad unavailable. Keep playing and try again later."
func _ad_result(placement: String, earned: bool) -> void:
 if earned:
  if not is_instance_valid(coin_label): return
  coin_label.text="%d coins"%Progress.data.coins
  if placement=="hint" and screen=="puzzle": hint()
  elif placement=="preview": preview=true; shop()
  elif placement=="double" and is_instance_valid(rewarded_button): rewarded_button.text="200 coins collected ✓"; rewarded_button.disabled=true
 elif screen=="puzzle": status.text="No reward received. You can keep playing."
func _banner_height(pixels: int) -> void:
 var window=DisplayServer.window_get_size()
 var ratio=get_viewport_rect().size.y/maxf(1,window.y)
 var bottom=0
 if OS.get_name()=="Android": bottom=maxi(0,window.y-DisplayServer.get_display_safe_area().end.y)
 margin.add_theme_constant_override("margin_bottom",20+int((pixels+bottom)*ratio))

func _resize_board() -> void:
 for cell in cells.values():
  cell.custom_minimum_size.y=maxf(48,(get_viewport_rect().size.x-60)/6)

func update_tools() -> void:
 for i in range(tool_buttons.size()):
  var selected=(i==4 and erase) or (i==direction and not erase)
  tool_buttons[i].toggle_mode=true; tool_buttons[i].button_pressed=selected
  var style=StyleBoxFlat.new(); style.bg_color=Color("f1d59c"); style.border_color=Color("b48b42"); style.set_border_width_all(2); style.set_corner_radius_all(14); style.set_content_margin_all(8)
  tool_buttons[i].add_theme_stylebox_override("pressed",style)
 if running: return
 if is_instance_valid(status): status.text="Erase selected · Tap a belt to remove it." if erase else "Drag to connect · Tap a belt to turn it."

func confirm_reset() -> void:
 if running or board.is_empty(): return
 var dialog=ConfirmationDialog.new(); dialog.dialog_text="Clear this route? You can Undo afterwards."
 var token=run_id
 dialog.confirmed.connect(func():
  if token!=run_id or running: return
  history.append(board.duplicate()); board.clear(); persist_board(); refresh_board())
 dialog.confirmed.connect(dialog.queue_free); dialog.canceled.connect(dialog.queue_free)
 add_child(dialog); dialog.popup_centered()

func how_to_play() -> void:
 var dialog=AcceptDialog.new(); dialog.title="How to play"
 dialog.dialog_text="Drag across neighboring tiles to build a route. Undo removes the whole stroke.\n\nTap to place or turn a belt. Erase removes it.\n\nMatch each material to its bench. Visit its numbered checks in order (material:check for paired routes). Use every belt, with no unused pieces.\n\nS = saw, P = polish, T = tint. Follow the recipe. Blue edge = entrance; arrow = exit.\n\nTap machines for help. Retries are free. Your first hint per stage is free. Stars are optional."
 dialog.get_label().autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 dialog.get_label().custom_minimum_size.x=260
 dialog.min_size=Vector2i(300,360)
 dialog.confirmed.connect(dialog.queue_free); dialog.canceled.connect(dialog.queue_free)
 add_child(dialog); dialog.popup_centered()

func ad_diagnostics() -> void:
 clear_page("diagnostics"); header("Closed testing only","Ad diagnostics")
 label("Native plugin: "+str(Engine.has_singleton("PoingGodotAdMobConsentInformation")))
 label("Ads initialized: %s · fullscreen: %s"%[Ads.initialized,Ads.full_screen])
 label("Rewarded ready: %s · Interstitial ready: %s"%[Ads.available(),Ads.interstitial!=null])
 for format in ["rewarded","banner","interstitial"]:
  label(format+": "+str(ProjectSettings.get_setting("gameplay/ads/"+format+"_android_unit_id")),13)
 button("Load rewarded",func(): Ads._load())
 button("Show rewarded · no gameplay reward",func(): Ads.show_reward("diagnostic","diagnostic:%s"%Time.get_ticks_usec()))
 button("Load interstitial",func(): Ads.load_interstitial())
 button("Show interstitial",func(): Ads.show_interstitial(ad_diagnostics))
 button("Load banner",func(): Ads.load_banner())
 button("Show test banner",func():
  if Ads.banner!=null: Ads.banner.show(); _banner_height(Ads.banner.get_height_in_pixels()))
 button("Refresh status",ad_diagnostics)
 label("\n".join(Ads.diagnostics),14)
 label("Desktop does not simulate successful native ads. Verify Test Ad labels on Android.",14)

func _notification(what: int) -> void:
 if what==NOTIFICATION_WM_GO_BACK_REQUEST:
  if screen!="home": home()

 if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST: Progress.save()

func _exit_tree() -> void:
 if is_instance_valid(tone):
  tone.stop(); tone.stream=null

func inspect_tile(key: String) -> void:
 var tile: Dictionary=level.fixed[key]
 var kind: String=tile.kind
 if kind=="obstacle": status.text="Blocked tile · Build your route around it."
 elif kind=="bench": status.text="Bench %d · Deliver material %d here."%[int(tile.lane)+1,int(tile.lane)+1]
 elif kind=="source": status.text="Material %d · Fixed exit %s"%[int(tile.lane)+1,ARROWS[int(tile.dir)]]
 else:
  var machine: String={"cut":"Saw","polish":"Polish","paint":"Tint"}.get(kind,kind)
  status.text="%s · Enter from %s (blue edge), exit %s"%[machine,["below","left","above","right"][int(tile.entry_dir)],ARROWS[int(tile.dir)]] if tile.has("entry_dir") else "%s · Any entry, fixed exit %s"%[machine,ARROWS[int(tile.dir)]]
 cells[key].modulate=Color("f3d49e")
func draw_route(path: Array) -> void:
 if running or path.size()<2: return
 for i in range(path.size()):
  if not cells.has(path[i]): return
  if level.fixed.get(path[i],{}).get("kind","")=="obstacle":
   status.text="That tile is blocked. Draw around it."; return
  if i>0:
   var delta=Puzzle.pos(path[i])-Puzzle.pos(path[i-1])
   if absi(delta.x)+absi(delta.y)!=1: return
 var proposed=board.duplicate()
 for i in range(path.size()):
  var cell: String=path[i]
  if not cells.has(cell): return
  if level.fixed.has(cell): continue
  if erase:
   proposed.erase(cell); continue
  if i==path.size()-1 and board.has(cell): continue
  var from=Puzzle.pos(path[i if i<path.size()-1 else i-1])
  var to=Puzzle.pos(path[i+1 if i<path.size()-1 else i])
  if abs(from.x-to.x)+abs(from.y-to.y)!=1: return
  proposed[cell]=Puzzle.STEPS.find(to-from)
 if proposed==board: return
 if proposed.size()>int(level.inventory):
  status.text="Not enough belts for that stroke. Shorten it or erase a few."; return
 history.append(board.duplicate()); board=proposed
 persist_board(); refresh_board()
 status.text="Route placed · Undo removes the whole stroke."
 if Progress.data.settings.haptics and OS.get_name()=="Android": Input.vibrate_handheld(12)

func preview_route(path: Array) -> void:
 if running: return
 for cell in cells: cells[cell].modulate=Color("f3d49e") if cell in path else Color.WHITE
 status.text="Release to build · Undo removes the whole stroke."

func refresh_milestones() -> void:
 var position=scroll.scroll_vertical
 milestones()
 if page_tween!=null: page_tween.kill()
 content.modulate.a=1
 scroll.set_deferred("scroll_vertical",position)
