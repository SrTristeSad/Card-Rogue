extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const SAVE_PATH = "user://champions.save"
const VERSION = 15
const Campaign = preload("res://scripts/duel/campaign.gd")
const Missions = preload("res://scripts/duel/missions.gd")
const TOWER_REWARDS = {1:"shield_break",2:"siphon",3:"iron_guard"}
const CHALLENGE_REWARDS = {1:"precision_cut",2:"physical_ward",3:"last_stand"}
const CHALLENGE_NAMES = {1:"Corrida contra o tempo",2:"Defesa perfeita",3:"Forca ofensiva"}
const CHALLENGE_RULES = {1:"Venca cada duelo em ate 8 rodadas.",2:"Termine cada duelo com pelo menos metade da vida.",3:"Prepare no maximo 2 reacoes por duelo."}
const FREE_CLASSES = ["warrior","mage"]
const CLASS_PRICES = {"hunter":1500,"samurai":2500}
const TOWER_COUNT = 3
const MAX_LEVEL = 25
const MAX_GOLD = 9999999
const ATTR_LIMIT = 15
const ATTRS = ["strength","intelligence","resistance","vitality","recovery","energy","precision","agility","cunning","technique"]
const NAMES = {"strength":"Forca","intelligence":"Inteligencia","resistance":"Resistencia","vitality":"Vitalidade","recovery":"Recuperacao","energy":"Energia","precision":"Precisao","agility":"Agilidade","cunning":"Astucia","technique":"Tecnica"}
const CLASS_NAMES = {"warrior":"Guerreiro","mage":"Mago","renegade":"Renegado","hunter":"Cacadora","samurai":"Samurai"}
const BASE_HP = {"warrior":72,"mage":62,"renegade":66,"hunter":64,"samurai":68}
var data: Dictionary = {"version":VERSION,"slots":[{},{}],"gold":250,"collection":Catalog.new_account_collection(),"unlocked":FREE_CLASSES.duplicate(),"tower_cleared":0,"tower_rewards":[],"challenges":[],"stats":Missions.empty_stats(),"claimed_missions":[],"campaign_step":0}
var error_message: String = ""
var last_awards: Array[String] = []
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
 if not raw.get("gold") is int or raw.gold<0 or raw.gold>MAX_GOLD or not raw.get("collection") is Dictionary:
  return false
 for id in raw.collection:
  if not id is String or not Catalog.DATA.has(id) or not raw.collection[id] is int or raw.collection[id]<1 or raw.collection[id]>Catalog.copy_limit(id):
   return false
 for id in Catalog.starter_collection():
  if int(raw.collection.get(id,0))<int(Catalog.starter_collection()[id]):
   return false
 if not raw.get("unlocked") is Array or not raw.get("tower_cleared") is int or raw.tower_cleared<0 or raw.tower_cleared>TOWER_COUNT:
  return false
 if not raw.unlocked.has("warrior") or not raw.unlocked.has("mage"):
  return false
 for id in raw.unlocked:
  if not CLASS_NAMES.has(id) or raw.unlocked.count(id)!=1:
   return false
 if raw.tower_cleared==TOWER_COUNT and not raw.unlocked.has("renegade"):
  return false
 for key in ["tower_rewards","challenges"]:
  if not raw.get(key) is Array:
   return false
  for number in raw[key]:
   if not number is int or number<1 or number>int(raw.tower_cleared) or raw[key].count(number)!=1:
    return false
 if not Missions.valid(raw.get("stats"),raw.get("claimed_missions")):
  return false
 if not raw.get("campaign_step") is int or raw.campaign_step<0 or raw.campaign_step>Campaign.TOTAL or Campaign.required_towers(int(raw.campaign_step))>int(raw.tower_cleared):
  return false
 var seen: Array[String] = []
 for entry in raw.slots:
  if not entry is Dictionary:
   return false
  if entry.is_empty():
   continue
  if not entry.get("id") is String or entry.id.is_empty() or seen.has(entry.id) or not CLASS_NAMES.has(entry.get("class")):
   return false
  if not raw.unlocked.has(entry["class"]):
   return false
  seen.append(entry.id)
  if not entry.get("xp") is int or entry.xp<0 or entry.xp>threshold(MAX_LEVEL):
   return false
  if not entry.get("attributes") is Dictionary or entry.attributes.size()!=ATTRS.size():
   return false
  for key in ATTRS:
   if not entry.attributes.get(key) is int or entry.attributes[key]<0 or entry.attributes[key]>ATTR_LIMIT:
    return false
  if available(entry)<0 or not entry.get("last_duel") is String or not Catalog.valid_deck(entry.get("deck"),entry["class"],raw.collection):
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
 if raw is Dictionary and raw.get("version")==1:
  raw = migrate_v1(raw)
  if raw==null:
   readable = false
   error_message = "Perfil antigo incompativel com limite 25; arquivo original preservado."
   return false
  if not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar campeoes; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==2:
  raw = migrate_v2(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v2; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==3:
  raw = migrate_v3(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v3; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==4:
  raw = migrate_v4(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v4; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==5:
  raw = migrate_v5(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v5; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==6:
  raw = migrate_v6(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v6; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==7:
  raw = migrate_v7(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v7; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==8:
  raw = migrate_v8(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v8; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==9:
  raw = migrate_v9(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v9; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==10:
  raw = migrate_v10(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v10; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==11:
  raw = migrate_v11(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v11; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==12:
  raw = migrate_v12(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v12; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==13:
  raw = migrate_v13(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v13; arquivo original preservado."
   return false
  return true
 if raw is Dictionary and raw.get("version")==14:
  raw = migrate_v14(raw)
  if raw==null or not write_profile(raw):
   readable = false
   error_message = "Falha ao migrar perfil v14; arquivo original preservado."
   return false
  return true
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
 if slot<0 or slot>=2 or not data.slots[slot].is_empty() or not CLASS_NAMES.has(hero) or not data.unlocked.has(hero):
  return false
 var next: Dictionary = data.duplicate(true)
 next.slots[slot] = {"id":Crypto.new().generate_random_bytes(16).hex_encode(),"class":hero,"xp":0,"attributes":empty_attributes(),"last_duel":"","deck":Catalog.initial_deck(hero,next.collection)}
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

func record_duel(slot: int, identity: String, duel_id: String, won: bool, eligible_loss: bool, tower: int = 0, floor_index: int = -1, challenge_won: bool = false, campaign_index: int = -1) -> int:
 last_awards.clear()
 if slot<0 or slot>=2 or duel_id.is_empty():
  return -1
 var entry: Dictionary = data.slots[slot]
 if entry.is_empty() or entry.id!=identity:
  return -1
 if entry.last_duel==duel_id:
  return 0
 if tower<0 or tower>TOWER_COUNT or (tower>0 and (floor_index<0 or floor_index>3 or tower>int(data.tower_cleared)+1)):
  return -1
 if challenge_won and (not won or tower<1 or floor_index!=3 or tower>int(data.tower_cleared)):
  return -1
 if campaign_index!=-1 and (campaign_index<0 or campaign_index>=Campaign.TOTAL or campaign_index!=int(data.campaign_step) or tower!=Campaign.reward_tower(campaign_index) or floor_index!=Campaign.reward_floor(campaign_index) or challenge_won):
  return -1
 var awards: Array[String] = []
 var earned: int = (40+15*tower+(30 if floor_index==3 else 0)) if won else (10 if eligible_loss else 0)
 if won and campaign_index>=0:
  earned = Campaign.experience(campaign_index)
 earned = mini(earned,threshold(MAX_LEVEL)-int(entry.xp))
 var next: Dictionary = data.duplicate(true)
 next.slots[slot].xp += earned
 next.slots[slot].last_duel = duel_id
 if won:
  next.stats.wins = mini(Missions.COUNTER_LIMIT,int(next.stats.wins)+1)
  if tower>0:
   next.stats.tower_wins = mini(int(next.stats.wins),int(next.stats.tower_wins)+1)
 next.stats.peak_level = maxi(int(next.stats.peak_level),level_for(int(next.slots[slot].xp)))
 var gold_gain: int = gold_reward(won,eligible_loss)
 if won and tower>0:
  gold_gain += 20*tower
  if floor_index==3:
   gold_gain += 100*tower
   next.tower_cleared = maxi(int(next.tower_cleared),tower)
   if tower==TOWER_COUNT and not next.unlocked.has("renegade"):
    next.unlocked.append("renegade")
   if not next.tower_rewards.has(tower):
    next.tower_rewards.append(tower)
    gold_gain += grant_card(next,str(TOWER_REWARDS[tower]),awards)
   if challenge_won and not next.challenges.has(tower):
    next.challenges.append(tower)
    awards.append("Desafio concluido!")
    gold_gain += grant_card(next,str(CHALLENGE_REWARDS[tower]),awards)+100*tower
 if won and campaign_index>=0:
  next.campaign_step = campaign_index+1
  gold_gain += Campaign.gold_bonus(campaign_index)
  if Campaign.CHAPTER_CARD_REWARDS.has(campaign_index):
   gold_gain += grant_card(next,str(Campaign.CHAPTER_CARD_REWARDS[campaign_index]),awards)
 next.gold = mini(MAX_GOLD,int(next.gold)+gold_gain)
 if not write_profile(next):
  return -1
 last_awards = awards
 return earned

# V1 nao guardava baralhos nem ouro. Preserva IDs, XP (ate o novo teto)
# e todos os pontos distribuidos. Se excederem o novo limite, nao apaga nada.
func migrate_v1(raw: Dictionary) -> Variant:
 if not raw.get("slots") is Array or raw.slots.size()!=2:
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = 2
 next.gold = 250
 next.collection = Catalog.starter_collection()
 for entry in next.slots:
  if not entry is Dictionary:
   return null
  if entry.is_empty():
   continue
  if not entry.get("xp") is int or entry.xp<0 or not Catalog.DECKS.has(entry.get("class")):
   return null
  entry.xp = mini(int(entry.xp),threshold(MAX_LEVEL))
  entry.deck = Catalog.DECKS[entry["class"]].duplicate()
 return migrate_v2(next)

func migrate_v2(raw: Dictionary) -> Variant:
 if not raw.get("slots") is Array or raw.slots.size()!=2:
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = 3
 next.unlocked = FREE_CLASSES.duplicate()
 next.tower_cleared = 0
 # Personagens existentes conservam o acesso adquirido na versao anterior.
 for entry in next.slots:
  if not entry is Dictionary:
   return null
  if not entry.is_empty() and not next.unlocked.has(entry.get("class")):
   next.unlocked.append(entry.get("class"))
 return migrate_v3(next)

func migrate_v3(raw: Dictionary) -> Variant:
 var next: Dictionary = raw.duplicate(true)
 next.version = 4
 # Recompensas novas ficam disponiveis na proxima vitoria, mesmo em torres antigas.
 next.tower_rewards = []
 next.challenges = []
 return migrate_v4(next)

func migrate_v4(raw: Dictionary) -> Variant:
 var next: Dictionary = raw.duplicate(true)
 next.version = 5
 next.stats = Missions.empty_stats()
 next.claimed_missions = []
 # Apenas o nivel atual e recuperavel; nao inventar historico de vitorias.
 if not next.get("slots") is Array:
  return null
 for entry in next.slots:
  if entry is Dictionary and entry.get("xp") is int:
   next.stats.peak_level = maxi(int(next.stats.peak_level),level_for(int(entry.xp)))
 return migrate_v5(next)

func migrate_v5(raw: Dictionary) -> Variant:
 var next: Dictionary = raw.duplicate(true)
 next.version = 6
 if not next.get("collection") is Dictionary:
  return null
 # Preserva todos os baralhos customizados; oferece as novas cartas iniciais gratuitamente.
 for id in Catalog.starter_collection():
  if not next.collection.has(id):
   next.collection[id] = int(Catalog.starter_collection()[id])
 return migrate_v6(next)

func migrate_v6(raw: Dictionary) -> Variant:
 var next: Dictionary = raw.duplicate(true)
 next.version = VERSION
 # A historia e nova; nao presume que a exploracao antiga a completou.
 next.campaign_step = 0
 if not valid_profile(next):
  return null
 return next

static func grant_card(candidate: Dictionary,id: String,awards: Array[String]) -> int:
 var owned: int = int(candidate.collection.get(id,0))
 if owned>=Catalog.copy_limit(id):
  awards.append(str(Catalog.DATA[id].name)+" convertido em "+str(Catalog.price(id))+" ouro")
  return Catalog.price(id)
 candidate.collection[id] = owned+1
 awards.append("Carta: "+str(Catalog.DATA[id].name))
 return 0

static func challenge_met(tower: int,round_value: int,hp: int,max_hp: int,prepared: int) -> bool:
 if hp<=0 or max_hp<=0 or round_value<1 or prepared<0:
  return false
 match tower:
  1: return round_value<=8
  2: return hp*2>=max_hp
  3: return prepared<=2
 return false

static func gold_reward(won: bool, eligible_loss: bool) -> int:
 return 80 if won else (15 if eligible_loss else 0)

# Perfis existentes recebem uma copia sem custo, somente ao solicitar.
# Nao substitui cartas nem muda a versao do save.
func claim_fusion_seal() -> bool:
 if not readable:
  return false
 var next: Dictionary = data.duplicate(true)
 for id in Catalog.STARTER_ACTIVATORS:
  if int(next.collection.get(id,0))==0:
   next.collection[id] = 1
 if next.collection==data.collection:
  return false
 return write_profile(next)

func buy_card(id: String) -> bool:
 if not Catalog.DATA.has(id) or int(data.collection.get(id,0))>=Catalog.copy_limit(id) or int(data.gold)<Catalog.price(id):
  return false
 var next: Dictionary = data.duplicate(true)
 next.gold -= Catalog.price(id)
 next.collection[id] = int(next.collection.get(id,0))+1
 return write_profile(next)

func save_deck(slot: int, identity: String, deck: Array) -> bool:
 if slot<0 or slot>=2:
  return false
 var entry: Dictionary = data.slots[slot]
 if entry.is_empty() or entry.id!=identity or not Catalog.valid_deck(deck,entry["class"],data.collection):
  return false
 var next: Dictionary = data.duplicate(true)
 next.slots[slot].deck = deck.duplicate()
 return write_profile(next)

func buy_champion(id: String) -> bool:
 if not CLASS_PRICES.has(id) or data.unlocked.has(id) or int(data.gold)<int(CLASS_PRICES[id]):
  return false
 var next: Dictionary = data.duplicate(true)
 next.gold -= int(CLASS_PRICES[id])
 next.unlocked.append(id)
 return write_profile(next)

func claim_mission(id: String) -> bool:
 if not readable or not Missions.ready(data,id):
  return false
 var next: Dictionary = data.duplicate(true)
 next.claimed_missions.append(id)
 next.gold = mini(MAX_GOLD,int(next.gold)+int(Missions.DATA[id].gold))
 return write_profile(next)

# Mantem o ultimo duelo antigo vencido e retoma a partir dele.
# Encontros inseridos antes desse ponto ficam disponiveis no replay.
func migrate_v7(raw: Dictionary) -> Variant:
 if not raw.get("campaign_step") is int:
  return null
 var mapped: int = Campaign.migrate_checkpoint(int(raw.campaign_step))
 if mapped<0:
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = VERSION
 next.campaign_step = mapped
 if not valid_profile(next):
  return null
 return next

func migrate_v8(raw: Dictionary) -> Variant:
 if not raw.get("campaign_step") is int:
  return null
 var step: int = raw.campaign_step
 if step<0 or step>=Campaign.V8_NEXT.size():
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = VERSION
 next.campaign_step = Campaign.V8_NEXT[step]
 if not valid_profile(next):
  return null
 return next

func migrate_v9(raw: Dictionary) -> Variant:
 if not raw.get("campaign_step") is int:
  return null
 var step: int = raw.campaign_step
 if step<0 or step>=Campaign.V9_NEXT.size():
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = VERSION
 next.campaign_step = Campaign.V9_NEXT[step]
 if not valid_profile(next):
  return null
 return next

func migrate_v10(raw: Dictionary) -> Variant:
 if not raw.get("campaign_step") is int:
  return null
 var step: int = raw.campaign_step
 if step<0 or step>=Campaign.V10_NEXT.size():
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = VERSION
 next.campaign_step = Campaign.V10_NEXT[step]
 if not valid_profile(next):
  return null
 return next

func migrate_v11(raw: Dictionary) -> Variant:
 if not raw.get("campaign_step") is int:
  return null
 var step: int = raw.campaign_step
 if step<0 or step>=Campaign.V11_NEXT.size():
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = VERSION
 next.campaign_step = Campaign.V11_NEXT[step]
 if not valid_profile(next):
  return null
 return next

func migrate_v12(raw: Dictionary) -> Variant:
 if not raw.get("campaign_step") is int:
  return null
 var step: int = raw.campaign_step
 if step<0 or step>=Campaign.V12_NEXT.size():
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = VERSION
 next.campaign_step = Campaign.V12_NEXT[step]
 if not valid_profile(next):
  return null
 return next

func migrate_v13(raw: Dictionary) -> Variant:
 if not raw.get("campaign_step") is int:
  return null
 var step: int = raw.campaign_step
 if step<0 or step>=Campaign.V13_NEXT.size():
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = VERSION
 next.campaign_step = Campaign.V13_NEXT[step]
 if not valid_profile(next):
  return null
 return next

func migrate_v14(raw: Dictionary) -> Variant:
 if not raw.get("campaign_step") is int:
  return null
 var step: int = raw.campaign_step
 if step<0 or step>=Campaign.V14_NEXT.size():
  return null
 var next: Dictionary = raw.duplicate(true)
 next.version = VERSION
 next.campaign_step = Campaign.V14_NEXT[step]
 if not valid_profile(next):
  return null
 return next
