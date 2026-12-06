extends SceneTree
const Puzzle=preload("res://scripts/puzzle.gd")
var game: Control
var backup: Dictionary
var save_snapshot: Dictionary = {}
func _initialize() -> void: call_deferred("setup")
func shot(name: String) -> void:
 await create_timer(1.1 if game.screen=="completion" else 0.3).timeout
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://build/"+name+".png")
func setup() -> void:
 var progress=root.get_node("Progress")
 backup=progress.data.duplicate(true)
 for suffix in ["",".bak"]:
  var path=progress.PATH+suffix
  save_snapshot[path]=FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else null
 progress.data=progress.fresh(); progress.data.tutorial_step=7; progress.data.areas_unlocked=range(15)
 game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
 for dimensions in [Vector2i(432,900),Vector2i(360,800)]:
  root.size=dimensions; root.content_scale_size=dimensions
  await process_frame; await process_frame
  progress.data=progress.fresh(); progress.data.tutorial_step=7; progress.data.areas_unlocked=range(15)
  var suffix="-%dx%d"%[dimensions.x,dimensions.y]
  if "--restart" in OS.get_cmdline_user_args():
   for id in range(1,4):
    progress.complete(id,false); progress.record_clear(id,1 if id==3 else 2,1 if id==1 else 0)
   progress.save(); progress.data=progress.fresh(); progress.load_save()
   game.map_district=0; game.level_map(); await shot("stars-after-reopen"+suffix)
   game.open_level(1); game._banner_insets(60,60); await shot("gameplay-banner-free"+suffix)
   game.board=game.level.solution.duplicate(); await game.run_puzzle()
   game._banner_insets(60,60); await shot("completion-banner-free"+suffix)
   continue
  if "--large" in OS.get_cmdline_user_args():
   for stage_id in [201,240,241,300]:
    game.open_level(stage_id); game._banner_height(60)
    await shot("large-%d"%stage_id+suffix)
    game.board=game.level.solution.duplicate(); game.refresh_board(); await shot("large-solved-%d"%stage_id+suffix)
   game.board_view.transform_board(1.8,game.board_view.get_global_rect().get_center(),Vector2.ZERO)
   await shot("large-zoomed"+suffix)
   progress.data.completed=range(1,301); game.level=progress.levels[299]; game.completed_first=true; game.earned_stars=3
   game.completion(); await shot("grand-restoration"+suffix)
   game.projects(); await process_frame; await process_frame; await process_frame
   game.scroll.scroll_vertical=99999; await shot("new-projects"+suffix)
   game.map_district=14; game.level_map(); await shot("final-journey"+suffix)
   continue
  if "--pairs" in OS.get_cmdline_user_args():
   game.open_level(1); await shot("simple-controls"+suffix)
   for stage_id in [26,181,191,200]:
    game.open_level(stage_id); game.board=game.level.solution.duplicate(); game.refresh_board(); await shot("letter-pairs-%d"%stage_id+suffix)
   var result=Puzzle.simulate(game.level,game.board)
   for lane in range(4):
    game.track_renderer.start_flow(result.trails[lane],lane,0.1,true); game.track_renderer.finish_flow()
   game.track_renderer.start_flow(result.trails[4],4,2.0,false); await shot("five-pair-flow"+suffix)
   progress.data=progress.fresh(); game.resume_training(); progress.training_step(1); game.update_coach(); game.refresh_board()
   game.edit_cell("1,1"); game.edit_cell("1,1"); await shot("training-erase"+suffix)
   continue
  if "--tracks" in OS.get_cmdline_user_args():
   game.open_level(1)
   game.preview_route(["0,1","1,1","2,1","3,1","4,1"]); await shot("tracks-preview"+suffix)
   game.board=game.level.solution.duplicate(); game.refresh_board(); await shot("tracks-green"+suffix)
   var result=Puzzle.simulate(game.level,game.board)
   game.track_renderer.start_flow(result.trails[0],0,2.0,false); await shot("tracks-flow"+suffix)
   game.open_level(200); game.board=game.level.solution.duplicate(); game.refresh_board(); await shot("tracks-three"+suffix)
   result=Puzzle.simulate(game.level,game.board)
   for lane in range(2):
    game.track_renderer.start_flow(result.trails[lane],lane,0.1,true); game.track_renderer.finish_flow()
   game.track_renderer.start_flow(result.trails[2],2,2.0,false); await shot("tracks-three-flow"+suffix)
   game.open_level(4); game.board=game.level.solution.duplicate(); game.refresh_board(); await shot("tracks-checkpoints"+suffix)
   continue
  if "--bottom-banners" in OS.get_cmdline_user_args():
   game.show_journey(); await process_frame; await process_frame; await process_frame
   game._banner_insets(0,60); await shot("road-bottom-banner"+suffix)
   game.projects(); game._banner_insets(0,60)
   game.scroll.set_deferred("scroll_vertical",99999); await shot("projects-bottom-banner"+suffix)
   game.shop(); game._banner_insets(0,60)
   game.scroll.set_deferred("scroll_vertical",99999); await shot("shop-bottom-banner"+suffix)
   continue
  if "--journey" in OS.get_cmdline_user_args():
   progress.data.coins=950; progress.data.completed=range(1,8)
   for id in range(1,8): progress.data.records[str(id)]={"stars":3 if id%3==0 else 2,"clears":1}
   game.show_journey(7); await shot("journey-current"+suffix)
   game.scroll.set_deferred("scroll_vertical",0); await shot("journey-ahead"+suffix)
   game.home(); await shot("town-art"+suffix)
   progress.data.completed=range(1,21); progress.data.areas_unlocked=[0]; progress.data.coins=650
   game.area_gate(1); await shot("area-gate"+suffix)
   progress.unlock_area(1); game.area_gate(1); await shot("journey-next-area"+suffix)
   game.open_level(21); await shot("hint-ad-prefix"+suffix)
   continue
  if "--controls" in OS.get_cmdline_user_args():
   progress.data.coins=100
   game.open_level(1); await shot("controls-paid"+suffix)
   progress.data.hint_credits=2; game.refresh_board(); await shot("controls-credits"+suffix)
   progress.data.hint_credits=0
   game.open_level(200); await process_frame; await process_frame
   game._banner_height(60); await shot("controls-banner"+suffix)
   game.shop(); await shot("shop"+suffix)
   game.scroll.set_deferred("scroll_vertical",99999); await shot("shop-end"+suffix)
   game.projects(); await shot("projects"+suffix)
   game.scroll.set_deferred("scroll_vertical",99999); await shot("projects-end"+suffix)
   continue
  game.home(); await shot("town"+suffix)
  game.open_level(1); await shot("puzzle"+suffix)
  game.how_to_play(); await shot("help"+suffix)
  game.get_child(game.get_child_count()-1).queue_free()
  await process_frame
  game.board=game.level.solution.duplicate(); await game.run_puzzle(); await shot("repair"+suffix)
  for count in [2,4,8,12,20]:
   progress.data.completed=range(1,count+1)
   game.level=progress.levels[count-1]; game.completed_first=true; game.earned_stars=3
   game.completion(); await shot("chair-part-%02d"%count+suffix)
  progress.data.completed=[1]
  game.level_map(); await shot("map"+suffix)
  game.shop(); await shot("shop"+suffix)
  game.scroll.set_deferred("scroll_vertical",99999); await shot("shop-end"+suffix)
  game.settings(); await shot("settings"+suffix)
  progress.data.settings.contrast=true; progress.data.settings.reduced_motion=true
  game.open_level(4); await shot("checkpoint-puzzle"+suffix)
  game.open_level(26); await shot("entrance-puzzle"+suffix)
  game.open_level(21); await shot("accessible-puzzle"+suffix)
  game.open_level(41); await shot("paired-puzzle"+suffix)
  progress.data.completed=range(1,61)
  game.open_level(61); await shot("tint-puzzle"+suffix)
  game.board=game.level.solution.duplicate(); await game.run_puzzle(); await shot("tint-repair"+suffix)
  game.open_level(100); await shot("master-puzzle"+suffix)
  game.open_level(200); await shot("three-route-puzzle"+suffix)
  game._banner_height(60); await shot("play-banner-space"+suffix)
  progress.data.coins=100; game.refresh_board(); await shot("hint-options"+suffix)
  progress.data.hint_credits=2; game.refresh_board(); await shot("hint-credits"+suffix)
  progress.data.hint_credits=0
  progress.data.completed=range(1,188)
  game.projects(); await shot("projects"+suffix)
  game.scroll.set_deferred("scroll_vertical",99999); await shot("projects-end"+suffix)
  game.milestones(); await shot("milestones"+suffix)
  game.map_district=3; game.level_map(); await shot("studio-map"+suffix)
  game.home(); game._banner_height(60); await shot("banner-space"+suffix)
  progress.data=progress.fresh(); game.resume_training(); await shot("training-welcome"+suffix)
  progress.training_step(1); game.update_coach(); game.refresh_board(); game._banner_height(60); await shot("training-place"+suffix)
  game.edit_cell("1,1"); game.edit_cell("1,1"); await shot("training-erase"+suffix)
  game.erase_button.pressed.emit(); game.edit_cell("1,1"); await shot("training-draw"+suffix)
  progress.data.settings.contrast=false; progress.data.settings.reduced_motion=false
 progress.data=backup
 for path in save_snapshot:
  if save_snapshot[path]==null:
   if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
  else:
   var restore=FileAccess.open(path,FileAccess.WRITE); restore.store_buffer(save_snapshot[path]); restore.close()
 game.queue_free(); await process_frame
 if OS.get_name()!="Android":
  var factory=load("res://addons/admob/internal/mock/mock_admob_factory.gd")
  for mock in factory._mocks.values():
   if is_instance_valid(mock) and mock is Node: mock.free()
  factory._mocks.clear()
 quit()
