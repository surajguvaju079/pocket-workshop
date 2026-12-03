extends SceneTree
const Puzzle=preload("res://scripts/puzzle.gd")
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
func check(value: bool, message: String) -> void:
 checks+=1
 if not value: failures.append(message); push_error(message)
func _initialize() -> void:
 call_deferred("run")
func run() -> void:
 var progress=root.get_node("Progress")
 var original=progress.data.duplicate(true)
 for level in progress.levels:
  var result=Puzzle.simulate(level,level.solution)
  check(result.ok,"Reference solution failed: %d %s"%[int(level.id),result.message])
  check(level.solution.size()==int(level.inventory),"Inventory mismatch")
  check(not Puzzle.simulate(level,{}).ok,"Empty board passed")
  var broken=level.solution.duplicate(); broken.erase(broken.keys()[0])
  check(not Puzzle.simulate(level,broken).ok,"Missing conveyor passed")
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
 check(progress.grant("double:1",100),"Double grant failed")
 check(not progress.grant("double:1",100),"Duplicate rewarded callback granted")
 check(progress.data.coins==200,"Double total wrong")
 check(progress.complete(1,true),"Daily failed")
 check(not progress.complete(1,true),"Duplicate daily granted")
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
 game.settings(); game.ad_diagnostics(); game.open_level(1)
 await process_frame
 await process_frame
 check(game.coin_label.size.y<48,"Coin badge wraps on phone")
 check(game.run_button.get_global_rect().end.y<=game.get_viewport_rect().size.y-20,"Run is below the phone viewport")
 check(game.run_button.get_global_rect().end.x<=game.get_viewport_rect().size.x-20,"Puzzle controls overflow horizontally")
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
 progress.data=original; progress.save()
 # Desktop addon mocks are static Nodes; release them explicitly in this test harness.
 if OS.get_name()!="Android":
  var factory=load("res://addons/admob/internal/mock/mock_admob_factory.gd")
  for mock in factory._mocks.values():
   if is_instance_valid(mock) and mock is Node: mock.free()
  factory._mocks.clear()
 print("Workshop suite: %d checks, %d failures"%[checks,failures.size()])
 quit(0 if failures.is_empty() else 1)
