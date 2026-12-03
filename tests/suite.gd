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
var failures: Array=[]
var checks := 0
var save_snapshot: Dictionary = {}
func check(value: bool, message: String) -> void:
 checks+=1
 if not value: failures.append(message); push_error(message)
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
 progress.data=progress.fresh()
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
 var legacy=progress.fresh()
 legacy.erase("hidden_decorations")
 legacy.settings.erase("contrast"); legacy.settings.erase("reduced_motion")
 check(progress.valid_save(legacy),"Legacy save rejected")
 progress.data=progress.fresh()
 progress.toggle_decoration("0_0")
 check(not "0_0" in progress.visible_decorations(),"Hidden decoration visible")
 progress.toggle_decoration("0_0")
 check("0_0" in progress.visible_decorations(),"Owned decoration not restored")
 progress.toggle_decoration("unowned")
 check(not "unowned" in progress.data.hidden_decorations,"Unowned decoration toggled")
 # Expansion mechanics, backward compatibility and optional progression.
 check(progress.levels.size()==100 and progress.districts.size()==5,"Campaign expansion count incorrect")
 for district in range(5): check(RepairView.build_parts(district).size()==20,"Project does not have 20 repairable components")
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
 check(filled.get_pixel(24,24).a>0.9 and outline.get_pixel(24,24).a<0.1,"Earned star center is not filled")
 check(filled.get_pixel(24,24).r>0.8 and filled.get_pixel(24,24).g>0.5,"Earned star is not gold")
 var tint=progress.levels[60].duplicate(true)
 tint.deliveries[0].recipe=[]
 check(not Puzzle.simulate(tint,tint.solution).ok,"Tint processing was not required")
 var mixed=progress.levels[99].duplicate(true)
 mixed.deliveries[0].recipe=["paint","cut","polish"]
 check(not Puzzle.simulate(mixed,mixed.solution).ok,"Mixed tint recipe order ignored")
 var old=progress.fresh(); old.erase("records")
 old.completed=range(1,61); old.coins=4321; old.hint_credits=4
 progress.data=old; progress.save(); progress.load_save()
 check(progress.unlocked()==61,"Existing 60-stage save did not unlock Color Studio")
 check(progress.project_parts(0)==20 and progress.project_parts(2)==20 and progress.project_parts(3)==0,"Legacy progress did not restore the correct project parts")
 check(progress.data.coins==4321 and progress.data.hint_credits==4 and progress.data.records.is_empty(),"Legacy migration lost balances or defaults")
 progress.data=progress.fresh()
 check(not progress.claim_milestone("first"),"Locked milestone paid coins")
 check(not progress.complete(100,false),"Locked repair granted completion")
 for id in range(1,101): check(progress.complete(id,false),"Expansion progression blocked at %d"%id)
 check(progress.unlocked()==100 and progress.data.coins==10000,"Full campaign rewards or final unlock incorrect")
 for district in range(5): check(progress.project_parts(district)==20,"Completed district did not finish its object")
 check(progress.record_clear(100,1,0)==3,"Smooth unaided repair did not earn 3 stars")
 check(progress.record_clear(100,2,0)==2,"Unaided retry did not earn 2 stars")
 check(progress.record_clear(100,1,1)==1,"Hint-assisted repair did not earn 1 star")
 check(progress.data.records["100"].stars==3 and progress.star_count()==3,"Replay reduced personal best")
 check(progress.claim_milestone("first"),"Eligible milestone could not be claimed")
 check(not progress.claim_milestone("first"),"Milestone paid twice")
 check(progress.data.coins==10050,"Milestone reward amount wrong")
 progress.save(); progress.load_save()
 check(progress.star_count()==3 and not progress.claim_milestone("first"),"Stars/claimed milestone did not persist")
 var malformed=progress.data.duplicate(true); malformed.records["100"].stars=4
 check(not progress.valid_save(malformed),"Invalid mastery record accepted")
 malformed=progress.data.duplicate(true); malformed.completed[0]=2
 check(not progress.valid_save(malformed),"Duplicate completed stages accepted")
 progress.data=progress.fresh()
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
 progress.data.completed=range(1,101); game.home()
 check(game.content.get_children().any(func(child): return child is Button and child.text=="Revisit your workshops"),"Completed campaign still offers a nonexistent next repair")
 progress.data=progress.fresh(); progress.data.settings.sound=false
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
 game.hint(); check(game.board.size()==1,"Free hint failed")
 check(game.hint_button.text=="Hint · 50 coins","Hint price did not update")
 game.board=level.solution.duplicate()
 await game.run_puzzle()
 check(game.screen=="completion","Completion screen not reached")
 await process_frame
 await process_frame
 check(game.content.get_combined_minimum_size().y<=game.scroll.size.y,"Mastery reward pushed completion actions below the phone viewport")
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
 game.home()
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
