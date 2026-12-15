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
  if not combined.is_empty() and (combined.get("activation","")!=Catalog.FUSION_SEAL or Catalog.FUSION_SEAL in deck):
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
  "combo": return card.type=="combo" or id==Catalog.FUSION_SEAL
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
 var extra_pairs: Array[int] = []
 var extra_paid: Array[int] = []
 var extra_attacks: Array[int] = []
 var seal_mask: int = 0
 var simple: int = 0
 for i in range(n):
  all_pairs.append(0)
  paid_pairs.append(0)
  attack_pairs.append(0)
  extra_pairs.append(0)
  extra_paid.append(0)
  extra_attacks.append(0)
  if deck[i]==Catalog.FUSION_SEAL:
   seal_mask |= 1<<i
  var card: Dictionary = Catalog.DATA[deck[i]]
  if card.type=="attack" and int(card.cost)<=energy:
   simple |= 1<<i
 for i in range(n):
  for j in range(i+1,n):
   var card: Dictionary = pair(str(deck[i]),str(deck[j]))
   if card.is_empty():
    continue
   if card.get("activation","")==Catalog.FUSION_SEAL:
    extra_pairs[j] |= 1<<i
    if int(card.cost)<=energy:
     extra_paid[j] |= 1<<i
     if Catalog.is_offensive(card):
      extra_attacks[j] |= 1<<i
   else:
    all_pairs[j] |= 1<<i
    if int(card.cost)<=energy:
     paid_pairs[j] |= 1<<i
     if Catalog.is_offensive(card):
      attack_pairs[j] |= 1<<i
 enumerate_hands(n,hand_size,0,0,0,simple,all_pairs,paid_pairs,attack_pairs,extra_pairs,extra_paid,extra_attacks,seal_mask,result)
 return result

static func enumerate_hands(n: int,left: int,start: int,mask: int,flags: int,simple: int,all_pairs: Array[int],paid_pairs: Array[int],attack_pairs: Array[int],extra_pairs: Array[int],extra_paid: Array[int],extra_attacks: Array[int],seal_mask: int,result: Dictionary) -> void:
 if left==0:
  var active_flags: int = flags
  if (mask&seal_mask)!=0:
   active_flags |= flags>>3
  result.hands += 1
  result.attack += int((active_flags&1)!=0)
  result.pair += int((active_flags&2)!=0)
  result.affordable += int((active_flags&4)!=0)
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
  if (extra_attacks[i]&mask)!=0:
   next |= 8
  if (extra_pairs[i]&mask)!=0:
   next |= 16
  if (extra_paid[i]&mask)!=0:
   next |= 32
  enumerate_hands(n,left-1,i+1,mask|bit,next,simple,all_pairs,paid_pairs,attack_pairs,extra_pairs,extra_paid,extra_attacks,seal_mask,result)

static func percentage(count: int,hands: int) -> float:
 return 100.0*float(count)/maxi(1,hands)

# A derrota sugere efeitos, nao uma compra nem uma troca automatica.
# Fadiga nao tem uma carta universal de resposta: conserva a dica de uso do monte.
static func review_topics(review: Array) -> Array[String]:
 var topics: Array[String] = []
 for item in review:
  var id: String = str(item.get("id",""))
  if id in ["blocked","healed","status"] and not topics.has(id):
   topics.append(id)
 return topics

static func tactical_effects(card: Dictionary,topics: Array) -> Array[String]:
 var labels: Array[String] = []
 if Catalog.is_offensive(card):
  if "blocked" in topics:
   if int(card.get("pierce",0))>0:
    labels.append("Perfuração")
   if not Catalog.attack_statuses(card).is_empty():
    labels.append("Efeito persistente (se causar dano)")
  if "healed" in topics and int(card.get("execute_bonus",0))>0:
   labels.append("Execução com vida baixa")
 # Desarme por acao descarta reacoes sem ativa-las. Ruptura ofensiva
 # depende de causar dano e so remove as reacoes que ainda restarem.
 var against_reactions: bool = "blocked" in topics or "healed" in topics
 if against_reactions and Catalog.is_offensive(card) and int(card.get("rupture",0))>0:
  labels.append("Remove reações restantes (se causar dano)")
 if card.type=="action":
  for effect in Catalog.effect_list(card):
   if int(effect.get("value",0))<=0:
    continue
   if "status" in topics and str(effect.get("effect",""))=="cleanse" and not labels.has("Purificação"):
    labels.append("Purificação")
   if against_reactions and str(effect.get("effect",""))=="dispel" and not labels.has("Desarme de reações preparadas"):
    labels.append("Desarme de reações preparadas")
 return labels

# Uma abertura de combo so conta quando um material real esta no rascunho.
# O custo combinado deve caber na capacidade atual de energia.
static func tactical_options(id: String,deck: Array,topics: Array,cap: int) -> Array[String]:
 var options: Array[String] = []
 if topics.is_empty() or not Catalog.DATA.has(id):
  return options
 var card: Dictionary = Catalog.DATA[id]
 if card.type!="combo" and int(card.cost)<=cap:
  options.append_array(tactical_effects(card,topics))
 for relation in relations(id,deck):
  var fused: Dictionary = relation.card
  if int(fused.cost)>cap:
   continue
  var effects: Array[String] = tactical_effects(fused,topics)
  if not effects.is_empty():
   options.append("Com %s (%d EN): %s" % [Catalog.DATA[relation.other].name,int(fused.cost),", ".join(effects)])
 return options

# Compara copias fisicas, sem considerar a ordem de um baralho embaralhado.
static func deck_changes(saved: Array,draft: Array) -> Dictionary:
 var added: Array = []
 var removed: Array = []
 for id in Catalog.DATA:
  var difference: int = draft.count(id)-saved.count(id)
  if difference>0:
   added.append({"id":str(id),"count":difference})
  elif difference<0:
   removed.append({"id":str(id),"count":-difference})
 return {"added":added,"removed":removed}

# Diferencas em pontos percentuais, nao variacao percentual relativa.
static func opening_delta(saved: Dictionary,draft: Dictionary) -> Dictionary:
 if int(saved.get("hands",0))<=0 or int(draft.get("hands",0))<=0:
  return {}
 var result: Dictionary = {}
 for key in ["attack","pair","affordable"]:
  var first: float = percentage(int(saved[key]),int(saved.hands))
  var second: float = percentage(int(draft[key]),int(draft.hands))
  result[key] = {"saved":first,"draft":second,"delta":second-first}
 return result
