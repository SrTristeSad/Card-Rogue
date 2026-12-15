extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
# Metas permanentes da conta, sem calendario nem dependencia de internet.
const DATA = {
 "first_win":{"name":"Primeiro passo","metric":"wins","target":1,"gold":100},
 "wins_10":{"name":"Duelista","metric":"wins","target":10,"gold":250},
 "wins_50":{"name":"Veterano","metric":"wins","target":50,"gold":750},
 "tower_fighter":{"name":"Explorador","metric":"tower_wins","target":12,"gold":300},
 "tower_master":{"name":"Conquistador","metric":"towers","target":3,"gold":500},
 "challenge_master":{"name":"Mestre dos desafios","metric":"challenges","target":3,"gold":500},
 "collector_20":{"name":"Colecionador","metric":"cards","target":20,"gold":200},
 "collector_36":{"name":"Colecao avancada","metric":"cards","target":36,"gold":750},
 "level_5":{"name":"Aprendiz","metric":"peak_level","target":5,"gold":200},
 "level_15":{"name":"Especialista","metric":"peak_level","target":15,"gold":500},
 "level_25":{"name":"Mestre","metric":"peak_level","target":25,"gold":1000},
 "all_classes":{"name":"Cinco caminhos","metric":"classes","target":5,"gold":500}
}
const METRICS = {"wins":"Vitorias registradas","tower_wins":"Vitorias em encontros de torre","towers":"Torres concluidas","challenges":"Desafios concluidos","cards":"Cartas diferentes na coleção (exceto iniciadores gratuitos)","peak_level":"Maior nivel alcancado","classes":"Classes desbloqueadas"}
const COUNTER_LIMIT = 1000000000

static func empty_stats() -> Dictionary:
 return {"wins":0,"tower_wins":0,"peak_level":1}

static func valid(stats: Variant,claimed: Variant) -> bool:
 if not stats is Dictionary or stats.size()!=3 or not claimed is Array:
  return false
 for key in ["wins","tower_wins","peak_level"]:
  if not stats.get(key) is int or int(stats[key])<0 or int(stats[key])>COUNTER_LIMIT:
   return false
 if stats.tower_wins>stats.wins or stats.peak_level<1 or stats.peak_level>25:
  return false
 for id in claimed:
  if not id is String or not DATA.has(id) or claimed.count(id)!=1:
   return false
 return true

static func progress(profile: Dictionary,id: String) -> int:
 if not DATA.has(id):
  return 0
 var metric: String = DATA[id].metric
 match metric:
  "towers": return int(profile.tower_cleared)
  "challenges": return profile.challenges.size()
  "cards":
   var count: int = profile.collection.size()
   for starter_id in Catalog.STARTER_ACTIVATORS:
    count -= int(profile.collection.has(starter_id))
   return count
  "classes": return profile.unlocked.size()
 return int(profile.stats.get(metric,0))

static func ready(profile: Dictionary,id: String) -> bool:
 return DATA.has(id) and not profile.claimed_missions.has(id) and progress(profile,id)>=int(DATA[id].target)

static func ready_count(profile: Dictionary) -> int:
 var count: int = 0
 for id in DATA:
  if ready(profile,id):
   count += 1
 return count
