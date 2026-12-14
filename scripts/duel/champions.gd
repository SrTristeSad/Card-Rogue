extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const SAVE_PATH = "user://champions.save"
const VERSION = 1
const MAX_LEVEL = 50
const ATTR_LIMIT = 15
const ATTRS = ["strength","intelligence","resistance","vitality","recovery","energy","precision","agility","cunning","technique"]
const NAMES = {"strength":"Forca","intelligence":"Inteligencia","resistance":"Resistencia","vitality":"Vitalidade","recovery":"Recuperacao","energy":"Energia","precision":"Precisao","agility":"Agilidade","cunning":"Astucia","technique":"Tecnica"}
const CLASS_NAMES = {"warrior":"Guerreiro","mage":"Mago","renegade":"Renegado","hunter":"Cacadora","samurai":"Samurai"}
const BASE_HP = {"warrior":72,"mage":62,"renegade":66,"hunter":64,"samurai":68}
var data: Dictionary = {"version":VERSION,"slots":[{},{}]}
var error_message: String = ""
var readable: bool = true
var path: String = SAVE_PATH

static func empty_attributes() -> Dictionary:
 var result: Dictionary = {}
 for key in ATTRS:
  result[key] = 0
 return result

# XP cumulativo: 200, 500, 900, 1400... Cada nivel custa mais 100.
static func threshold(level_value: int) -> int:
 var n: int = clampi(level_value,1,MAX_LEVEL)-1
 return 200*n + 50*n*(n-1)

static func level_for(xp: int) -> int:
 var lv: int = 1
 while lv<MAX_LEVEL and xp>=threshold(lv+1):
  lv += 1
 return lv

static func available(entry: Dictionary) -> int:
 var spent: int = 0
 for key in ATTRS:
  spent += int(entry.attributes[key])
 return level_for(int(entry.xp))-1-spent

static func bonuses(attrs: Dictionary) -> Dictionary:
 return {"physical":floori(float(attrs.get("strength",0))/2.0),"magic":floori(float(attrs.get("intelligence",0))/2.0),"shield":int(attrs.get("resistance",0)),"hp":3*int(attrs.get("vitality",0)),"heal":int(attrs.get("recovery",0)),"capacity":floori(float(attrs.get("energy",0))/3.0),"critical":2*int(attrs.get("precision",0)),"dodge_duration":mini(2,floori(float(attrs.get("agility",0))/3.0)),"counter":int(attrs.get("cunning",0)),"combo":int(attrs.get("technique",0))}

func valid_profile(raw: Variant) -> bool:
 if not raw is Dictionary or raw.get("version")!=VERSION or not raw.get("slots") is Array or raw.slots.size()!=2:
  return false
 var seen: Array[String] = []
 for entry in raw.slots:
  if not entry is Dictionary:
   return false
  if entry.is_empty():
   continue
  if not entry.get("id") is String or entry.id.is_empty() or seen.has(entry.id) or not CLASS_NAMES.has(entry.get("class")):
   return false
  seen.append(entry.id)
  if not entry.get("xp") is int or entry.xp<0 or entry.xp>threshold(MAX_LEVEL):
   return false
  if not entry.get("attributes") is Dictionary or entry.attributes.size()!=ATTRS.size():
   return false
  for key in ATTRS:
   if not entry.attributes.get(key) is int or entry.attributes[key]<0 or entry.attributes[key]>ATTR_LIMIT:
    return false
  if available(entry)<0 or not entry.get("last_duel") is String:
   return false
 return true

func load_profile() -> bool:
 if not FileAccess.file_exists(path):
  return true
 var file = FileAccess.open(path,FileAccess.READ)
 if file==null:
  readable = false
  error_message = "Nao foi possivel ler os campeoes."
  return false
 if file.get_length()>1048576:
  file.close()
  readable = false
  error_message = "Arquivo de campeoes invalido; preservado."
  return false
 var raw: Variant = file.get_var(false)
 file.close()
 if not valid_profile(raw):
  readable = false
  error_message = "Arquivo de campeoes invalido; preservado."
  return false
 data = raw
 return true

func write_profile(candidate: Dictionary) -> bool:
 if not readable or not valid_profile(candidate):
  return false
 var file = FileAccess.open(path+".tmp",FileAccess.WRITE)
 if file==null:
  error_message = "Falha ao salvar campeoes."
  return false
 file.store_var(candidate,false)
 file.flush()
 var code: Error = file.get_error()
 file.close()
 if code!=OK or DirAccess.rename_absolute(path+".tmp",path)!=OK:
  error_message = "Falha ao salvar campeoes."
  return false
 data = candidate
 error_message = ""
 return true

func create_champion(slot: int, hero: String) -> bool:
 if slot<0 or slot>=2 or not data.slots[slot].is_empty() or not CLASS_NAMES.has(hero):
  return false
 var next: Dictionary = data.duplicate(true)
 next.slots[slot] = {"id":Crypto.new().generate_random_bytes(16).hex_encode(),"class":hero,"xp":0,"attributes":empty_attributes(),"last_duel":""}
 return write_profile(next)

func allocate(slot: int, key: String, identity: String) -> bool:
 if slot<0 or slot>=2 or key not in ATTRS:
  return false
 var entry: Dictionary = data.slots[slot]
 if entry.is_empty() or entry.id!=identity or available(entry)<=0 or int(entry.attributes[key])>=ATTR_LIMIT:
  return false
 var next: Dictionary = data.duplicate(true)
 next.slots[slot].attributes[key] += 1
 return write_profile(next)

func delete_champion(slot: int, identity: String) -> bool:
 if slot<0 or slot>=2 or data.slots[slot].is_empty() or data.slots[slot].id!=identity:
  return false
 var next: Dictionary = data.duplicate(true)
 next.slots[slot] = {}
 return write_profile(next)

func record_duel(slot: int, identity: String, duel_id: String, won: bool, eligible_loss: bool) -> int:
 if slot<0 or slot>=2 or duel_id.is_empty():
  return -1
 var entry: Dictionary = data.slots[slot]
 if entry.is_empty() or entry.id!=identity:
  return -1
 if entry.last_duel==duel_id:
  return 0
 var earned: int = 40 if won else (10 if eligible_loss else 0)
 earned = mini(earned,threshold(MAX_LEVEL)-int(entry.xp))
 var next: Dictionary = data.duplicate(true)
 next.slots[slot].xp += earned
 next.slots[slot].last_duel = duel_id
 return earned if write_profile(next) else -1
