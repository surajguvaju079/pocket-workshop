extends Node
const PATH = "user://workshop.json"
const AREA_COST = 300
const AREA_STARS = 30
var data: Dictionary = {}
var levels: Array = []
var districts: Array = []
const MILESTONES = [
 {"id":"first","name":"A fresh start","metric":"repairs","target":1,"coins":50},
 {"id":"ten","name":"Finding your flow","metric":"repairs","target":10,"coins":150},
 {"id":"thirty","name":"Neighborhood helper","metric":"repairs","target":30,"coins":200},
 {"id":"sixty","name":"Town craftsperson","metric":"repairs","target":60,"coins":300},
 {"id":"hundred","name":"A town transformed","metric":"repairs","target":100,"coins":500},
 {"id":"onefifty","name":"Beyond the neighborhood","metric":"repairs","target":150,"coins":600},
 {"id":"twohundred","name":"Seasoned restorer","metric":"repairs","target":200,"coins":1000},
 {"id":"twofifty","name":"Across the waterfront","metric":"repairs","target":250,"coins":750},
 {"id":"threehundred","name":"Grand restoration","metric":"repairs","target":300,"coins":1200},
 {"id":"stars30","name":"Thoughtful routes","metric":"stars","target":30,"coins":100},
 {"id":"stars150","name":"Master of the workshop","metric":"stars","target":150,"coins":300},
 {"id":"stars300","name":"Precision craftsperson","metric":"stars","target":300,"coins":500},
 {"id":"stars450","name":"Master of every colour","metric":"stars","target":450,"coins":750}
]
var recovered := false
func _ready() -> void:
 levels = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
 districts = JSON.parse_string(FileAccess.get_file_as_string("res://data/districts.json"))
 load_save()
func fresh() -> Dictionary:
 return {"areas_unlocked":[0],"tutorial_step":0,"records":{},"version":1,"coins":0,"completed":[],"owned":["0_0"],"boards":{},"hints":{},"hint_credits":0,"transactions":[],"hidden_decorations":[],"daily":"","settings":{"sound":true,"haptics":true,"analytics":false,"reduced_motion":false,"contrast":false}}
func load_save() -> void:
 data = fresh()
 for path in [PATH,PATH+".bak"]:
  if not FileAccess.file_exists(path): continue
  var parser=JSON.new()
  if parser.parse(FileAccess.get_file_as_string(path))!=OK: continue
  var parsed=parser.data
  if valid_save(parsed):
   data.merge(parsed,true)
   # JSON numbers become floats; Array.has() distinguishes float and int IDs.
   # Restore integer identity so completed nodes, stars and replay checks survive restarts.
   data.completed=data.completed.map(func(id): return int(id))
   data.areas_unlocked=data.areas_unlocked.map(func(id): return int(id))
   if not parsed.has("areas_unlocked"):
    data.areas_unlocked=range(mini(districts.size(),int(parsed.completed.size()/20)+1))
   if not parsed.has("tutorial_step") and not parsed.completed.is_empty(): data.tutorial_step=7
   for option in fresh().settings:
    if not data.settings.has(option): data.settings[option]=fresh().settings[option]
   recovered=path.ends_with(".bak")
   return
func valid_save(value: Variant) -> bool:
 if not value is Dictionary: return false
 var defaults=fresh()
 for field in defaults:
  if not value.has(field):
   if field in ["hint_credits","hidden_decorations","records","tutorial_step","areas_unlocked"]: continue
   return false
  if typeof(value[field])!=typeof(defaults[field]):
   if not (defaults[field] is int and (value[field] is float or value[field] is int)): return false
 if value.has("areas_unlocked"):
  var areas=value.areas_unlocked
  if areas.is_empty() or areas.size()>districts.size(): return false
  for i in range(areas.size()):
   if not (areas[i] is float or areas[i] is int) or areas[i]!=i: return false
 if int(value.version)!=1 or value.coins<0: return false
 var tutorial=value.get("tutorial_step",0)
 if tutorial<0 or tutorial>7 or tutorial!=int(tutorial): return false
 if value.get("hint_credits",0)<0: return false
 for option in defaults.settings:
  if option in ["reduced_motion","contrast"] and not value.settings.has(option): continue
  if not value.settings.get(option) is bool: return false
 for id in value.completed:
  if not (id is float or id is int) or id<1 or id>levels.size() or id!=int(id): return false
 var unique: Dictionary={}
 for id in value.completed: unique[int(id)]=true
 if unique.size()!=value.completed.size(): return false
 if not value.completed.is_empty() and value.completed.size()!=int(value.completed.max()): return false
 for id in value.get("records",{}):
  if not str(id).is_valid_int() or int(id)<1 or int(id)>levels.size(): return false
  var record=value.records[id]
  if not record is Dictionary: return false
  for field in ["stars","clears"]:
   if not record.get(field) is float and not record.get(field) is int: return false
   if record[field]<0 or record[field]!=int(record[field]): return false
  if record.stars>3: return false
 for id in value.boards:
  if not str(id).is_valid_int() or int(id)<1 or int(id)>levels.size(): return false
  var board_size=int(levels[int(id)-1].size)
  if not value.boards[id] is Dictionary: return false
  for cell in value.boards[id]:
   if not cell is String or cell.split(",").size()!=2: return false
   var xy=cell.split(",")
   if not xy[0].is_valid_int() or not xy[1].is_valid_int(): return false
   if int(xy[0])<0 or int(xy[0])>=board_size or int(xy[1])<0 or int(xy[1])>=board_size: return false
   var d=value.boards[id][cell]
   if not (d is float or d is int) or d<0 or d>3 or d!=int(d): return false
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
 return mini(next_stage(),data.areas_unlocked.size()*20)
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
 if id<1 or id>levels.size() or id>unlocked(): return false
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

func star_count() -> int:
 var total=0
 for record in data.records.values(): total+=int(record.stars)
 return total
func record_clear(id: int, attempts: int, hints_taken: int) -> int:
 if not id in data.completed or attempts<1 or hints_taken<0: return 0
 var stars=1+(1 if hints_taken==0 else 0)+(1 if hints_taken==0 and attempts==1 else 0)
 var record: Dictionary=data.records.get(str(id),{"stars":0,"clears":0})
 record.stars=maxi(int(record.stars),stars); record.clears+=1
 data.records[str(id)]=record
 save()
 return stars
func milestone_value(goal: Dictionary) -> int:
 return star_count() if goal.metric=="stars" else data.completed.size()
func claim_milestone(id: String) -> bool:
 for goal in MILESTONES:
  if goal.id==id and milestone_value(goal)>=int(goal.target):
   return grant("milestone:"+id,int(goal.coins))
 return false
func ready_milestones() -> int:
 var count=0
 for goal in MILESTONES:
  if milestone_value(goal)>=int(goal.target) and not "milestone:"+str(goal.id) in data.transactions: count+=1
 return count

func project_parts(district: int) -> int:
 var count=0
 for id in data.completed:
  if int(id)>district*20 and int(id)<=(district+1)*20: count+=1
 return mini(20,count)

func spend_hint() -> bool:
 if data.hint_credits>0: data.hint_credits-=1
 elif data.coins>=50: data.coins-=50
 else: return false
 # The caller saves payment, hint count and belt placement in one atomic write.
 return true

func training_step(step: int) -> void:
 data.tutorial_step=clampi(step,0,7)
 save()

func next_stage() -> int:
 return mini(levels.size(),data.completed.size()+1)
func area_open(index: int) -> bool:
 return index>=0 and index<data.areas_unlocked.size()
func area_ready(index: int) -> bool:
 return index>0 and index<districts.size() and area_open(index-1) and project_parts(index-1)==20
func area_stars(index: int) -> int:
 var total=0
 for id in range(index*20+1,(index+1)*20+1):
  total+=int(data.records.get(str(id),{}).get("stars",0))
 return total
func unlock_area(index: int, use_stars: bool=false) -> bool:
 if area_open(index) or not area_ready(index) or index!=data.areas_unlocked.size(): return false
 if use_stars:
  if area_stars(index-1)<AREA_STARS: return false
 elif data.coins<AREA_COST: return false
 else: data.coins-=AREA_COST
 data.areas_unlocked.append(index)
 data.transactions.append("area:%d:%s"%[index,"stars" if use_stars else "coins"])
 save()
 return true
