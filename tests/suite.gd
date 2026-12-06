extends SceneTree
const Puzzle=preload("res://scripts/puzzle.gd")
const RepairView=preload("res://scripts/repair.gd")
const Icons=preload("res://scripts/ui_icons.gd")
class FakeAd extends RewardedAd:
 var listener: OnUserEarnedRewardListener
 func _init(): super(1)
 func show(value=OnUserEarnedRewardListener.new()) -> void: listener=value
 func destroy() -> void: pass
class FakeInterstitial extends InterstitialAd:
 var shown := false
 func _init(): super(2)
 func show() -> void: shown=true
 func destroy() -> void: pass
class FakeBonus extends RewardedInterstitialAd:
 var listener: OnUserEarnedRewardListener
 func _init(): super(3)
 func show(value=OnUserEarnedRewardListener.new()) -> void: listener=value
 func destroy() -> void: pass
class FakeBanner extends AdView:
 var shown := false
 var edge := -1
 func _init(): super("layout-test",AdSize.BANNER,AdPosition.TOP)
 func show() -> void: shown=true
 func hide() -> void: shown=false
 func get_height_in_pixels() -> int: return 60
 func set_position(value: AdPosition) -> void: edge=value.value
 func destroy() -> void: pass
func fixture(progress: Node) -> Dictionary:
 var data=progress.fresh(); data.tutorial_step=7; data.areas_unlocked=range(10); return data
var failures: Array=[]
var checks := 0
var save_snapshot: Dictionary = {}
func check(value: bool, message: String) -> void:
 checks+=1
 if not value: failures.append(message); push_error(message)
func swipe(start: Vector2, delta: Vector2, finger: bool=false) -> void:
 if finger:
  var press=InputEventScreenTouch.new(); press.index=0; press.pressed=true; press.position=start
  Input.parse_input_event(press)
 else:
  var press=InputEventMouseButton.new(); press.button_index=MOUSE_BUTTON_LEFT; press.pressed=true; press.position=start
  Input.parse_input_event(press)
 await process_frame
 var point=start
 for i in range(5):
  point+=delta/5
  if finger:
   var motion=InputEventScreenDrag.new(); motion.index=0; motion.position=point; motion.relative=delta/5
   Input.parse_input_event(motion)
  else:
   var motion=InputEventMouseMotion.new(); motion.position=point; motion.relative=delta/5; motion.button_mask=MOUSE_BUTTON_MASK_LEFT
   Input.parse_input_event(motion)
  await process_frame
 if finger:
  var release=InputEventScreenTouch.new(); release.index=0; release.position=point
  Input.parse_input_event(release)
 else:
  var release=InputEventMouseButton.new(); release.button_index=MOUSE_BUTTON_LEFT; release.position=point
  Input.parse_input_event(release)
 await process_frame
func _initialize() -> void:
 call_deferred("run")
func run() -> void:
 var progress=root.get_node("Progress")
 var original=progress.data.duplicate(true)
 # Preserve the exact primary/backup bytes too, even when testing migration/recovery.
 for suffix in ["",".bak"]:
  var path=progress.PATH+suffix
  save_snapshot[path]=FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else null
 for level in progress.levels:
  var result=Puzzle.simulate(level,level.solution)
  check(result.ok,"Reference solution failed: %d %s"%[int(level.id),result.message])
  check(level.solution.size()==int(level.inventory),"Inventory mismatch")
  check(not Puzzle.simulate(level,{}).ok,"Empty board passed")
  var broken=level.solution.duplicate(); broken.erase(broken.keys()[0])
  check(not Puzzle.simulate(level,broken).ok,"Missing conveyor passed")
 # Visible-rule fixtures accept all legal routes, independently of a stored reference.
 var open_stage={"size":3,"inventory":2,"exact_inventory":true,"fixed":{"0,0":{"kind":"source","dir":1,"lane":0},"2,1":{"kind":"bench","lane":0}},"deliveries":[{"start":"0,0","lane":0,"recipe":[],"checkpoints":[]}],"solution":{"1,0":0}}
 var down_first={"1,0":2,"1,1":1}
 var right_first={"1,0":1,"2,0":2}
 check(Puzzle.simulate(open_stage,down_first).ok and Puzzle.simulate(open_stage,right_first).ok,"Legal routes were compared against a hidden reference")
 open_stage.deliveries[0].checkpoints=["1,1"]
 check(Puzzle.simulate(open_stage,down_first).ok,"Checkpoint blocked its legal route")
 check(not Puzzle.simulate(open_stage,right_first).ok,"A route skipped its required checkpoint")
 open_stage.deliveries[0].checkpoints=["1,1","1,0"]
 check(not Puzzle.simulate(open_stage,down_first).ok,"Out-of-order checkpoints accepted")
 open_stage.deliveries[0].checkpoints=[]; open_stage.inventory=3
 check(not Puzzle.simulate(open_stage,down_first).ok,"A completed route used fewer than the exact belt count")
 var padded=down_first.duplicate(); padded["0,2"]=1
 check(not Puzzle.simulate(open_stage,padded).ok,"Unused padding belts satisfied the exact count")
 open_stage.inventory=1; open_stage.fixed["1,1"]={"kind":"cut","dir":1,"entry_dir":2}
 open_stage.deliveries[0].recipe=["cut"]
 check(Puzzle.simulate(open_stage,{"1,0":2}).ok,"Marked machine entrance rejected legal entry")
 open_stage.fixed["1,1"].entry_dir=1
 check(not Puzzle.simulate(open_stage,{"1,0":2}).ok,"Wrong machine entrance accepted")
 var paired={"size":3,"inventory":2,"exact_inventory":true,"fixed":{"0,0":{"kind":"source","dir":1,"lane":0},"2,0":{"kind":"bench","lane":0},"0,2":{"kind":"source","dir":1,"lane":1},"2,2":{"kind":"bench","lane":1}},"deliveries":[{"start":"0,0","lane":0,"recipe":[],"checkpoints":["1,0"]},{"start":"0,2","lane":1,"recipe":[],"checkpoints":["1,2"]}]}
 check(Puzzle.simulate(paired,{"1,0":1,"1,2":1}).ok,"Paired checkpoint routes rejected")
 paired.deliveries[0].checkpoints=["1,2"]; paired.deliveries[1].checkpoints=["1,0"]
 check(not Puzzle.simulate(paired,{"1,0":1,"1,2":1}).ok,"Material passed through another material's checkpoint")
 var level=progress.levels[0]
 var outside=level.solution.duplicate(); outside["1,1"]=0
 check(not Puzzle.simulate(level,outside).ok,"Outside route passed")
 var loop=level.solution.duplicate(); loop["2,1"]=3
 check(not Puzzle.simulate(level,loop).ok,"Loop passed")
 var wrong_recipe=progress.levels[20].duplicate(true)
 wrong_recipe.deliveries[0].recipe=["polish","cut"]
 check(not Puzzle.simulate(wrong_recipe,wrong_recipe.solution).ok,"Wrong machine order passed")
 progress.data=fixture(progress)
 check(progress.complete(1,false),"First completion failed")
 check(not progress.complete(1,false),"Duplicate completion granted")
 check(progress.data.coins==100,"Base coins wrong")
 check(progress.project_parts(0)==1,"Replay duplicated a project part")
 check(progress.grant("double:1",100),"Double grant failed")
 check(not progress.grant("double:1",100),"Duplicate rewarded callback granted")
 check(progress.data.coins==200,"Double total wrong")
 check(progress.complete(1,true),"Daily failed")
 check(not progress.complete(1,true),"Duplicate daily granted")
 check(progress.project_parts(0)==1,"Daily replay advanced the shared object")
 check(progress.purchase("0_1",300),"Purchase failed")
 check(not progress.purchase("0_1",300),"Duplicate purchase succeeded")
 check(not progress.purchase("0_2",1000),"Insufficient funds succeeded")
 progress.data.boards["1"]={"1,1":1}
 progress.save(); progress.load_save()
 check(progress.data.boards["1"]["1,1"]==1,"Board did not persist")
 progress.save()
 var file=FileAccess.open(progress.PATH,FileAccess.WRITE); file.store_string("broken"); file.close()
 progress.load_save()
 check(progress.data.boards["1"]["1,1"]==1,"Backup recovery failed")
 # Compatibility and accessibility defaults.
 var legacy=fixture(progress)
 legacy.erase("hidden_decorations"); legacy.erase("tutorial_step"); legacy.erase("areas_unlocked")
 legacy.settings.erase("contrast"); legacy.settings.erase("reduced_motion")
 check(progress.valid_save(legacy),"Legacy save rejected")
 progress.data=fixture(progress)
 progress.toggle_decoration("0_0")
 check(not "0_0" in progress.visible_decorations(),"Hidden decoration visible")
 progress.toggle_decoration("0_0")
 check("0_0" in progress.visible_decorations(),"Owned decoration not restored")
 progress.toggle_decoration("unowned")
 check(not "unowned" in progress.data.hidden_decorations,"Unowned decoration toggled")
 # Expansion mechanics, backward compatibility and optional progression.
 check(progress.levels.size()==200 and progress.districts.size()==10,"Campaign expansion count incorrect")
 for district in range(10): check(RepairView.build_parts(district).size()==20,"Project does not have 20 repairable components")
 var guide=RepairView.new()
 guide.parts=RepairView.build_parts(0)
 for count in [0.0,1.0,12.0,19.8]:
  guide.visible_parts=count
  check(guide.guide_visible(),"Incomplete object lost its guide outline")
 guide.visible_parts=20.0
 check(not guide.guide_visible(),"Complete object still shows a guide outline")
 guide.free()
 var motion_setting=progress.data.settings.reduced_motion
 progress.data.settings.reduced_motion=true
 var calm=RepairView.new(); calm.completed_parts=1; calm.animate_new_part=true
 root.add_child(calm)
 check(calm.visible_parts==1.0 and calm.highlight_strength==0.0,"Reduced motion still animates the fill or highlight")
 calm.queue_free()
 progress.data.settings.reduced_motion=motion_setting
 var chair=RepairView.build_parts(0)
 check(chair[0].shape=="line" and is_equal_approx(chair[0].a.distance_to(chair[0].b),25.0) and chair[1].a==chair[0].b,"First chair stages do not build a leg in two halves")
 var filled=Icons.get_icon("star_filled",Icons.GOLD).get_image()
 var outline=Icons.get_icon("star",Icons.GOLD).get_image()
 check(filled.get_pixel(int(filled.get_width()/2),int(filled.get_height()/2)).a>0.9 and outline.get_pixel(int(outline.get_width()/2),int(outline.get_height()/2)).a<0.1,"Earned star center is not filled")
 check(filled.get_pixel(int(filled.get_width()/2),int(filled.get_height()/2)).r>0.8 and filled.get_pixel(int(filled.get_width()/2),int(filled.get_height()/2)).g>0.5,"Earned star is not gold")
 var tint=progress.levels[60].duplicate(true)
 tint.deliveries[0].recipe=[]
 check(not Puzzle.simulate(tint,tint.solution).ok,"Tint processing was not required")
 var mixed=progress.levels[99].duplicate(true)
 mixed.deliveries[0].recipe=["paint","cut","polish"]
 check(not Puzzle.simulate(mixed,mixed.solution).ok,"Mixed tint recipe order ignored")
 var old=fixture(progress); old.erase("records"); old.erase("tutorial_step"); old.erase("areas_unlocked")
 old.completed=range(1,61); old.coins=4321; old.hint_credits=4
 progress.data=old; progress.save(); progress.load_save()
 check(int(progress.data.tutorial_step)==7,"Existing player was forced into first-run training")
 check(progress.unlocked()==61 and progress.area_open(3),"Existing 60-stage save did not preserve Color Studio access")
 check(progress.project_parts(0)==20 and progress.project_parts(2)==20 and progress.project_parts(3)==0,"Legacy progress did not restore the correct project parts")
 check(progress.data.coins==4321 and progress.data.hint_credits==4 and progress.data.records.is_empty(),"Legacy migration lost balances or defaults")
 var old_hundred=fixture(progress); old_hundred.erase("tutorial_step"); old_hundred.erase("areas_unlocked"); old_hundred.completed=range(1,101); old_hundred.coins=9876; old_hundred.hint_credits=3
 progress.data=old_hundred; progress.save(); progress.load_save()
 check(progress.unlocked()==101 and progress.data.coins==9876 and progress.data.hint_credits==3 and int(progress.data.tutorial_step)==7,"100-stage save lost progress or did not unlock stage 101")
 progress.data=fixture(progress)
 check(not progress.claim_milestone("first"),"Locked milestone paid coins")
 check(not progress.complete(100,false),"Locked repair granted completion")
 for id in range(1,201): check(progress.complete(id,false),"Expansion progression blocked at %d"%id)
 check(progress.unlocked()==200 and progress.data.coins==20000,"Full campaign rewards or final unlock incorrect")
 for district in range(10): check(progress.project_parts(district)==20,"Completed district did not finish its object")
 check(progress.record_clear(100,1,0)==3,"Smooth unaided repair did not earn 3 stars")
 check(progress.record_clear(100,2,0)==2,"Unaided retry did not earn 2 stars")
 check(progress.record_clear(100,1,1)==1,"Hint-assisted repair did not earn 1 star")
 check(progress.data.records["100"].stars==3 and progress.star_count()==3,"Replay reduced personal best")
 check(progress.claim_milestone("first"),"Eligible milestone could not be claimed")
 check(not progress.claim_milestone("first"),"Milestone paid twice")
 check(progress.data.coins==20050,"Milestone reward amount wrong")
 progress.save(); progress.load_save()
 check(progress.star_count()==3 and not progress.claim_milestone("first"),"Stars/claimed milestone did not persist")
 var malformed=progress.data.duplicate(true); malformed.records["100"].stars=4
 check(not progress.valid_save(malformed),"Invalid mastery record accepted")
 malformed=progress.data.duplicate(true); malformed.completed[0]=2
 check(not progress.valid_save(malformed),"Duplicate completed stages accepted")
 # Gates are permanent, sequential, and payable with coins or earned mastery.
 progress.data=progress.fresh()
 check(progress.area_open(0) and not progress.area_open(1),"Fresh player has incorrect open areas")
 check(not progress.unlock_area(1),"Gate accepted payment before 20 repairs")
 for id in range(1,21): progress.complete(id,false)
 check(progress.unlocked()==20 and progress.next_stage()==21 and progress.area_ready(1),"20-stage boundary did not stop at an area gate")
 check(not progress.complete(21,false),"Locked area granted a repair reward")
 check(not progress.unlock_area(2),"Gate skipped an area")
 var gate_balance=progress.data.coins
 check(not progress.unlock_area(1,true),"Gate accepted insufficient stars")
 check(progress.unlock_area(1) and progress.data.coins==gate_balance-300 and progress.unlocked()==21,"Coin gate failed to open the next area")
 check(not progress.unlock_area(1) and progress.data.coins==gate_balance-300,"An open area charged twice")
 progress.save(); progress.load_save()
 check(progress.area_open(1) and progress.unlocked()==21,"Area purchase did not persist")
 var bad_areas=progress.data.duplicate(true); bad_areas.areas_unlocked=[0,2]
 check(not progress.valid_save(bad_areas),"Save accepted noncontiguous area unlocks")
 progress.data=progress.fresh()
 for id in range(1,21): progress.complete(id,false)
 for id in range(1,11): progress.record_clear(id,1,0)
 progress.data.coins=0
 check(progress.unlock_area(1,true) and progress.area_stars(0)==30 and progress.data.coins==0,"Mastery route consumed stars or required coins")
 check(not progress.unlock_area(1,true),"Star gate was applied more than once")
 progress.data=progress.fresh()
 for id in range(1,201):
  if id>1 and (id-1)%20==0: check(progress.unlock_area(int((id-1)/20)),"Area gate blocked full campaign progression")
  check(progress.complete(id,false),"Campaign with gates failed at %d"%id)
 check(progress.data.coins==17300 and progress.unlocked()==200,"Nine gate payments or campaign reward total incorrect")
 check(not progress.unlock_area(10),"A gate beyond the final area charged coins")
 progress.data=fixture(progress)
 # UI exercise: instantiate every screen, edits, undo, hints, solution completion.
 progress.data.boards.clear()
 progress.data.settings.sound=false
 var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
 await process_frame
 game.how_to_play()
 await process_frame
 var help_dialog=game.get_child(game.get_child_count()-1)
 check(help_dialog.size.x<=game.get_viewport_rect().size.x,"Help dialog exceeds phone width")
 help_dialog.queue_free()
 root.size=Vector2i(360,800); root.content_scale_size=Vector2i(360,800)
 progress.data.completed=range(1,61); game.map_district=0; game.open_workshops()
 check(game.map_district==3,"Repairs navigation did not open the newly unlocked district")
 progress.data.completed=range(1,201); game.home()
 check(game.content.get_children().any(func(child): return child is Button and child.text=="Revisit your workshops"),"Completed campaign still offers a nonexistent next repair")
 progress.data=fixture(progress); progress.data.settings.sound=false
 game.level_map(); game.shop()
 await process_frame
 await process_frame
 game.scroll.scroll_vertical=300
 await process_frame
 check(game.scroll.scroll_vertical>0,"Hidden scrollbars prevented scrolling through the shop")
 check(not game.scroll.get_v_scroll_bar().visible and not game.scroll.get_h_scroll_bar().visible,"Scrollbar track visible on phone")
 var shop_position=game.scroll.scroll_vertical
 game.refresh_shop()
 await process_frame
 await process_frame
 check(game.scroll.scroll_vertical==shop_position,"Shop update lost reading position")
 # Emulate touchscreen availability to exercise Godot's native swipe path on desktop.
 var was_emulating_touch=Input.emulate_touch_from_mouse
 var was_emulating_mouse=Input.emulate_mouse_from_touch
 Input.emulate_touch_from_mouse=true; Input.emulate_mouse_from_touch=true
 for page in ["shop","projects"]:
  for target in ["padding","heading","art","button"]:
   if page=="shop": game.shop()
   else: game.projects()
   await process_frame; await process_frame
   var panel=game.content.get_children().filter(func(child): return child is PanelContainer)[0]
   var box=panel.get_child(0)
   var origin=panel.get_global_rect().position+Vector2(8,8)
   if target=="heading": origin=box.get_child(0).get_global_rect().get_center()
   if target=="art" and page=="projects": origin=box.get_child(1).get_global_rect().get_center()
   if target=="button": origin=box.get_children().back().get_global_rect().get_center()
   var balance=progress.data.coins
   var owned=progress.data.owned.duplicate()
   var hidden=progress.data.hidden_decorations.duplicate()
   await swipe(origin,Vector2(0,-150))
   check(game.scroll.scroll_vertical>=100,"Swipe over %s did not scroll %s"%[target,page])
   check(game.screen==page and progress.data.coins==balance and progress.data.owned==owned and progress.data.hidden_decorations==hidden,"Swipe activated a card action in %s"%page)
  # Verify actual touch events and swiping back down; neither horizontal scrollbar appears.
  if page=="shop": game.shop()
  else: game.projects()
  await process_frame; await process_frame
  await swipe(Vector2(180,450),Vector2(0,-150),true)
  check(game.scroll.scroll_vertical>=100,"Finger swipe failed in %s"%page)
  var before_down=game.scroll.scroll_vertical
  await swipe(Vector2(180,250),Vector2(0,100),true)
  check(game.scroll.scroll_vertical<before_down,"Reverse swipe failed in %s"%page)
  check(not game.scroll.get_v_scroll_bar().visible and not game.scroll.get_h_scroll_bar().visible,"Swipe exposed scrollbar tracks")
 Input.emulate_touch_from_mouse=was_emulating_touch; Input.emulate_mouse_from_touch=was_emulating_mouse
 progress.data.boards["2"]={"1,0":1,"2,0":1,"3,0":1,"4,0":2}
 var old_coins=progress.data.coins
 game.open_level(2)
 check(not game.board.has("2,0") and game.board.has("1,0"),"Rule update did not remove only stale wall placements")
 check(progress.data.coins==old_coins and progress.data.completed.is_empty(),"Rule update changed rewards or progress")
 game.settings(); game.ad_diagnostics(); game.open_level(1)
 await process_frame
 await process_frame
 check(game.coin_label.size.y<48,"Coin badge wraps on phone")
 check(game.run_button.get_global_rect().end.y<=game.get_viewport_rect().size.y-20,"Run is below the phone viewport")
 check(game.run_button.get_global_rect().end.x<=game.get_viewport_rect().size.x-20,"Puzzle controls overflow horizontally")
 # A mouse stroke uses the real input path, including tap suppression.
 var trace=["0,1","2,1","4,1"]
 var press=InputEventMouseButton.new(); press.button_index=MOUSE_BUTTON_LEFT; press.pressed=true
 press.position=game.cells[trace[0]].get_global_rect().get_center()
 Input.parse_input_event(press); await process_frame
 for cell in trace.slice(1):
  var motion=InputEventMouseMotion.new(); motion.position=game.cells[cell].get_global_rect().get_center(); motion.button_mask=MOUSE_BUTTON_MASK_LEFT
  Input.parse_input_event(motion); await process_frame
 var release=InputEventMouseButton.new(); release.button_index=MOUSE_BUTTON_LEFT; release.pressed=false; release.position=game.cells[trace.back()].get_global_rect().get_center()
 Input.parse_input_event(release); await process_frame
 check(Puzzle.simulate(game.level,game.board).ok,"Drag-to-connect did not create the intended route")
 check(game.history.size()==1,"A drag did not form one Undo transaction")
 game.undo(); check(game.board.is_empty(),"Undo did not remove a complete stroke")
 var touch=InputEventScreenTouch.new(); touch.index=0; touch.pressed=true; touch.position=game.cells["1,1"].get_global_rect().get_center()
 Input.parse_input_event(touch); await process_frame
 var drag=InputEventScreenDrag.new(); drag.index=0; drag.position=game.cells["2,1"].get_global_rect().get_center()
 Input.parse_input_event(drag); await process_frame
 var cancel=InputEventScreenTouch.new(); cancel.index=0; cancel.position=drag.position; cancel.canceled=true
 Input.parse_input_event(cancel); await process_frame
 check(game.board.is_empty() and game.scroll.scroll_deadzone==8,"Cancelled touch gesture changed the route or locked scrolling")
 touch=InputEventScreenTouch.new(); touch.index=0; touch.pressed=true; touch.position=game.cells["0,1"].get_global_rect().get_center()
 Input.parse_input_event(touch); await process_frame
 for cell in ["2,1","4,1"]:
  drag=InputEventScreenDrag.new(); drag.index=0; drag.position=game.cells[cell].get_global_rect().get_center()
  Input.parse_input_event(drag); await process_frame
 var lift=InputEventScreenTouch.new(); lift.index=0; lift.position=drag.position
 Input.parse_input_event(lift); await process_frame
 check(Puzzle.simulate(game.level,game.board).ok and game.history.size()==1,"Touch stroke failed or also rotated a belt")
 game.undo()
 game.draw_route(["1,1","2,1","3,1","3,2","4,2"])
 check(game.board.is_empty() and game.history.is_empty(),"Over-budget drag partially edited the board")
 game.draw_route(["1,2","2,2","3,2"])
 check(game.board.is_empty() and game.status.text.contains("blocked"),"Blocked stroke was not rejected with an explanation")
 game.draw_route(["0,1","2,1","3,1"])
 check(game.board.is_empty(),"Non-adjacent drag path accepted")
 game.board={"2,1":2}
 game.draw_route(["1,1","2,1"])
 check(int(game.board["2,1"])==2,"Joining an existing belt overwrote its exit")
 game.board.clear(); game.history.clear(); game.persist_board(); game.refresh_board()
 game.edit_cell("0,1")
 check(game.status.text.contains("Fixed exit"),"Fixed source did not explain its exit")
 game.open_level(1)
 check(game.undo_button.disabled,"Undo initially enabled")
 game.tool_buttons[2].pressed.emit()
 check(game.direction==2 and not game.erase,"Direction tool selection failed")
 game.tool_buttons[4].pressed.emit()
 check(game.erase,"Erase selection failed")
 game.edit_cell("1,1")
 check(game.history.is_empty(),"Erasing an empty cell created an Undo step")
 game.erase=false; game.direction=1
 await process_frame
 game.edit_cell("1,1"); check(game.board.has("1,1"),"Tap did not place conveyor")
 game.undo(); check(game.board.is_empty(),"Undo failed")
 game.hint(); check(game.board.is_empty() and game.history.is_empty(),"First hint was granted without coins or an earned credit")
 progress.data.coins=50
 game.hint(); check(game.board.size()==1 and progress.data.coins==0,"First hint did not cost 50 coins")
 var paid_board=game.board.duplicate()
 game.hint(); check(game.board==paid_board,"Second unpaid hint was granted")
 game.undo(); check(game.board.is_empty() and progress.data.coins==0,"Undo refunded a hint")
 progress.data.hint_credits=1
 game.hint(); check(game.board.size()==1 and progress.data.hint_credits==0,"Ad-earned hint was not consumed exactly once")
 game.board=game.level.solution.duplicate(); progress.data.coins=50
 game.hint(); check(progress.data.coins==50,"Already solved board consumed a hint payment")
 game.board=level.solution.duplicate()
 await game.run_puzzle()
 check(game.screen=="completion","Completion screen not reached")
 await process_frame
 await process_frame
 check(game.content.get_combined_minimum_size().y<=game.scroll.size.y,"Mastery reward pushed completion actions below the phone viewport")
 var journey_action=game.content.get_children().filter(func(child): return child is Button and child.text=="Continue journey")
 check(journey_action.size()==1,"Completed repair did not offer the journey map")
 journey_action[0].pressed.emit(); await process_frame; await process_frame; await process_frame
 check(game.screen=="map" and not game.journey_canvas.stage_nodes[2].disabled,"Continuing after a repair did not move to the next map node")
 game.open_level(4)
 await process_frame
 await process_frame
 var checkpoint=game.level.deliveries[0].checkpoints[0]
 var marker_tap=InputEventMouseButton.new(); marker_tap.button_index=MOUSE_BUTTON_LEFT
 marker_tap.position=game.cells[checkpoint].get_global_rect().position+Vector2(9,9); marker_tap.pressed=true
 Input.parse_input_event(marker_tap); await process_frame
 marker_tap.pressed=false; Input.parse_input_event(marker_tap); await process_frame
 check(game.board.has(checkpoint),"Checkpoint badge swallowed the placement tap")
 check(game.run_button.get_global_rect().end.y<=game.get_viewport_rect().size.y-20,"Checkpoint tutorial hid Run below the phone")
 game.open_level(26)
 await process_frame
 await process_frame
 var port_cell=""
 for cell in game.level.fixed:
  if game.level.fixed[cell].has("entry_dir"): port_cell=cell; break
 var travel=Vector2(Puzzle.STEPS[int(game.level.fixed[port_cell].entry_dir)])
 var rect=game.cells[port_cell].get_global_rect()
 var extent=absf(travel.x)*rect.size.x+absf(travel.y)*rect.size.y
 marker_tap.position=rect.get_center()-travel*(extent*0.5-2); marker_tap.pressed=true
 Input.parse_input_event(marker_tap); await process_frame
 marker_tap.pressed=false; Input.parse_input_event(marker_tap); await process_frame
 check(game.status.text.contains("blue edge"),"Machine entrance marker swallowed the help tap")
 game.open_level(100)
 await process_frame
 await process_frame
 check(game.run_button.get_global_rect().end.y<=game.get_viewport_rect().size.y-20,"Advanced rules hid Run below the phone")
 # Top banner space and fixed controls on small phones, including three routes.
 for stage_id in [1,26,100,161,200]:
  game.open_level(stage_id); game._banner_height(60)
  await process_frame; await process_frame
  check(game.run_button.get_global_rect().end.y<=780,"Top banner pushed Run off screen at %d"%stage_id)
  check(game.route_grid.get_global_rect().position.y>=80,"Board overlaps top banner")
 game.route_grid.tracking=true
 var inset_before=game.margin.get_theme_constant("margin_top")
 game._banner_insets(90,0)
 check(game.margin.get_theme_constant("margin_top")==inset_before,"Banner moved the board during a gesture")
 game.route_grid.tracking=false; game._banner_insets(0,0)
 game.projects()
 check(game.screen=="projects" and game.content.get_child_count()>=10,"Project gallery missing districts")
 game.home()
 game.queue_free(); await process_frame
 # Journey nodes show progress and return focus to the next stop.
 progress.data=fixture(progress); progress.data.completed=range(1,8); progress.data.records={"1":{"stars":3,"clears":1}}
 game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
 game.show_journey(7); await process_frame; await process_frame; await process_frame
 check(game.screen=="map" and game.journey_canvas.stage_nodes.size()==20,"Journey map did not create 20 connected stage nodes")
 check(not game.journey_canvas.stage_nodes[8].disabled and game.journey_canvas.stage_nodes[9].disabled,"Journey map unlocked the wrong node")
 check(game.journey_canvas.star_strips[0].visible and not game.journey_canvas.star_strips[8].visible,"Journey mastery display is incorrect")
 check(game.map_hud.get_global_rect().end.y<=game.scroll.get_global_rect().position.y,"Journey HUD overlaps the map")
 game.journey_canvas.stage_nodes[8].pressed.emit()
 check(game.screen=="puzzle" and int(game.level.id)==8,"Journey node did not open its repair")
 progress.data=progress.fresh(); progress.data.tutorial_step=7; progress.data.completed=range(1,21); progress.data.coins=300
 game.open_level(21)
 check(game.screen=="gate","Direct entry bypassed a locked area")
 progress.unlock_area(1); game.area_gate(1); await process_frame; await process_frame
 check(game.screen=="map" and game.map_district==1,"Paid gate did not enter the next workshop map")
 game.queue_free(); await process_frame
 # Native bottom-banner space stays outside the road and long collection pages.
 progress.data=fixture(progress)
 game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
 game.show_journey(); await process_frame; await process_frame; await process_frame
 game._banner_insets(0,120); await process_frame; await process_frame; await process_frame
 var first_node=game.journey_canvas.stage_nodes[1].get_global_rect()
 check(first_node.end.y<=game.scroll.get_global_rect().end.y,"A loaded road banner clipped the active node")
 check(game.scroll.get_global_rect().end.y<=660,"Road content overlaps reserved bottom banner")
 game.scroll.scroll_vertical=0; await process_frame; await process_frame
 game._banner_insets(0,60); await process_frame; await process_frame
 check(game.scroll.scroll_vertical==0,"Banner resized the road back to an offscreen active node")
 for page in ["shop","projects"]:
  if page=="shop": game.shop()
  else: game.projects()
  game._banner_insets(0,60); await process_frame; await process_frame
  game.scroll.scroll_vertical=99999; await process_frame; await process_frame
  check(game.scroll.get_global_rect().end.y<=720,"Bottom banner overlaps %s content"%page)
  check(game.content.get_child(game.content.get_child_count()-1).get_global_rect().end.y<=game.scroll.get_global_rect().end.y+1,"Last %s card cannot scroll above the banner"%page)
 game._banner_insets(0,0); await process_frame; await process_frame
 check(game.margin.get_theme_constant("margin_bottom")==20,"No-fill banner left empty bottom space")
 game.queue_free(); await process_frame
 # Fresh installation opens level 1 and guides real actions; restart resumes Undo.
 progress.data=progress.fresh(); progress.data.settings.sound=false; progress.data.settings.reduced_motion=true
 game=load("res://scenes/main.tscn").instantiate(); root.add_child(game); await process_frame
 check(game.screen=="puzzle" and int(game.level.id)==1 and int(progress.data.tutorial_step)==0,"First launch did not open guided level 1")
 for child in game.coach.get_children():
  if child is Button: child.pressed.emit(); break
 check(int(progress.data.tutorial_step)==1,"Training welcome did not start")
 game.edit_cell("1,1"); check(int(progress.data.tutorial_step)==2,"Training placement did not advance")
 game.edit_cell("1,1"); check(int(progress.data.tutorial_step)==3,"Training rotation did not advance")
 await process_frame; await process_frame
 check(game.coin_label.get_global_rect().end.x<=340,"Training update pushed the coin badge outside the phone")
 game.open_level(1); game.undo()
 check(int(progress.data.tutorial_step)==4 and int(game.board["1,1"])==1,"Resumed training could not Undo")
 game.draw_route(["0,1","1,1","2,1","3,1","4,1"])
 check(int(progress.data.tutorial_step)==5,"Training drag did not advance")
 await game.run_puzzle()
 check(int(progress.data.tutorial_step)==6 and progress.data.coins==100 and progress.data.completed==[1],"Guided clear did not earn the ordinary repair reward")
 game.open_level(2); await process_frame; await process_frame
 check(not game.hint_button.disabled and game.hint_button.text=="Hint · 50 coins","Paid hint button is not visible during the lesson")
 check(game.hint_reward_button.visible and game.hint_reward_button.disabled and game.hint_reward_button.text=="+1 hint\nAd unavailable","Unavailable ad status is hidden during the lesson")
 progress.save(); progress.load_save()
 check(int(progress.data.tutorial_step)==6,"Training step did not survive a save reload")
 game.hint_button.pressed.emit()
 check(int(progress.data.tutorial_step)==7 and progress.data.coins==50 and game.board.size()==1,"Training granted a hint without payment")
 # Ad state and credit count stay on-screen; watching never spends a credit automatically.
 var hint_ads=root.get_node("Ads")
 hint_ads.loading=true; hint_ads.changed.emit()
 check(game.hint_reward_button.text=="+1 hint\nAd loading…" and game.hint_reward_button.disabled,"Loading status did not update in the fixed hint row")
 hint_ads.loading=false
 var earned_hint=FakeAd.new(); hint_ads.ad=earned_hint; hint_ads.changed.emit()
 check(not game.hint_reward_button.disabled and game.hint_reward_button.text.contains("Watch ad"),"Ready ad offer is hidden")
 var board_before=game.board.duplicate(); var balance_before=progress.data.coins
 game.hint_reward_button.pressed.emit()
 earned_hint.listener.on_user_earned_reward.call(null)
 earned_hint.listener.on_user_earned_reward.call(null)
 hint_ads._finish()
 check(progress.data.hint_credits==1 and game.board==board_before and progress.data.coins==balance_before,"Earning a credit applied a hint automatically or granted twice")
 check(game.hint_button.text=="Hint · credit (1)" and not game.hint_button.disabled,"Earned hint credit is not visible")
 game.hint_button.pressed.emit()
 check(progress.data.hint_credits==0 and game.board.size()==board_before.size()+1 and progress.data.coins==balance_before,"Using an earned credit charged coins or failed to place a belt")
 check(game.hint_button.text=="Hint · 50 coins","Hint price did not return after spending the last credit")
 earned_hint.listener=null; earned_hint.full_screen_content_callback=null; earned_hint=null
 game.queue_free(); await process_frame
 progress.data=progress.fresh()
 game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
 game.skip_training(); check(int(progress.data.tutorial_step)==7 and progress.data.coins==0,"Skipping training awarded coins or stayed active")
 game.queue_free(); await process_frame
 var ads=root.get_node("Ads")
 var fake=FakeAd.new(); ads.ad=fake
 var coins=progress.data.coins
 check(ads.show_reward("double","test-double"),"Ad did not start")
 check(not ads.show_reward("double","test-double"),"Concurrent ad accepted")
 fake.listener.on_user_earned_reward.call(null)
 fake.listener.on_user_earned_reward.call(null)
 check(progress.data.coins==coins+100,"Ad callback did not grant exactly once")
 var old_callbacks=fake.full_screen_content_callback
 ads._finish()
 fake=FakeAd.new(); ads.ad=fake
 coins=progress.data.coins
 ads.show_reward("double","test-cancel")
 old_callbacks.on_ad_dismissed_full_screen_content.call()
 check(ads.pending=="double","Stale dismissal ended a newer rewarded ad")
 old_callbacks=null
 ads._finish()
 check(progress.data.coins==coins,"Cancelled ad paid coins")
 fake.listener.on_user_earned_reward.call(null)
 check(progress.data.coins==coins,"Stale callback paid coins")
 fake=FakeAd.new(); ads.ad=fake
 ads.show_reward("hint","test-hint")
 fake.listener.on_user_earned_reward.call(null)
 check(progress.data.hint_credits==1,"Hint ad did not grant credit")
 ads._finish()
 # Rewarded interstitial uses its own unit/ad and pays only on earned callback.
 var bonus=FakeBonus.new(); ads.rewarded_interstitial=bonus
 ads.set_context("completion"); ads.last_full_screen_ms=-100000; ads.rewarded_on_completion=false
 coins=progress.data.coins
 check(ads.show_reward("bonus","bonus:test"),"Rewarded interstitial did not start")
 check(not ads.show_reward("bonus","bonus:concurrent"),"Concurrent rewarded interstitial accepted")
 bonus.listener.on_user_earned_reward.call(null); bonus.listener.on_user_earned_reward.call(null)
 check(progress.data.coins==coins+100,"Rewarded interstitial paid more than once")
 var stale_bonus=bonus.listener
 ads._finish(); check(ads.rewarded_on_completion,"Rewarded interstitial did not suppress the next ordinary interstitial")
 bonus.listener=null; bonus.full_screen_content_callback=null
 bonus=FakeBonus.new(); ads.rewarded_interstitial=bonus; ads.last_full_screen_ms=-100000; ads.rewarded_on_completion=false
 coins=progress.data.coins; ads.show_reward("bonus","bonus:cancel")
 stale_bonus.on_user_earned_reward.call(null)
 check(progress.data.coins==coins,"Stale rewarded interstitial callback paid coins")
 bonus.full_screen_content_callback.on_ad_failed_to_show_full_screen_content.call(null)
 bonus.listener.on_user_earned_reward.call(null)
 check(progress.data.coins==coins and not ads.full_screen,"Failed or cancelled rewarded interstitial paid coins or blocked play")
 bonus.listener=null; bonus.full_screen_content_callback=null; stale_bonus=null; bonus=null
 var banner=FakeBanner.new(); ads.banner=banner; ads.banner_ready=true
 var insets=[0,0]
 ads.banner_insets_changed.connect(func(top,bottom): insets[0]=top; insets[1]=bottom)
 progress.data.completed=[]; ads.set_context("puzzle")
 check(banner.shown and banner.edge==AdPosition.TOP.value and insets==[60,0],"Puzzle banner is not at top with reserved space")
 for page in ["home","map","gate","completion","shop","projects","milestones","settings"]:
  ads.set_context(page)
  check(banner.shown and banner.edge==AdPosition.BOTTOM.value and insets==[0,60],"Bottom banner missing or misplaced on %s for a new player"%page)
 ads.full_screen=true; ads.set_context("puzzle")
 check(not banner.shown and insets==[0,0],"Banner visible beneath a fullscreen ad")
 ads.full_screen=false; ads.set_context("map")
 check(banner.shown and insets==[0,60],"Road banner did not return after a full-screen ad")
 for page in ["diagnostics","promo",""]:
  ads.set_context(page)
  check(not banner.shown and insets==[0,0],"Banner visible in internal context %s"%page)
 ads.set_context("map"); ads.banner_ready=false; ads.set_context("map")
 check(not banner.shown and insets==[0,0],"Unloaded road banner left reserved space")
 ads.banner_ready=true; ads.set_context("map")
 ads.banner=null; banner=null; ads.banner_ready=false
 var navigations=[0]
 ads.next_repair(true,6,func(): navigations[0]+=1)
 check(navigations[0]==1,"Unavailable interstitial blocked navigation")
 ads.eligible_completions=3; ads.session_start_ms=-200000; ads.last_full_screen_ms=-200000
 ads.rewarded_on_completion=false
 check(ads.interstitial_eligible(),"Interstitial eligibility failed")
 ads.rewarded_on_completion=true
 check(not ads.interstitial_eligible(),"Rewarded did not suppress interstitial")
 ads.rewarded_on_completion=false; ads.interstitial_count=3
 check(not ads.interstitial_eligible(),"Session cap ignored")
 ads.interstitial_count=0; ads.last_full_screen_ms=Time.get_ticks_msec()
 check(not ads.interstitial_eligible(),"Cooldown ignored")
 var inter=FakeInterstitial.new(); ads.interstitial=inter
 ads.show_interstitial(func(): navigations[0]+=1)
 check(inter.shown and ads.full_screen,"Interstitial did not show")
 inter.full_screen_content_callback.on_ad_dismissed_full_screen_content.call()
 check(navigations[0]==2 and not ads.full_screen,"Interstitial did not continue exactly once")
 inter.full_screen_content_callback.on_ad_dismissed_full_screen_content.call()
 check(navigations[0]==2,"Duplicate dismissal navigated twice")
 inter.full_screen_content_callback=null
 inter=FakeInterstitial.new(); ads.interstitial=inter
 ads.show_interstitial(func(): navigations[0]+=1)
 inter.full_screen_content_callback.on_ad_failed_to_show_full_screen_content.call(null)
 check(navigations[0]==3 and not ads.full_screen,"Interstitial failure blocked navigation")
 inter.full_screen_content_callback=null
 inter=null
 fake.listener=null
 fake.full_screen_content_callback=null
 fake=null
 progress.data=original
 for path in save_snapshot:
  if save_snapshot[path]==null:
   if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
  else:
   var restore=FileAccess.open(path,FileAccess.WRITE); restore.store_buffer(save_snapshot[path]); restore.close()
 # Desktop addon mocks are static Nodes; release them explicitly in this test harness.
 if OS.get_name()!="Android":
  var factory=load("res://addons/admob/internal/mock/mock_admob_factory.gd")
  for mock in factory._mocks.values():
   if is_instance_valid(mock) and mock is Node: mock.free()
  factory._mocks.clear()
 print("Workshop suite: %d checks, %d failures"%[checks,failures.size()])
 quit(0 if failures.is_empty() else 1)
