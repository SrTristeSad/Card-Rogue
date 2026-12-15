extends RefCounted
const Audit = preload("res://scripts/duel/balance_audit.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const DeckAnalysis = preload("res://scripts/duel/deck_analysis.gd")
# Sementes novas, sem reaproveitar as quatro da auditoria exploratoria.
const SEEDS = [29,53,83,149,211,307,419,601,809,1009,1301,1601,2003,2503,3001,4001]
const VARIANTS = [
 {"id":"warrior_ambush","hero":"warrior","remove":"guard","add":"ambush"},
 {"id":"mage_mana","hero":"mage","remove":"ward","add":"action_mana"},
 {"id":"mage_burn","hero":"mage","remove":"ward","add":"burning_bolt"}
]

# Nao altera Catalog.DECKS. Substitui exatamente uma copia na mesma posicao,
# preservando o restante do embaralhamento para a comparacao pareada.
static func variant_deck(spec: Dictionary) -> Array:
 var hero: String = str(spec.get("hero",""))
 if not Catalog.DECKS.has(hero):
  return []
 var result: Array = Catalog.DECKS[hero].duplicate()
 var index: int = result.find(spec.get("remove",""))
 if index<0:
  return []
 result[index] = str(spec.get("add",""))
 var collection: Dictionary = {}
 for id in Catalog.DATA:
  collection[id] = Catalog.copy_limit(id)
 if not Catalog.valid_deck(result,hero,collection):
  return []
 return result

static func key(first: String,second: String,seed_value: int) -> String:
 return first+"|"+second+"|"+str(seed_value)

static func empty_comparison() -> Dictionary:
 return {"pairs":0,"baseline_wins":0,"candidate_wins":0,"improved":0,"regressed":0,"unchanged":0,"inconclusive":0,"errors":0}

static func add_pair(totals: Dictionary,baseline: Dictionary,candidate: Dictionary,side: int) -> void:
 totals.pairs += 1
 if not baseline.errors.is_empty() or not candidate.errors.is_empty():
  totals.errors += 1
  return
 if int(baseline.winner)<0 or int(candidate.winner)<0:
  totals.inconclusive += 1
  return
 var won_before: bool = int(baseline.winner)==side
 var won_after: bool = int(candidate.winner)==side
 totals.baseline_wins += int(won_before)
 totals.candidate_wins += int(won_after)
 if won_before==won_after:
  totals.unchanged += 1
 elif won_after:
  totals.improved += 1
 else:
  totals.regressed += 1

static func compare(spec: Dictionary,baseline: Dictionary,seeds: Array) -> Dictionary:
 var hero: String = str(spec.hero)
 var deck: Array = variant_deck(spec)
 var result: Dictionary = {"variant":spec.duplicate(true),"deck":deck,"opening":{},"totals":empty_comparison(),"opponents":{},"seats":[empty_comparison(),empty_comparison()],"matches":[]}
 if deck.is_empty():
  result.totals.errors += 1
  return result
 result.opening = DeckAnalysis.opening(deck)
 for other in Audit.HEROES:
  if other==hero:
   continue
  result.opponents[other] = empty_comparison()
  for side in range(2):
   var first: String = hero if side==0 else other
   var second: String = other if side==0 else hero
   for seed_value in seeds:
    var index: String = key(first,second,int(seed_value))
    if not baseline.has(index):
     result.totals.errors += 1
     continue
    var before: Dictionary = baseline[index]
    var candidate: Dictionary = Audit.match_duel(first,second,int(seed_value),deck if side==0 else [],deck if side==1 else [])
    add_pair(result.totals,before,candidate,side)
    add_pair(result.opponents[other],before,candidate,side)
    add_pair(result.seats[side],before,candidate,side)
    result.matches.append({"opponent":other,"seat":side,"seed":seed_value,"baseline_winner":before.winner,"candidate":candidate})
 return result
