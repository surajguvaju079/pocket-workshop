extends SceneTree
func _initialize() -> void: call_deferred("capture")
func pause_frames(count: int) -> void:
 for i in range(count): await process_frame
func capture() -> void:
 var progress=root.get_node("Progress")
 var backup=progress.data.duplicate(true)
 progress.data=progress.fresh(); progress.data.tutorial_step=7; progress.data.areas_unlocked=range(10)
 var hook="repair"
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--hook="): hook=arg.trim_prefix("--hook=")
 var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
 await pause_frames(30)
 if hook=="repair":
  game.clear_page("promo")
  game.header("A little care goes a long way","A new life awaits")
  var broken=load("res://scripts/repair.gd").new(); broken.completed_parts=1; game.content.add_child(broken)
  game.label("One puzzle. One more piece of this chair.",24)
  await pause_frames(60)
 game.open_level(21 if hook=="route" else 1)
 await pause_frames(40)
 for key in game.level.solution:
  game.board[key]=int(game.level.solution[key])
  game.refresh_board()
  await pause_frames(15)
 await pause_frames(25)
 await game.run_puzzle()
 await pause_frames(65)
 if hook=="town":
  game.home()
  await pause_frames(90)
 progress.data=backup; progress.save()
 game.queue_free(); await process_frame
 quit()
