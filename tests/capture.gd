extends SceneTree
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
 progress.data=progress.fresh()
 game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
 for dimensions in [Vector2i(432,900),Vector2i(360,800)]:
  root.size=dimensions; root.content_scale_size=dimensions
  progress.data=progress.fresh()
  var suffix="-%dx%d"%[dimensions.x,dimensions.y]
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
  game.milestones(); await shot("milestones"+suffix)
  game.map_district=3; game.level_map(); await shot("studio-map"+suffix)
  game.home(); game._banner_height(60); await shot("banner-space"+suffix)
  progress.data.settings.contrast=false; progress.data.settings.reduced_motion=false
 progress.data=backup
 for path in save_snapshot:
  if save_snapshot[path]==null:
   if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
  else:
   var restore=FileAccess.open(path,FileAccess.WRITE); restore.store_buffer(save_snapshot[path]); restore.close()
 game.queue_free(); await process_frame
 quit()
