extends RefCounted
# Perfil permanente independente do checkpoint. Nao altera atributos dos herois.
const PROFILE_PATH = "user://profile.save"
const PROFILE_TEMP = "user://profile.tmp"
const VERSION = 1
const HISTORY_LIMIT = 30
const UNLOCKS = {"heal":0,"guard":100,"energy":200,"power":350}
var data: Dictionary = {"version":VERSION,"xp":0,"wins":0,"losses":0,"best_stage":0,"history":[]}
var error_message: String = ""
var readable: bool = true

func level() -> int:
 return 1+floori(float(data.xp)/100.0)

func unlocked_potions() -> Array[String]:
 var result: Array[String] = []
 for id in ["heal","guard","energy","power"]:
  if int(data.xp) >= int(UNLOCKS[id]):
   result.append(id)
 return result

func xp_for(completed: int, won: bool) -> int:
 return maxi(0,completed)*10 + (60 if won else 10)

func find_result(run_id: String) -> Dictionary:
 for entry in data.history:
  if entry.id == run_id:
   return entry.duplicate(true)
 return {}

func valid_profile(candidate: Variant) -> bool:
 if not candidate is Dictionary:
  return false
 if candidate.get("version",0) != VERSION:
  return false
 for key in ["xp","wins","losses","best_stage"]:
  if not candidate.has(key) or not candidate[key] is int or candidate[key] < 0:
   return false
 if not candidate.has("history") or not candidate.history is Array or candidate.history.size()>HISTORY_LIMIT:
  return false
 if candidate.history.size()>candidate.wins+candidate.losses or candidate.best_stage>7:
  return false
 var seen: Array[String] = []
 for entry in candidate.history:
  if not entry is Dictionary:
   return false
  for key in ["id","hero"]:
   if not entry.get(key) is String:
    return false
  for key in ["stage","total","gold","relics","xp"]:
   if not entry.get(key) is int or entry[key]<0:
    return false
  if not entry.get("won") is bool or entry.hero not in ["warrior","mage","renegade"]:
   return false
  if entry.id.is_empty() or seen.has(entry.id) or entry.total not in [4,7] or entry.stage>entry.total:
   return false
  if entry.won and entry.stage!=entry.total:
   return false
  if entry.xp!=xp_for(entry.stage,entry.won):
   return false
  seen.append(entry.id)
 return true

func load_profile() -> void:
 if not FileAccess.file_exists(PROFILE_PATH):
  return
 var file: FileAccess = FileAccess.open(PROFILE_PATH,FileAccess.READ)
 if file == null:
  readable = false
  error_message = "Nao foi possivel ler o perfil."
  return
 if file.get_length()>1048576:
  file.close()
  readable = false
  error_message = "Perfil invalido. Arquivo preservado."
  return
 var raw: Variant = file.get_var(false)
 file.close()
 if not valid_profile(raw):
  readable = false
  error_message = "Perfil invalido. Arquivo preservado."
  return
 data = raw

func write_profile(candidate: Dictionary) -> bool:
 if not readable:
  return false
 var file: FileAccess = FileAccess.open(PROFILE_TEMP,FileAccess.WRITE)
 if file == null:
  error_message = "Falha ao salvar o perfil."
  return false
 file.store_var(candidate,false)
 file.flush()
 var status_code: Error = file.get_error()
 file.close()
 if status_code != OK or DirAccess.rename_absolute(PROFILE_TEMP,PROFILE_PATH)!=OK:
  error_message = "Falha ao salvar o perfil."
  return false
 error_message = ""
 data = candidate
 return true

func record_result(run_id: String, hero: String, completed: int, total: int, won: bool, gold: int, relic_count: int) -> Dictionary:
 var existing: Dictionary = find_result(run_id)
 if not existing.is_empty():
  return existing
 var earned: int = xp_for(completed,won)
 var entry: Dictionary = {"id":run_id,"hero":hero,"stage":completed,"total":total,"won":won,"gold":gold,"relics":relic_count,"xp":earned}
 var next: Dictionary = data.duplicate(true)
 next.xp += earned
 if won:
  next.wins += 1
 else:
  next.losses += 1
 next.best_stage = maxi(next.best_stage,completed)
 next.history.push_front(entry)
 while next.history.size()>HISTORY_LIMIT:
  next.history.pop_back()
 if not valid_profile(next) or not write_profile(next):
  return {}
 return entry.duplicate(true)
