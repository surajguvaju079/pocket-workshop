extends Control
const Icons = preload("res://scripts/ui_icons.gd")
const TileMarker = preload("res://scripts/tile_marker.gd")
const CHECK_NUMBERS = ["1","2","3","4","5","6","7","8","9","10"]
const RouteTracks = preload("res://scripts/route_tracks.gd")
const BoardView = preload("res://scripts/board_view.gd")
const RouteGrid = preload("res://scripts/route_grid.gd")
const Puzzle = preload("res://scripts/puzzle.gd")
const Repair = preload("res://scripts/repair.gd")
const Art = preload("res://scripts/game_art.gd")
const JourneyMap = preload("res://scripts/journey_map.gd")
const Town = preload("res://scripts/town.gd")
const INK = Color("234b44")
const DIRECTION_NAMES = ["up","right","down","left"]
var margin: MarginContainer
var shell: Control
var map_hud: VBoxContainer
var journey_canvas: Control
var dock: VBoxContainer
var hint_reward_button: Button
var coach: VBoxContainer
var deferred_insets := Vector2i.ZERO
var scroll: ScrollContainer
var erase_button: Button
var run_button: Button
var hint_button: Button
var map_district := -1
var track_renderer: Node2D
var board_view: ScrollContainer
var route_grid: GridContainer
var run_attempts := 0
var hints_taken := 0
var earned_stars := 0
var page_tween: Tween
var preview_item := ""
var content: VBoxContainer
var level: Dictionary
var board: Dictionary = {}
var cells: Dictionary = {}
var checkpoint_tiles: Dictionary = {}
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
 shell=Control.new(); margin.add_child(shell)
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 shell.add_child(scroll)
 scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 map_hud=VBoxContainer.new(); map_hud.add_theme_constant_override("separation",6); map_hud.visible=false; shell.add_child(map_hud)
 map_hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
 map_hud.minimum_size_changed.connect(func(): _layout_controls.call_deferred())
 content=VBoxContainer.new()
 content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 content.add_theme_constant_override("separation",12)
 scroll.add_child(content)
 dock=VBoxContainer.new(); dock.visible=false; dock.add_theme_constant_override("separation",6); shell.add_child(dock)
 dock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
 dock.minimum_size_changed.connect(func(): _layout_controls.call_deferred())
 tone=AudioStreamPlayer.new(); add_child(tone)
 if OS.get_name()=="Android":
  var safe=DisplayServer.get_display_safe_area()
  var pixels=DisplayServer.window_get_size()
  if pixels.y>0:
   var ratio=get_viewport_rect().size.y/float(pixels.y)
   margin.add_theme_constant_override("margin_top",maxi(20,int(safe.position.y*ratio)))
   margin.add_theme_constant_override("margin_bottom",maxi(20,int((pixels.y-safe.end.y)*ratio)))
 Ads.banner_insets_changed.connect(_banner_insets)
 get_viewport().size_changed.connect(func(): _resize_board(); Ads.resize_banner())
 Ads.changed.connect(_ad_changed)
 Ads.result.connect(_ad_result)
 if int(Progress.data.tutorial_step)<7: resume_training()
 else: home()
func clear_page(name: String) -> void:
 run_id+=1
 running=false
 screen=name
 hint_reward_button=null; coach=null
 route_grid=null; board_view=null; track_renderer=null; journey_canvas=null
 for child in map_hud.get_children():
  map_hud.remove_child(child); child.queue_free()
 map_hud.visible=name=="map"
 for child in dock.get_children():
  dock.remove_child(child); child.queue_free()
 dock.visible=name=="puzzle"
 _layout_controls.call_deferred()
 content.add_theme_constant_override("separation",6 if name=="puzzle" else 12)
 Ads.set_context(name)
 scroll.scroll_deadzone=8
 scroll.scroll_vertical=0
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
 b.mouse_filter=Control.MOUSE_FILTER_PASS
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
 panel.mouse_filter=Control.MOUSE_FILTER_PASS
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
 icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
 icon.custom_minimum_size=Vector2(20,20); icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 r.add_child(icon)
 var l=label(text,font_size,r); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 return l
func header(kicker: String, title: String, parent: Node=null) -> void:
 var r=row(parent)
 if screen=="home":
  var settings_button=button("",settings,r,"settings"); settings_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN; settings_button.tooltip_text="Settings"
 else:
  var back_button=button("" if screen=="puzzle" else "Town",home,r,"back")
  back_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN; back_button.custom_minimum_size.x=48 if screen=="puzzle" else 88
 var spacer=Control.new(); spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL; r.add_child(spacer)
 var purse=PanelContainer.new(); purse.mouse_filter=Control.MOUSE_FILTER_PASS; var style=StyleBoxFlat.new(); style.bg_color=Color("eee5cb"); style.set_corner_radius_all(24); style.set_content_margin_all(10)
 purse.add_theme_stylebox_override("panel",style); r.add_child(purse)
 coin_label=icon_label("%d coins"%Progress.data.coins,"coin",purse,15)
 coin_label.autowrap_mode=TextServer.AUTOWRAP_OFF
 if screen!="puzzle":
  var eyebrow=label(kicker.to_upper(),13,parent); eyebrow.visible=parent==null; eyebrow.add_theme_color_override("font_color",Color("587466"))
  label(title,26 if parent!=null else 30,parent)
 else:
  var title_row=row()
  var name_label=label(title,21,title_row); name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  name_label.autowrap_mode=TextServer.AUTOWRAP_OFF; name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS; name_label.clip_text=true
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
 var next=Progress.next_stage()
 var next_area=int((next-1)/20)
 if Progress.data.completed.size()==Progress.levels.size():
  primary(button("Revisit your workshops",open_workshops,null,"repairs"))
 else:
  primary(button("Continue training" if int(Progress.data.tutorial_step)<7 else "Next area · "+str(Progress.districts[next_area].name) if not Progress.area_open(next_area) else "Start repairing" if Progress.data.completed.is_empty() else "Continue repair %02d"%next,func():
   if int(Progress.data.tutorial_step)<7: resume_training()
   elif not Progress.area_open(next_area): area_gate(next_area)
   else: show_journey()
  ,null,"play"))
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
 button("Projects",projects,extras,"repairs")
 icon_label("No timers. Unlimited retries.","shield",null,13)
func open_workshops() -> void:
 map_district=mini(Progress.data.areas_unlocked.size()-1,int((Progress.next_stage()-1)/20))
 level_map()
func show_journey(arrival_from: int=-1) -> void:
 map_district=mini(Progress.districts.size()-1,int((Progress.next_stage()-1)/20))
 level_map(arrival_from)
func level_map(arrival_from: int=-1) -> void:
 if map_district<0: map_district=mini(Progress.districts.size()-1,int((Progress.next_stage()-1)/20))
 if not Progress.area_open(map_district): area_gate(map_district); return
 clear_page("map"); header("Your repair journey",Progress.districts[map_district].name,map_hud)
 var picker=OptionButton.new(); picker.custom_minimum_size.y=48; picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 picker.fit_to_longest_item=false; picker.clip_text=true; picker.add_theme_font_size_override("font_size",15)
 for i in range(Progress.districts.size()): picker.add_item("%02d · %s%s"%[i+1,Progress.districts[i].name,"" if Progress.area_open(i) else " · Locked"])
 picker.select(map_district)
 picker.item_selected.connect(func(index): map_district=index; level_map())
 map_hud.add_child(picker)
 var parts=Progress.project_parts(map_district)
 icon_label("%d / 20 repairs · %d / 60 stars"%[parts,Progress.area_stars(map_district)],"star_filled",map_hud,14,Icons.GOLD)
 var route=JourneyMap.new(); journey_canvas=route
 route.district_count=Progress.districts.size(); route.district=map_district; route.current=Progress.unlocked(); route.completed=Progress.data.completed.duplicate(); route.records=Progress.data.records.duplicate(true)
 route.arrival_from=arrival_from; route.reduced_motion=Progress.data.settings.reduced_motion
 route.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 route.stage_selected.connect(open_level)
 route.gate_selected.connect(func(index):
  if index>=Progress.districts.size(): home()
  else: area_gate(index))
 content.add_child(route)
 var focus_id=clampi(Progress.unlocked(),map_district*20+1,(map_district+1)*20)
 _focus_journey.call_deferred(route,focus_id)
func _focus_journey(route: Control, id: int) -> void:
 await get_tree().process_frame
 if screen!="map" or not is_instance_valid(route) or route!=journey_canvas: return
 _layout_controls()
 scroll.scroll_vertical=maxi(0,int(route.point(id-map_district*20-1).y-scroll.size.y*0.55))
func area_gate(index: int) -> void:
 if index<1 or index>=Progress.districts.size(): return
 if Progress.area_open(index): map_district=index; level_map(); return
 clear_page("gate"); header("A new corner of town",Progress.districts[index].name)
 var ready=Progress.area_ready(index)
 var section=card()
 section.add_child(Art.sprite("building-%d"%index,Vector2(160,90)))
 icon_label("Ready for a new workshop?" if ready else "Finish the previous workshop","lock",section,21)
 label(Progress.districts[index].description,15,section)
 if not ready: label("Restore all 20 parts in %s to reach this gate."%Progress.districts[index-1].name,15,section)
 var stars=Progress.area_stars(index-1)
 icon_label("%d / %d mastery stars in the previous area"%[stars,Progress.AREA_STARS],"star_filled",section,14,Icons.GOLD)
 if ready:
  label("Choose coins or mastery. Open once; keep your stars.",15)
  var pay=primary(button("Open area · %d coins"%Progress.AREA_COST,func():
   if Progress.unlock_area(index): map_district=index; level_map()
  ,null,"coin"))
  pay.disabled=Progress.data.coins<Progress.AREA_COST
  var mastery=button("Open with %d stars"%Progress.AREA_STARS,func():
   if Progress.unlock_area(index,true): map_district=index; level_map()
  ,null,"star_filled")
  mastery.disabled=stars<Progress.AREA_STARS
  if pay.disabled and mastery.disabled: label("Replay repairs to improve your stars, claim milestones, or return for a daily coin reward.",14)
 else:
  label("Area entry: %d coins or %d mastery stars from the previous workshop."%[Progress.AREA_COST,Progress.AREA_STARS],15)
 button("Back to your journey",func(): map_district=mini(index-1,Progress.data.areas_unlocked.size()-1); level_map(),null,"back")
 button("Milestones & coins",milestones,null,"coin")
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
 if id<1 or id>Progress.levels.size(): return
 if not Progress.area_open(int((id-1)/20)):
  area_gate(int((id-1)/20)); return
 daily=is_daily; level=Progress.levels[id-1]
 board=Progress.data.boards.get(str(id),{}).duplicate()
 # A rules update can add walls; preserve all other saved placements and rewards.
 var stale=[]
 for cell in board:
  if level.fixed.has(cell): stale.append(cell)
 for cell in stale: board.erase(cell)
 if not stale.is_empty(): persist_board()
 erase=false
 if training_here() and int(Progress.data.tutorial_step)==3 and not board.has("1,1"): Progress.training_step(4)
 run_attempts=0; hints_taken=0; earned_stars=0
 Telemetry.event("level_start",{"level":id,"daily":daily})
 puzzle_page()
func puzzle_page() -> void:
 clear_page("puzzle")
 if int(level.size)>6: content.add_theme_constant_override("separation",4)
 header("Daily replay" if daily else "Repair %02d / %d"%[int(level.id),Progress.levels.size()],level.name)
 var recipes: Array=[]
 for delivery in level.deliveries:
  var steps: Array=[Puzzle.source_label(int(delivery.lane))]
  for machine in delivery.recipe:
   var names={"cut":"S","polish":"P","paint":"T"} if int(level.size)>6 else {"cut":"Saw","polish":"Polish","paint":"Tint"}
   steps.append(names.get(machine,machine))
  steps.append(Puzzle.target_label(int(delivery.lane))); recipes.append(" → ".join(steps))
 var recipe_box=GridContainer.new(); recipe_box.columns=2 if level.deliveries.size()>3 else 1; recipe_box.add_theme_constant_override("v_separation",0); recipe_box.add_theme_constant_override("h_separation",8); content.add_child(recipe_box)
 for i in range(recipes.size()):
  var recipe=icon_label(recipes[i],"route",recipe_box,14,RouteTracks.dark(int(level.deliveries[i].lane)))
  recipe.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
 checkpoint_tiles.clear()
 var rules: Array=[]
 for delivery in level.deliveries:
  var checks: Array=delivery.get("checkpoints",[])
  var names: Array=[]
  for i in range(checks.size()):
   var marker=(Puzzle.source_label(int(delivery.lane))+":" if level.deliveries.size()>1 else "")+CHECK_NUMBERS[i]
   checkpoint_tiles[checks[i]]={"label":marker,"lane":int(delivery.lane),"index":i}
   names.append(marker)
  if not names.is_empty(): rules.append(" → ".join(names))
 if not rules.is_empty(): icon_label("Checks: "+"  ·  ".join(rules),"check",null,14)
 if training_here():
  coach=card(); coach.add_theme_constant_override("separation",4); update_coach()
 elif int(level.id)<=3:
  label(["Draw a light track from A to a. Tap a segment to turn it.", "Tap a segment to turn it. Use Erase to remove tracks and redraw.", "Match each uppercase source to its lowercase target. Run when your route is connected."][int(level.id)-1],15)
 if int(level.id) in [4,6,21,26,41,61,81,101,121,141,161,181,191]:
  label({101:"Plan the entire route before placing tracks. Each entrance matters.",121:"Two recipes share a small space. Plan both before committing.",141:"Follow every numbered check and blue entrance in order.",161:"Three materials, three benches. Each route has its own numbered checks.",181:"Four colours: connect A–D to a–d. Keep the routes separate.",191:"Five colours: connect A–E to a–e. Plan around the blocked tiles.",4:"Place track segments on the checks. Visit them in order before the bench.",26:"Blue edges are machine entrances. Coloured sockets show exits.",6:"The saw is fixed. Guide material in, then follow its coloured outlet.",21:"Machine outlets are fixed. Follow the recipe order.",41:"A:1 means source A, check 1. Keep the two routes separate.",61:"T adds a tint. Feed the tinting station, then follow its fixed outlet.",81:"Both routes need tint. Check each material’s recipe."}[int(level.id)],14)
 if int(level.size)>6: label("%d × %d · Pinch to zoom · Two fingers to move"%[int(level.size),int(level.size)],13)
 var grid=RouteGrid.new(); grid.columns=int(level.size)
 route_grid=grid
 grid.route_drawn.connect(draw_route)
 grid.path_changed.connect(preview_route)
 grid.gesture_started.connect(func(): scroll.scroll_deadzone=100000)
 grid.gesture_finished.connect(func():
  scroll.scroll_deadzone=8
  if screen=="puzzle":
   if is_instance_valid(track_renderer): track_renderer.set_preview([])
   if is_instance_valid(status) and status.text.begins_with("Release to "): status.text="Draw matching letters · Tap a segment to turn it."
   refresh_board(); _banner_insets(deferred_insets.x,deferred_insets.y))
 grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 grid.add_theme_constant_override("h_separation",4); grid.add_theme_constant_override("v_separation",4)
 board_view=BoardView.new(); content.add_child(board_view); board_view.add_child(grid)
 grid.board_gesture.connect(board_view.transform_board)
 for y in range(int(level.size)):
  for x in range(int(level.size)):
   var key="%d,%d"%[x,y]
   var b=button("",func():
    if not grid.suppress_tap: edit_cell(key)
   ,grid)
   b.set_meta("cell",key)
   b.custom_minimum_size=Vector2(30,30)
   b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
   b.add_theme_font_size_override("font_size",22)
   cells[key]=b
   var tile: Dictionary=level.fixed.get(key,{})
   if checkpoint_tiles.has(key) or tile.has("entry_dir") or tile.has("dir"):
    var marker=TileMarker.new(); marker.entry_dir=int(tile.get("entry_dir",-1)); marker.exit_dir=int(tile.get("dir",-1)); marker.lane=int(tile.get("lane",0)); marker.z_index=4
    if checkpoint_tiles.has(key):
     marker.checkpoint=checkpoint_tiles[key].label; marker.lane=int(checkpoint_tiles[key].lane)
     b.set_meta("checkpoint",true)
     b.add_theme_constant_override("outline_size",0)
    b.add_child(marker)
 track_renderer=RouteTracks.new(); track_renderer.z_index=2; grid.add_child(track_renderer)
 grid.resized.connect(track_renderer.queue_redraw)
 board_view.configure(grid,cells,int(level.size))
 inventory_label=label("",13,dock if int(level.size)>6 else null)
 var actions=row(dock)
 erase_button=button("Erase",toggle_erase,actions,"erase")
 erase_button.toggle_mode=true; erase_button.tooltip_text="Toggle erasing. Tap again to draw."
 var erase_style=theme.get_stylebox("pressed","Button").duplicate(); erase_style.bg_color=Color("f1d59c"); erase_style.border_color=Color("b48b42"); erase_style.set_border_width_all(2)
 erase_button.add_theme_stylebox_override("pressed",erase_style)
 run_button=primary(button("Run",run_puzzle,actions,"play"))
 var hints=row(dock)
 hint_button=button("Hint · 50 coins",hint,hints,"hint")
 hint_reward_button=button("+1 hint\nWatch ad",watch_hint_ad,hints,"video")
 for state in ["normal","hover","pressed","disabled"]:
  var ad_style=theme.get_stylebox(state,"Button").duplicate()
  ad_style.content_margin_top=6; ad_style.content_margin_bottom=6
  hint_reward_button.add_theme_stylebox_override(state,ad_style)
 for control in [hint_button,hint_reward_button]: control.clip_text=true
 for control in [erase_button,hint_button,hint_reward_button,run_button]:
  control.add_theme_font_size_override("font_size",14)
  control.add_theme_constant_override("icon_max_width",16); control.add_theme_constant_override("h_separation",4)
 status=label("Build a route, then press Run.",13,dock)
 status.custom_minimum_size.y=34; status.max_lines_visible=2
 _layout_controls.call_deferred()

 refresh_board()
 update_tools()
 _resize_board()
func refresh_board() -> void:
 for key in cells:
  var b: Button=cells[key]
  var tile: Dictionary=level.fixed.get(key,{})
  var kind=tile.get("kind","")
  var text="·"; var color=Color("e7e9de")
  b.tooltip_text="Empty tile: draw a track"
  if kind=="source": text=Puzzle.source_label(int(tile.lane)); color=RouteTracks.light(int(tile.lane)).lightened(0.1)
  elif kind=="bench": text=Puzzle.target_label(int(tile.lane)); color=RouteTracks.light(int(tile.lane)).lightened(0.23)
  elif kind=="cut": text="S"; color=Color("e8ba99")
  elif kind=="polish": text="P"; color=Color("c5bfd9")
  elif kind=="paint": text="T"; color=Color("e4b6c7")
  elif kind=="obstacle": text="▧"; color=Color("d3d2c6")
  elif board.has(key): text=""; color=Color("e9eee6")
  b.text=text
  if checkpoint_tiles.has(key):
   b.add_theme_font_size_override("font_size",clampi(int(b.custom_minimum_size.y*0.38),13,30))
   b.tooltip_text="Source %s · Checkpoint %d · Place a track here"%[Puzzle.source_label(int(checkpoint_tiles[key].lane)),int(checkpoint_tiles[key].index)+1]
   if not board.has(key): color=Color("dce9e4")
  if kind!="": b.tooltip_text={"source":"Material source", "bench":"Delivery bench", "cut":"Saw: fixed exit direction", "polish":"Polish: fixed exit direction", "obstacle":"Blocked tile", "paint":"Tint: fixed exit direction"}.get(kind,kind)
  elif board.has(key): b.tooltip_text="Track: tap to turn the outlet"
  var s=StyleBoxFlat.new(); s.bg_color=color; s.set_corner_radius_all(9)
  if checkpoint_tiles.has(key):
   s.content_margin_top=clampf(b.custom_minimum_size.y*0.38,14,24); s.content_margin_bottom=0
   s.content_margin_left=4; s.content_margin_right=4
  s.border_color=Color("284c42") if Progress.data.settings.contrast else color.darkened(0.1)
  s.set_border_width_all(2 if Progress.data.settings.contrast else 1)
  b.add_theme_stylebox_override("normal",s)
  var hover=s.duplicate(); hover.bg_color=color.lightened(0.06); hover.border_color=Color("789d7c")
  b.add_theme_stylebox_override("hover",hover)
  var pressed=s.duplicate(); pressed.bg_color=color.darkened(0.08)
  b.add_theme_stylebox_override("pressed",pressed)
  b.modulate=Color.WHITE
  if training_here() and int(Progress.data.tutorial_step) in [1,2] and key=="1,1":
   s.border_color=Icons.GOLD; s.set_border_width_all(3)
 if is_instance_valid(erase_button):
  erase_button.disabled=running or (training_here() and int(Progress.data.tutorial_step)<3)
  erase_button.set_pressed_no_signal(erase)
  erase_button.text="Erase on" if erase else "Erase"
 if is_instance_valid(run_button): run_button.disabled=running
 if is_instance_valid(hint_button):
  hint_button.text="Hint · credit (%d)"%Progress.data.hint_credits if Progress.data.hint_credits>0 else "Hint · 50 coins"
  hint_button.tooltip_text="Use an ad-earned hint" if Progress.data.hint_credits>0 else "50 coins or complete a rewarded ad"
  hint_button.disabled=running or (Progress.data.hint_credits<=0 and Progress.data.coins<50) or (training_here() and int(Progress.data.tutorial_step)<6)
 _refresh_hint_ad()
 for target in [[erase_button,3],[run_button,5],[hint_button,6]]:
  if is_instance_valid(target[0]) and training_here() and int(Progress.data.tutorial_step)==target[1]:
   var glow=StyleBoxFlat.new(); glow.bg_color=Color("f1d59c"); glow.set_corner_radius_all(14); glow.set_content_margin_all(8); glow.border_color=Icons.GOLD; glow.set_border_width_all(3)
   target[0].add_theme_stylebox_override("normal",glow); target[0].add_theme_color_override("font_color",INK)
  elif is_instance_valid(target[0]):
   target[0].remove_theme_stylebox_override("normal"); target[0].remove_theme_color_override("font_color")
   if target[0]==run_button: primary(run_button)
 if is_instance_valid(track_renderer): track_renderer.sync(level,board,cells)
 var legend=""
 for tile in level.fixed.values():
  if tile.kind=="cut" and not "S saw" in legend: legend+="  ·  S saw"
  if tile.kind=="polish" and not "P polish" in legend: legend+="  ·  P polish"
  if tile.kind=="paint" and not "T tint" in legend: legend+="  ·  T tint"
 inventory_label.text=("USE ALL TRACKS  %d / %d" if level.get("exact_inventory",false) else "TRACKS  %d / %d")%[board.size(),int(level.inventory)]+(legend if int(level.size)<=6 else "")
func edit_cell(key: String) -> void:
 if running: return
 if training_here() and int(Progress.data.tutorial_step)<=3 and (key!="1,1" or int(Progress.data.tutorial_step)==0 or (int(Progress.data.tutorial_step)==3 and not erase)):
  status.text="Follow the guide above, or tap Skip to explore."; return
 if level.fixed.has(key):
  inspect_tile(key); return
 if erase and not board.has(key): return
 if not board.has(key) and not erase and board.size()>=int(level.inventory):
  status.text="All track segments are in use. Erase a segment to redraw it."; return
 var erasing=erase
 if erase: board.erase(key)
 elif board.has(key): board[key]=(int(board[key])+1)%4
 else: board[key]=1
 if erasing and board.is_empty(): erase=false
 persist_board(); refresh_board(); training_event("erase" if erasing else "edit")
 if Progress.data.settings.haptics and OS.get_name()=="Android": Input.vibrate_handheld(12)
func persist_board() -> void:
 Progress.data.boards[str(int(level.id))]=board.duplicate(); Progress.save()
func watch_hint_ad() -> void:
 if running or not Ads.available() or (training_here() and int(Progress.data.tutorial_step)<6): return
 Ads.show_reward("hint","hint:%s"%Time.get_ticks_usec())
func _refresh_hint_ad() -> void:
 if not is_instance_valid(hint_reward_button): return
 hint_reward_button.text="+1 hint\nWatch ad" if Ads.available() else "+1 hint\nAd loading…" if Ads.loading else "+1 hint\nAd unavailable"
 hint_reward_button.disabled=not Ads.available() or running or (training_here() and int(Progress.data.tutorial_step)<6)
 hint_reward_button.tooltip_text="Complete a rewarded ad to earn one hint credit." if Ads.available() else "Keep playing. Ad availability updates automatically."
func hint() -> void:
 if running: return
 var id=str(int(level.id)); var used=int(Progress.data.hints.get(id,0))
 var target=""
 for key in level.solution:
  if int(board.get(key,-1))!=int(level.solution[key]): target=key; break
 if target.is_empty(): status.text="Your route is ready. Press Run!"; return
 if not Progress.spend_hint():
  status.text="A hint costs 50 coins or one completed rewarded ad."; return
 hints_taken+=1
 Progress.data.hints[id]=used+1
 if not board.has(target) and board.size()>=int(level.inventory):
  for key in board.keys():
   if not level.solution.has(key): board.erase(key); break
 board[target]=int(level.solution[target]); persist_board(); refresh_board()
 training_event("hint")
 cells[target].modulate=Color("f5c270")
 status.text="One correct track segment highlighted. Follow the recipe from here."
 coin_label.text="%d coins"%Progress.data.coins
 Telemetry.event("hint",{"level":int(level.id)})
func run_puzzle() -> void:
 if running: return
 if training_here() and int(Progress.data.tutorial_step)<5:
  status.text="Try the guided move above, or Skip to play your way."; return
 running=true
 run_attempts+=1
 refresh_board()
 var token=run_id
 var result=Puzzle.simulate(level,board)
 if is_instance_valid(track_renderer): track_renderer.clear_flow()
 for i in range(result.trails.size()):
  if token!=run_id: return
  var trail: Array=result.trails[i]
  var duration=maxf(0.02,float(trail.size())*(0.02 if Progress.data.settings.reduced_motion else 0.12))
  if is_instance_valid(track_renderer): track_renderer.start_flow(trail,int(level.deliveries[i].lane),duration,Progress.data.settings.reduced_motion)
  await get_tree().create_timer(duration).timeout
  if token!=run_id: return
  if is_instance_valid(track_renderer): track_renderer.finish_flow()
 if token!=run_id: return
 running=false
 refresh_board()
 status.text=result.message
 if not result.ok:
  if is_instance_valid(track_renderer): track_renderer.mark_error(result.cell)
  Telemetry.event("level_retry",{"level":int(level.id)})
  return
 completed_first=Progress.complete(int(level.id),daily)
 earned_stars=0 if daily else Progress.record_clear(int(level.id),run_attempts,hints_taken)
 Telemetry.event("level_complete",{"level":int(level.id),"daily":daily})
 if training_here() and int(level.id)==1: Progress.training_step(6)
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
  if training_here():
   primary(button("Continue training",func(): open_level(2),null,"play"))
  elif int(level.id)%20==0:
   primary(button("Travel to "+str(Progress.districts[district+1].name),func(): area_gate(district+1),null,"town"))
  else:
   primary(button("Continue journey",func(): Ads.next_repair(completed_first,int(level.id),func(): show_journey(int(level.id))),null,"route"))
  button("Visit your town",home,null,"town")
 if completed_first and not daily and int(level.id)>5:
  rewarded_button=button("Bonus · Watch ad",bonus_offer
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
  var c=CheckButton.new(); c.custom_minimum_size=Vector2(64,48); c.mouse_filter=Control.MOUSE_FILTER_PASS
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
 button("Art credits",art_credits,privacy,"spark")
 label("Rewarded ads are optional. Banners during play and in town, plus occasional ads between repairs, support the workshop.",14,privacy)
 label("Pocket Workshop · 0.7.0",13)
 if ProjectSettings.get_setting("gameplay/ads/test_tools",false):
  button("Ad diagnostics · Test build",ad_diagnostics,null,"settings")
func _ad_changed() -> void:
 _refresh_hint_ad()
 if not is_instance_valid(rewarded_button): return
 if not rewarded_button.has_meta("offer_text"): rewarded_button.set_meta("offer_text",rewarded_button.text)
 var collected=screen=="completion" and "bonus:%d"%int(level.id) in Progress.data.transactions
 var ready=Ads.bonus_available() if screen=="completion" else Ads.available()
 rewarded_button.disabled=not ready or collected
 if collected:
  rewarded_button.text="Bonus collected"; rewarded_button.icon=Icons.get_icon("check")
 else:
  var offer: String=rewarded_button.get_meta("offer_text")
  rewarded_button.text=offer if ready else offer.replace("Watch ad","Ad unavailable")
 rewarded_button.tooltip_text="Optional reward" if ready else "Keep playing. Try again after your next repair."
func _ad_result(placement: String, earned: bool) -> void:
 if earned:
  if is_instance_valid(coin_label): coin_label.text="%d coins"%Progress.data.coins
  if placement=="hint" and screen=="puzzle":
   refresh_board()
   status.text="+1 hint credit earned. Tap Hint when you want to use it."
  elif placement=="preview": preview=true; shop()
  _ad_changed()
 elif screen=="puzzle": status.text="No reward received. You can keep playing."
func _banner_height(pixels: int) -> void:
 _banner_insets(pixels if screen=="puzzle" else 0,pixels if screen!="puzzle" else 0)
func _banner_insets(top: int, bottom: int) -> void:
 # Ignore late native callbacks after entering either banner-free screen.
 if screen in ["puzzle","completion"]: top=0; bottom=0
 deferred_insets=Vector2i(top,bottom)
 if is_instance_valid(route_grid) and (route_grid.tracking or route_grid.multi_touch): return
 var window=DisplayServer.window_get_size()
 var ratio=get_viewport_rect().size.y/float(window.y) if window.y>0 else 1.0
 var safe_top=0; var safe_bottom=0
 if OS.get_name()=="Android":
  var safe=DisplayServer.get_display_safe_area()
  safe_top=safe.position.y; safe_bottom=maxi(0,window.y-safe.end.y)
 var visible_node: Control=null
 if screen=="map" and is_instance_valid(journey_canvas):
  var focus_id=clampi(Progress.unlocked(),map_district*20+1,(map_district+1)*20)
  var node: Control=journey_canvas.stage_nodes[focus_id]
  if scroll.get_global_rect().intersects(node.get_global_rect()): visible_node=node
 var new_top=20+int((top+safe_top)*ratio)
 var new_bottom=20+int((bottom+safe_bottom)*ratio)
 var changed_size=margin.get_theme_constant("margin_top")!=new_top or margin.get_theme_constant("margin_bottom")!=new_bottom
 margin.add_theme_constant_override("margin_top",new_top)
 margin.add_theme_constant_override("margin_bottom",new_bottom)
 if changed_size and visible_node!=null: _keep_journey_visible.call_deferred(visible_node)
 if changed_size and is_instance_valid(board_view): _reveal_board.call_deferred(board_view)
func _keep_journey_visible(node: Control) -> void:
 await get_tree().process_frame
 if screen=="map" and is_instance_valid(node) and node.is_inside_tree(): scroll.ensure_control_visible(node)

func _layout_controls() -> void:
 var height=dock.get_combined_minimum_size().y if dock.visible else 0.0
 dock.offset_top=-height
 dock.offset_bottom=0
 scroll.offset_bottom=-(height+8) if dock.visible else 0.0
 if is_instance_valid(map_hud):
  var top=map_hud.get_combined_minimum_size().y if map_hud.visible else 0.0
  map_hud.offset_bottom=top
  scroll.offset_top=top+8 if map_hud.visible else 0.0

func _resize_board() -> void:
 _layout_controls.call_deferred()
 if is_instance_valid(board_view):
  board_view.layout_board.call_deferred()
  _reveal_board.call_deferred(board_view)
func _reveal_board(view: Control) -> void:
 for frame in range(3): await get_tree().process_frame
 if screen!="puzzle" or not is_instance_valid(view) or view!=board_view or int(level.size)<=6: return
 if route_grid.tracking or route_grid.multi_touch: return
 scroll.ensure_control_visible(view)

func toggle_erase() -> void:
 if running or (training_here() and int(Progress.data.tutorial_step)<3): return
 erase=not erase
 update_tools()
func update_tools() -> void:
 if is_instance_valid(erase_button):
  erase_button.set_pressed_no_signal(erase)
  erase_button.text="Erase on" if erase else "Erase"
 if running: return
 if is_instance_valid(status): status.text="Erase on · Tap or drag over tracks. Tap Erase again to draw." if erase else "Draw matching letters · Tap a segment to turn it."

func how_to_play() -> void:
 var dialog=AcceptDialog.new(); dialog.title="How to play"
 dialog.dialog_text="Draw light tracks across neighboring tiles. Run sends a darker flow along each route. Colours grow from green A, red B and yellow C to blue D and purple E in later stages.\n\nTap to place or turn a track segment. Erase removes it.\n\nConnect A to a, B to b, and so on. Visit numbered checks in order (A:1 means source A, check 1). Use every track segment, with no unused pieces.\n\nS = saw, P = polish, T = tint. Follow the recipe. Blue edge = entrance; coloured outlet = exit.\n\nLater boards grow to 7×7 and 8×8. Pinch to zoom; move the enlarged board with two fingers.\n\nTap machines for help. Retry as often as you like. Each hint costs 50 coins or one completed rewarded ad. Stars are optional."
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
 for format in ["rewarded","banner","interstitial","rewarded_interstitial"]:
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
 elif kind=="bench": status.text="Target %s · Connect source %s here."%[Puzzle.target_label(int(tile.lane)),Puzzle.source_label(int(tile.lane))]
 elif kind=="source": status.text="Source %s · Fixed exit %s"%[Puzzle.source_label(int(tile.lane)),DIRECTION_NAMES[int(tile.dir)]]
 else:
  var machine: String={"cut":"Saw","polish":"Polish","paint":"Tint"}.get(kind,kind)
  status.text="%s · Enter from %s (blue edge), exit %s"%[machine,["below","left","above","right"][int(tile.entry_dir)],DIRECTION_NAMES[int(tile.dir)]] if tile.has("entry_dir") else "%s · Any entry, fixed exit %s"%[machine,DIRECTION_NAMES[int(tile.dir)]]
 cells[key].modulate=Color("f3d49e")
func draw_route(path: Array) -> void:
 if running or path.size()<2: return
 if training_here() and int(Progress.data.tutorial_step)<4:
  status.text="Try the guided tap above first, or Skip to explore."; return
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
  status.text="Not enough track segments for that stroke. Shorten it or erase a few."; return
 var erasing=erase
 board=proposed
 if erasing and board.is_empty(): erase=false
 persist_board(); refresh_board(); training_event("draw")
 status.text="Tracks erased · Draw again to reconnect." if erasing else "Route placed · Run to test your connections."
 if Progress.data.settings.haptics and OS.get_name()=="Android": Input.vibrate_handheld(12)

func preview_route(path: Array) -> void:
 if running: return
 if is_instance_valid(track_renderer): track_renderer.set_preview(path,erase)
 status.text="Release to erase tracks." if erase else "Release to build your track."

func refresh_milestones() -> void:
 var position=scroll.scroll_vertical
 milestones()
 if page_tween!=null: page_tween.kill()
 content.modulate.a=1
 scroll.set_deferred("scroll_vertical",position)

func training_here() -> bool:
 return not daily and int(Progress.data.tutorial_step)<7 and (int(level.get("id",0))==1 or (int(level.get("id",0))==2 and int(Progress.data.tutorial_step)==6))
func resume_training() -> void:
 if 1 in Progress.data.completed and int(Progress.data.tutorial_step)<6: Progress.training_step(6)
 open_level(2 if int(Progress.data.tutorial_step)==6 else 1)
func skip_training() -> void:
 Progress.training_step(7)
 puzzle_page()
func update_coach() -> void:
 if not is_instance_valid(coach): return
 for child in coach.get_children():
  coach.remove_child(child); child.queue_free()
 var step=int(Progress.data.tutorial_step)
 var heading=row(coach)
 var title=icon_label("LEARN TO PLAY · %d / 7"%(step+1),"spark",heading,13)
 title.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var skip=button("Skip",skip_training,heading); skip.add_theme_font_size_override("font_size",13); skip.size_flags_horizontal=Control.SIZE_SHRINK_END
 label([
  "Welcome! Connect uppercase A to lowercase a. Let’s try it together.",
  "Tap the gold tile beside A to place your first track segment.",
  "Tap that segment again. Its outlet turns clockwise — handy for corners!",
  "Tap Erase, then tap that turned track to remove it.",
  "Erase is off. Drag from A along the row to a, then release.",
  "Your route is connected. Tap Run to deliver the material and restore one chair part.",
  "You earned 100 coins! Hint costs 50 coins, or watch an available ad to earn a credit. Skip to save your coins."
 ][step],14,coach)
 if step==0:
  primary(button("Let’s play",func(): Progress.training_step(1); update_coach(); refresh_board(),coach,"play"))
func training_event(action: String) -> void:
 if not training_here(): return
 var step=int(Progress.data.tutorial_step)
 var next=step
 if step==1 and action=="edit" and int(board.get("1,1",-1))==1: next=2
 elif step==2 and action=="edit" and int(board.get("1,1",-1))==2: next=3
 elif step==3 and action=="erase" and not board.has("1,1"): next=4
 elif step==4 and Puzzle.simulate(level,board).ok: next=5
 elif step==6 and action=="hint": next=7
 if next==step: return
 if next==4: erase=false
 Progress.training_step(next)
 if next==7:
  Telemetry.event("tutorial_complete")
  puzzle_page()
 else: update_coach(); refresh_board()
func bonus_offer() -> void:
 if not Ads.bonus_available(): return
 var dialog=ConfirmationDialog.new(); dialog.title="A little bonus"
 dialog.dialog_text="Watch a rewarded interstitial ad to earn 100 extra coins.
Finish the ad to receive the reward."
 dialog.get_label().autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; dialog.get_label().custom_minimum_size.x=260
 dialog.get_ok_button().text="Watch · +100 coins"; dialog.get_cancel_button().text="Skip"
 var id=int(level.id)
 dialog.confirmed.connect(func():
  if screen=="completion" and int(level.id)==id: Ads.show_reward("bonus","bonus:%d"%id)
  dialog.queue_free())
 dialog.canceled.connect(dialog.queue_free)
 add_child(dialog); dialog.popup_centered(Vector2i(300,220))
func projects() -> void:
 clear_page("projects"); header("Built by you, piece by piece","Your projects")
 icon_label("%d / %d projects restored"%[int(Progress.data.completed.size()/20),Progress.districts.size()],"repairs",null,18)
 for i in range(Progress.districts.size()):
  var item=card(); var info=Progress.districts[i]; var count=Progress.project_parts(i)
  icon_label(info.project,info.icon,item,20)
  var repair=Repair.new(); repair.district=i; repair.completed_parts=count; item.add_child(repair)
  label("%d / 20 parts · %s"%[count,info.name],14,item)
  var visit=button("Revisit workshop" if count==20 else "Continue project" if Progress.area_open(i) else "Visit area gate",func(): map_district=i; level_map(),item,"check" if count==20 else "play" if Progress.area_open(i) else "lock")
  visit.disabled=not Progress.area_open(i) and not Progress.area_ready(i)

func art_credits() -> void:
 var dialog=AcceptDialog.new(); dialog.title="Art credits"
 dialog.dialog_text="Artwork by Kenney (kenney.nl).\nIsometric Tiles Buildings, Isometric Tiles Landscape, and UI Pack.\nCreative Commons Zero (CC0).\n\nThank you for making beautiful game assets available to everyone."
 dialog.get_label().autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 dialog.get_label().custom_minimum_size.x=260
 dialog.confirmed.connect(dialog.queue_free); dialog.canceled.connect(dialog.queue_free)
 add_child(dialog); dialog.popup_centered(Vector2i(300,240))
