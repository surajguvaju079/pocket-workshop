extends SceneTree
var game: Control
var backup: Dictionary
func _initialize() -> void: call_deferred("setup")
func shot(name: String) -> void:
 await create_timer(0.3).timeout
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://build/"+name+".png")
func setup() -> void:
 var progress=root.get_node("Progress")
 backup=progress.data.duplicate(true)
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
  game.level_map(); await shot("map"+suffix)
  game.shop(); await shot("shop"+suffix)
  game.scroll.set_deferred("scroll_vertical",99999); await shot("shop-end"+suffix)
  game.settings(); await shot("settings"+suffix)
  progress.data.settings.contrast=true; progress.data.settings.reduced_motion=true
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
 progress.data=backup; progress.save()
 game.queue_free(); await process_frame
 quit()
