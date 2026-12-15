extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const DuelEngine = preload("res://scripts/duel/engine.gd")
const Champions = preload("res://scripts/duel/champions.gd")
const GROUPS = ["0-1","2-3","4-5","6+"]

static func cost_group(cost: int) -> String:
 if cost<=1:
  return "0-1"
 if cost<=3:
  return "2-3"
 if cost<=5:
  return "4-5"
 return "6+"

# Considera a orientacao real de cada receita, sem confundir material com abertura.
static func pair(first: String,second: String) -> Dictionary:
 if Catalog.can_fuse(first,second):
  return Catalog.fuse_cards(first,second)
 if Catalog.can_fuse(second,first):
  return Catalog.fuse_cards(second,first)
 return {}

static func relations(id: String,deck: Array) -> Array:
 var result: Array = []
 var seen: Dictionary = {}
 for other in deck:
  if str(other)==id or seen.has(other) or not Catalog.DATA.has(other):
   continue
  seen[other] = true
  var combined: Dictionary = pair(id,str(other))
  if not combined.is_empty():
   result.append({"other":str(other),"card":combined})
 return result

static func orphan(id: String,deck: Array) -> bool:
 if not Catalog.DATA.has(id) or Catalog.DATA[id].type!="combo":
  return false
 for other in deck:
  if str(other)!=id and Catalog.can_fuse(id,str(other)):
   return false
 return true

static func overview(deck: Array,attrs: Dictionary = {}) -> Dictionary:
 var cap: int = DuelEngine.ENERGY_LIMIT+int(Champions.bonuses(attrs).capacity)
 var result: Dictionary = {"total":deck.size(),"attack":0,"combo":0,"action":0,"reaction":0,"total_energy":0,"average":0.0,"curve":{"0-1":0,"2-3":0,"4-5":0,"6+":0},"orphans":[],"orphan_copies":0,"initial_energy":DuelEngine.ENERGY_GAIN,"cap":cap,"recipes":Catalog.deck_fusions(deck),"fusion_types":{"attack":0,"action":0,"reaction":0},"opening_cost_pairs":0,"over_cap":[]}
 for id in deck:
  if not Catalog.DATA.has(id):
   continue
  var card: Dictionary = Catalog.DATA[id]
  result[card.type] += 1
  var cost: int = int(card.cost)
  result.total_energy += cost
  result.curve[cost_group(cost)] += 1
  if orphan(str(id),deck):
   result.orphan_copies += 1
   if not result.orphans.has(id):
    result.orphans.append(id)
 result.average = float(result.total_energy)/maxi(1,deck.size())
 for recipe in result.recipes:
  var card: Dictionary = recipe.card
  var type: String = "attack" if Catalog.is_offensive(card) else str(card.type)
  result.fusion_types[type] += 1
  if int(card.cost)<=DuelEngine.ENERGY_GAIN:
   result.opening_cost_pairs += 1
  if int(card.cost)>cap:
   result.over_cap.append(recipe)
 return result

static func matches(id: String,filter: String,deck: Array,collection: Dictionary) -> bool:
 if not Catalog.DATA.has(id):
  return false
 var card: Dictionary = Catalog.DATA[id]
 match filter:
  "combo": return card.type=="combo"
  "synergy": return not relations(id,deck).is_empty()
  "cheap": return int(card.cost)<=1
  "expensive": return int(card.cost)>=4
  "free_copy": return deck.count(id)<mini(int(collection.get(id,0)),Catalog.copy_limit(id))
 return true

# Enumeracao exata das maos sem reposicao. Cada copia fisica tem um bit.
# Matriz de pares precomputada: nao cria cartas nem executa o motor por mao.
# Os indicadores de fusao medem compatibilidade e custo, nao efeitos situacionais.
static func opening(deck: Array,energy: int = DuelEngine.ENERGY_GAIN,hand_size: int = DuelEngine.INITIAL_HAND) -> Dictionary:
 var result: Dictionary = {"hands":0,"attack":0,"pair":0,"affordable":0}
 var n: int = deck.size()
 if hand_size<1 or hand_size>n or n>Catalog.DECK_SIZE:
  return result
 for id in deck:
  if not Catalog.DATA.has(id):
   return result
 var all_pairs: Array[int] = []
 var paid_pairs: Array[int] = []
 var attack_pairs: Array[int] = []
 var simple: int = 0
 for i in range(n):
  all_pairs.append(0)
  paid_pairs.append(0)
  attack_pairs.append(0)
  var card: Dictionary = Catalog.DATA[deck[i]]
  if card.type=="attack" and int(card.cost)<=energy:
   simple |= 1<<i
 for i in range(n):
  for j in range(i+1,n):
   var card: Dictionary = pair(str(deck[i]),str(deck[j]))
   if card.is_empty():
    continue
   all_pairs[j] |= 1<<i
   if int(card.cost)<=energy:
    paid_pairs[j] |= 1<<i
    if Catalog.is_offensive(card):
     attack_pairs[j] |= 1<<i
 enumerate_hands(n,hand_size,0,0,0,simple,all_pairs,paid_pairs,attack_pairs,result)
 return result

static func enumerate_hands(n: int,left: int,start: int,mask: int,flags: int,simple: int,all_pairs: Array[int],paid_pairs: Array[int],attack_pairs: Array[int],result: Dictionary) -> void:
 if left==0:
  result.hands += 1
  result.attack += int((flags&1)!=0)
  result.pair += int((flags&2)!=0)
  result.affordable += int((flags&4)!=0)
  return
 for i in range(start,n-left+1):
  var next: int = flags
  var bit: int = 1<<i
  if (simple&bit)!=0 or (attack_pairs[i]&mask)!=0:
   next |= 1
  if (all_pairs[i]&mask)!=0:
   next |= 2
  if (paid_pairs[i]&mask)!=0:
   next |= 4
  enumerate_hands(n,left-1,i+1,mask|bit,next,simple,all_pairs,paid_pairs,attack_pairs,result)

static func percentage(count: int,hands: int) -> float:
 return 100.0*float(count)/maxi(1,hands)
