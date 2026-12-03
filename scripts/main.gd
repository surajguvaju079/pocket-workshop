extends Control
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
var map_scroll := 0
var page_tween: Tween
var preview_item := ""
var content: VBoxContainer
var level: Dictionary
var board: Dictionary = {}
var history: Array = []
var cells: Dictionary = {}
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
 self.theme=theme
 margin=MarginContainer.new()
 margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["left","right"]: margin.add_theme_constant_override("margin_"+side,20)
 margin.add_theme_constant_override("margin_top",20)
 margin.add_theme_constant_override("margin_bottom",20)
 add_child(margin)
 scroll=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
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
 if screen=="map": map_scroll=scroll.scroll_vertical
 screen=name
 content.add_theme_constant_override("separation",6 if name=="puzzle" else 12)
 Ads.set_context(name)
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
func label(text: String, font_size: int=17) -> Label:
 var l=Label.new()
 l.text=text; l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 l.add_theme_font_size_override("font_size",font_size)
 content.add_child(l)
 return l
func button(text: String, action: Callable, parent: Node=null) -> Button:
 var b=Button.new(); b.text=text
 b.custom_minimum_size=Vector2(48,48)
 b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 b.pressed.connect(action)
 b.focus_mode=Control.FOCUS_ALL
 if parent==null: content.add_child(b)
 else: parent.add_child(b)
 return b
func primary(b: Button) -> Button:
 var style=StyleBoxFlat.new(); style.bg_color=Color("28584d"); style.set_corner_radius_all(16)
 style.content_margin_top=16; style.content_margin_bottom=16
 b.add_theme_stylebox_override("normal",style)
 b.add_theme_color_override("font_color",Color("fff5df"))
 return b
func row() -> HBoxContainer:
 var r=HBoxContainer.new(); r.add_theme_constant_override("separation",8); content.add_child(r); return r
func header(kicker: String, title: String) -> void:
 var r=row()
 button("‹ Town",home,r).visible=screen!="home"
 coin_label=Label.new(); coin_label.text="●  %d coins"%Progress.data.coins; coin_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 coin_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT; r.add_child(coin_label)
 if screen!="puzzle": label(kicker.to_upper(),13)
 label(title,23 if screen=="puzzle" else 32)
func home() -> void:
 clear_page("home"); header("A little care goes a long way","Pocket Workshop")
 label("Solve a little puzzle. Give something a new life.")
 var town=Town.new(); town.restored=Progress.data.completed.size(); town.decorations=Progress.visible_decorations(); town.owned=Progress.data.owned.size(); town.preview=preview; content.add_child(town)
 label("YOUR NEIGHBORHOOD · %d / 60 repairs"%Progress.data.completed.size(),14)
 var bar=ProgressBar.new(); bar.max_value=60; bar.value=Progress.data.completed.size(); bar.show_percentage=false; bar.custom_minimum_size.y=8; content.add_child(bar)
 primary(button("Continue · Level %d  →"%Progress.unlocked(),func(): open_level(Progress.unlocked())))
 button("Explore the workshops",level_map)
 button("Decorate your town",shop)
 if Progress.unlocked()>=10:
  var b=button("Daily replay · +100 coins",func(): open_level(Progress.daily_id(),true))
  b.disabled=Progress.data.daily==Progress.date()
  if b.disabled: b.text="Daily repair complete · see you tomorrow"
 button("How to play",how_to_play)
 button("Settings & privacy",settings)
 label("Untimed puzzles • Free retries • Made for a quiet moment",13)
func level_map() -> void:
 clear_page("map"); header("One repair at a time","The workshops")
 for district in range(3):
  label(["01  The Woodshop","02  Bicycle Lane","03  Neighborhood Yard"][district],23)
  var grid=GridContainer.new(); grid.columns=5; grid.add_theme_constant_override("h_separation",6); grid.add_theme_constant_override("v_separation",6); content.add_child(grid)
  for j in range(20):
   var id=district*20+j+1
   var text="✓ %d"%id if id in Progress.data.completed else str(id)
   var b=button(text,func(): open_level(id),grid); b.disabled=id>Progress.unlocked()
 scroll.set_deferred("scroll_vertical",map_scroll)
func open_level(id: int, is_daily: bool=false) -> void:
 daily=is_daily; level=Progress.levels[id-1]
 board=Progress.data.boards.get(str(id),{}).duplicate()
 history.clear(); direction=1; erase=false
 Telemetry.event("level_start",{"level":id,"daily":daily})
 puzzle_page()
func puzzle_page() -> void:
 clear_page("puzzle")
 header("Daily replay" if daily else "Repair %02d / 60"%int(level.id),level.name)
 var recipes: Array=[]
 for delivery in level.deliveries:
  var steps: Array=["Material %d"%(int(delivery.lane)+1)]
  for machine in delivery.recipe: steps.append("Saw" if machine=="cut" else "Polish")
  steps.append("Bench %d"%(int(delivery.lane)+1)); recipes.append(" → ".join(steps))
 label("\n".join(recipes),15)
 if int(level.id)<=3:
  label(["Choose → and tap empty tiles to connect source 1 to bench 1. Then press Run!", "Tap an existing conveyor to rotate it. Undo and Reset let you experiment freely.", "Machine arrows are fixed. Follow the recipe above; S means saw and P means polish."][int(level.id)-1],15)
 var grid=GridContainer.new(); grid.columns=6
 grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 grid.add_theme_constant_override("h_separation",4); grid.add_theme_constant_override("v_separation",4)
 content.add_child(grid)
 for y in range(6):
  for x in range(6):
   var key="%d,%d"%[x,y]
   var b=button("",func(): edit_cell(key),grid)
   b.custom_minimum_size=Vector2(48,48)
   b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
   b.add_theme_font_size_override("font_size",22)
   cells[key]=b
 inventory_label=label("",13)
 var tools=row()
 for i in range(4): tool_buttons.append(button(ARROWS[i],func(): direction=i; erase=false; update_tools(),tools))
 tool_buttons.append(button("Erase",func(): erase=true; update_tools(),tools))
 var actions=row()
 undo_button=button("Undo",undo,actions)
 reset_button=button("Reset",confirm_reset,actions)
 run_button=primary(button("▶ Run",run_puzzle,actions))
 status=label("Build a route, then press Run.",14)
 var help_row=row()
 button("?",how_to_play,help_row).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
 var used=int(Progress.data.hints.get(str(int(level.id)),0))
 hint_button=button("Hint · "+("free" if used==0 else ("use credit (%d)"%Progress.data.hint_credits if Progress.data.hint_credits>0 else "50 coins")),hint,help_row)
 
 if int(level.id)>5:
  rewarded_button=button("Watch an ad · +1 hint",func():
   Telemetry.event("ad_offer",{"placement":"hint"})
   Ads.show_reward("hint","hint:%s"%Time.get_ticks_usec())
  )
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
  elif kind=="obstacle": text="▧"; color=Color("d3d2c6")
  elif board.has(key): text=ARROWS[int(board[key])]; color=Color("c9ded3")
  b.text=text
  if kind!="": b.tooltip_text={"source":"Material source", "bench":"Delivery bench", "cut":"Saw: fixed exit direction", "polish":"Polish: fixed exit direction", "obstacle":"Blocked tile"}.get(kind,kind)
  elif board.has(key): b.tooltip_text="Conveyor: tap to rotate"
  var s=StyleBoxFlat.new(); s.bg_color=color; s.set_corner_radius_all(9)
  s.border_color=Color("284c42") if Progress.data.settings.contrast else color.darkened(0.1)
  s.set_border_width_all(2 if Progress.data.settings.contrast else 1)
  b.add_theme_stylebox_override("normal",s)
  b.modulate=Color.WHITE
 if is_instance_valid(undo_button): undo_button.disabled=history.is_empty() or running
 if is_instance_valid(reset_button): reset_button.disabled=board.is_empty() or running
 if is_instance_valid(run_button): run_button.disabled=running
 if is_instance_valid(hint_button):
  var used=int(Progress.data.hints.get(str(int(level.id)),0))
  hint_button.text="Hint · "+("free" if used==0 else ("use credit (%d)"%Progress.data.hint_credits if Progress.data.hint_credits>0 else "50 coins"))
 inventory_label.text="%d / %d pieces · S saw · P polish"%[board.size(),int(level.inventory)]
func edit_cell(key: String) -> void:
 if running or level.fixed.has(key): return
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
 coin_label.text="●  %d coins"%Progress.data.coins
 Telemetry.event("hint",{"level":int(level.id),"free":used==0})
func run_puzzle() -> void:
 if running: return
 running=true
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
 clear_page("completion"); header("Restored with care","Ready for a new life")
 var town=Town.new(); town.restored=Progress.data.completed.size(); town.decorations=Progress.visible_decorations(); town.owned=Progress.data.owned.size(); content.add_child(town)
 var repair=Repair.new(); repair.district=int(level.district); repair.fixed_object=true; content.add_child(repair)
 label(level.name+" is repaired.",25)
 label("+100 coins · Your neighborhood is growing." if completed_first else "A lovely repair. This reward has already been collected.")
 if completed_first and not daily and int(level.id)>5:
  rewarded_button=button("Watch an ad → 200 coins total",func():
   Telemetry.event("ad_offer",{"placement":"double"})
   Ads.show_reward("double","double:%d"%int(level.id))
  )
  _ad_changed()
 if daily: button("Return to town",home)
 elif int(level.id)==60: label("All 60 repairs complete. Your town is ready to shine!",22)
 else: primary(button("Next repair →",func(): Ads.next_repair(completed_first,int(level.id),func(): open_level(int(level.id)+1))))
 button("Visit your town",home)
func shop() -> void:
 clear_page("shop"); header("Make yourself at home","A town of your own")
 var town=Town.new(); town.restored=Progress.data.completed.size(); town.decorations=Progress.visible_decorations(); town.owned=Progress.data.owned.size(); town.preview=preview; content.add_child(town)
 if not preview_item.is_empty():
  if not preview_item in town.decorations: town.decorations.append(preview_item)
  label("Preview only · purchase below to keep it",14)
  button("Clear preview",func(): preview_item=""; shop())
 var names=["Flower boxes","Garden pots","Street planters","Reading bench","Market lights","Workshop sign","Courtyard garden","Clock garland","Festival flowers"]
 for i in range(9):
  var id="%d_%d"%[i/3,i%3]; var price=[300,600,1000][i%3]
  var bought=id in Progress.data.owned
  label(names[i],20)
  if bought:
   button("Show in town" if id in Progress.data.hidden_decorations else "Hide from town",func(): Progress.toggle_decoration(id); shop())
  else:
   button("Preview",func(): preview_item=id; shop())
   var buy=button("Buy · %d coins"%price,func():
    if Progress.purchase(id,price): preview_item=""; Telemetry.event("decoration_purchase",{"item":id}); shop())
   buy.disabled=Progress.data.coins<price
 if Progress.unlocked()>5:
  rewarded_button=button("Watch an ad · preview town flowers this session",func(): Ads.show_reward("preview","preview:%s"%Time.get_ticks_usec()))
  _ad_changed()
func settings() -> void:
 clear_page("settings"); header("Your quiet corner","Settings")
 for option in ["sound","haptics","reduced_motion","contrast"]:
  var c=CheckButton.new(); c.text={"sound":"Repair sounds","haptics":"Gentle haptics","reduced_motion":"Reduce motion","contrast":"Stronger tile contrast"}[option]
  c.custom_minimum_size.y=48
  c.button_pressed=Progress.data.settings[option]
  c.toggled.connect(func(value):
   Progress.data.settings[option]=value; Progress.save()
   if option=="analytics": Telemetry.consent(value)
  ); content.add_child(c)
 label("This test build does not send Firebase analytics. Your puzzle progress is saved on this device. Uninstalling removes local progress.",15)
 if Ads.privacy_required(): button("Advertising privacy choices",func(): Ads.privacy())
 var policy_url: String=ProjectSettings.get_setting("gameplay/privacy_policy_url","")
 if policy_url.begins_with("https://"): button("Privacy policy",func(): OS.shell_open(policy_url))
 else: label("Privacy: progress stays on this device. Google AdMob may process device identifiers, ad interactions and diagnostics. Public policy URL pending owner configuration for this test build.",14)
 button("How to play",how_to_play)
 if ProjectSettings.get_setting("gameplay/ads/test_tools",false): button("Test ads & diagnostics",ad_diagnostics)
 label("Rewarded ads are optional. Banners appear in town and the shop. Occasional ads may appear between repairs. Coins have no cash value.",15)
 label("Pocket Workshop · 0.2.0 · Closed test",14)
func _ad_changed() -> void:
 if is_instance_valid(rewarded_button):
  rewarded_button.tooltip_text="Ready to watch" if Ads.available() else ("Ad is loading or unavailable. You can keep playing." if Ads.initialized else "Ads unavailable: internet, native Android plugin and consent are required.")
  rewarded_button.disabled=not Ads.available() or (screen=="completion" and "double:%d"%int(level.id) in Progress.data.transactions)
func _ad_result(placement: String, earned: bool) -> void:
 if earned:
  if not is_instance_valid(coin_label): return
  coin_label.text="●  %d coins"%Progress.data.coins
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
  tool_buttons[i].modulate=Color("f3cb82") if (i==4 and erase) or (i==direction and not erase) else Color.WHITE
 if running: return
 if is_instance_valid(status): status.text="Tap a conveyor to remove it." if erase else "Place "+ARROWS[direction]+" conveyors. Tap existing arrows to rotate."

func confirm_reset() -> void:
 if running or board.is_empty(): return
 var dialog=ConfirmationDialog.new(); dialog.dialog_text="Clear this route? You can Undo afterwards."
 dialog.confirmed.connect(func(): history.append(board.duplicate()); board.clear(); persist_board(); refresh_board())
 dialog.confirmed.connect(dialog.queue_free); dialog.canceled.connect(dialog.queue_free)
 add_child(dialog); dialog.popup_centered()

func how_to_play() -> void:
 var dialog=AcceptDialog.new(); dialog.title="How to play"
 dialog.dialog_text="1. Choose an arrow, then tap an empty tile.\n2. Tap a conveyor to rotate it. Erase removes it.\n3. Connect each numbered source to its matching bench.\n4. S = saw; P = polish. Follow the recipe order.\nMachines accept any entry; their exit arrows are fixed.\n5. Press Run. Undo, Reset, and retries are free.\n\nHints: first per repair is free, then a credit or 50 coins."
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
