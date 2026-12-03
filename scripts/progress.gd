extends Node
const PATH = "user://workshop.json"
var data: Dictionary = {}
var levels: Array = []
var recovered := false
func _ready() -> void:
 levels = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
 load_save()
func fresh() -> Dictionary:
 return {"version":1,"coins":0,"completed":[],"owned":["0_0"],"boards":{},"hints":{},"hint_credits":0,"transactions":[],"hidden_decorations":[],"daily":"","settings":{"sound":true,"haptics":true,"analytics":false,"reduced_motion":false,"contrast":false}}
func load_save() -> void:
 data = fresh()
 for path in [PATH,PATH+".bak"]:
  if not FileAccess.file_exists(path): continue
  var parser=JSON.new()
  if parser.parse(FileAccess.get_file_as_string(path))!=OK: continue
  var parsed=parser.data
  if valid_save(parsed):
   data.merge(parsed,true)
   for option in fresh().settings:
    if not data.settings.has(option): data.settings[option]=fresh().settings[option]
   recovered=path.ends_with(".bak")
   return
func valid_save(value: Variant) -> bool:
 if not value is Dictionary: return false
 var defaults=fresh()
 for field in defaults:
  if not value.has(field):
   if field in ["hint_credits","hidden_decorations"]: continue
   return false
  if typeof(value[field])!=typeof(defaults[field]):
   if not (defaults[field] is int and (value[field] is float or value[field] is int)): return false
 if int(value.version)!=1 or value.coins<0: return false
 for option in defaults.settings:
  if option in ["reduced_motion","contrast"] and not value.settings.has(option): continue
  if not value.settings.get(option) is bool: return false
 for id in value.completed:
  if not (id is float or id is int) or id<1 or id>60: return false
 if not value.completed.is_empty() and value.completed.size()!=int(value.completed.max()): return false
 for id in value.boards:
  if not value.boards[id] is Dictionary: return false
  for cell in value.boards[id]:
   if not cell is String or cell.split(",").size()!=2: return false
   var xy=cell.split(",")
   if not xy[0].is_valid_int() or not xy[1].is_valid_int(): return false
   if int(xy[0])<0 or int(xy[0])>5 or int(xy[1])<0 or int(xy[1])>5: return false
   var d=value.boards[id][cell]
   if not (d is float or d is int) or d<0 or d>3: return false
 return true
func save() -> void:
 var file = FileAccess.open(PATH+".tmp",FileAccess.WRITE)
 if file == null: push_error("Could not save workshop"); return
 file.store_string(JSON.stringify(data))
 file.close()
 if FileAccess.file_exists(PATH) and not recovered: DirAccess.copy_absolute(PATH,PATH+".bak")
 recovered=false
 DirAccess.rename_absolute(PATH+".tmp",PATH)
func unlocked() -> int:
 return mini(60,data.completed.size()+1)
func date() -> String:
 return Time.get_date_string_from_system(true)
func daily_id() -> int:
 return 1+int(date().replace("-", ""))%maxi(1,data.completed.size())
func grant(transaction: String, amount: int) -> bool:
 if transaction in data.transactions: return false
 data.transactions.append(transaction)
 data.coins += amount
 save()
 return true
func complete(id: int, daily: bool) -> bool:
 if daily:
  if data.daily==date(): return false
  data.daily=date()
  return grant("daily:"+date(),100)
 if id in data.completed: return false
 data.completed.append(id)
 return grant("level:%d"%id,100)
func purchase(id: String, price: int) -> bool:
 if id in data.owned or data.coins<price: return false
 data.coins-=price
 data.owned.append(id)
 save()
 return true

func visible_decorations() -> Array:
 return data.owned.filter(func(id): return not id in data.hidden_decorations)
func toggle_decoration(id: String) -> void:
 if not id in data.owned: return
 if id in data.hidden_decorations: data.hidden_decorations.erase(id)
 else: data.hidden_decorations.append(id)
 save()
