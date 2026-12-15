extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const Champions = preload("res://scripts/duel/champions.gd")
const DuelEngine = preload("res://scripts/duel/engine.gd")
const AI = preload("res://scripts/duel/ai.gd")
const DeckAnalysis = preload("res://scripts/duel/deck_analysis.gd")
const Grimoire = preload("res://scripts/duel/grimoire.gd")
const HEROES = ["warrior","mage","hunter","samurai","renegade"]
const SEEDS = [17,101,503,2027]
const MAX_ROUNDS = 60
const MAX_MOVES = 8

static func damage(card: Dictionary) -> int:
 var result: int = 0
 for hit in card.get("hits",[]):
  result += int(hit)
 return result

static func raw_efficiency(card: Dictionary) -> float:
 return float(damage(card))/maxi(1,int(card.cost))

static func recipe_id(first: String,second: String) -> String:
 return first+"+"+second if first<second else second+"+"+first

# Dano nominal nao inclui status, efeitos condicionais, criticos, bloqueios
# ou custo de oportunidade de consumir duas cartas. Nao e um ranking de poder.
static func scan() -> Dictionary:
 var starters: Dictionary = {}
 var used: Dictionary = {}
 var cards: Array = []
 var recipes: Array = []
 var incompatible: Array = []
 var above_capacity: Array = []
 for hero in HEROES:
  var deck: Array = Catalog.DECKS[hero]
  var stats: Dictionary = DeckAnalysis.overview(deck)
  var opening: Dictionary = DeckAnalysis.opening(deck)
  starters[hero] = {"hp":Champions.BASE_HP[hero],"simple_attacks":stats.attack,"combos":stats.combo,"actions":stats.action,"reactions":stats.reaction,"average_cost":stats.average,"recipes":stats.recipes.size(),"opening":opening}
  for id in deck:
   used[id] = true
 for id in Catalog.DATA:
  var card: Dictionary = Catalog.DATA[id]
  cards.append({"id":id,"name":card.name,"type":card.type,"cost":card.cost,"rarity":Catalog.RARITY[id],"class":Catalog.EXCLUSIVE.get(id,"universal"),"starter":used.has(id),"direct_damage":damage(card),"damage_per_energy":raw_efficiency(card) if card.type=="attack" else null,"mandatory_material":card.type=="combo"})
 for recipe in Grimoire.all_recipes():
  var card: Dictionary = recipe.card
  var key: String = recipe_id(recipe.first,recipe.second)
  var classes: Array = Grimoire.compatible_classes(recipe)
  recipes.append({"id":key,"first":recipe.first,"second":recipe.second,"name":card.name,"type":card.type,"cost":card.cost,"classes":classes,"direct_damage":damage(card),"damage_per_energy":raw_efficiency(card) if Catalog.is_offensive(card) else null,"both_in_starter":HEROES.any(func(hero): return recipe.first in Catalog.DECKS[hero] and recipe.second in Catalog.DECKS[hero])})
  if classes.is_empty():
   incompatible.append(key)
  if int(card.cost)>DuelEngine.ENERGY_LIMIT:
   above_capacity.append(key)
 return {"starters":starters,"cards":cards,"recipes":recipes,"starter_card_count":used.size(),"incompatible_recipes":incompatible,"above_base_capacity":above_capacity}

# O benchmark ve o estado completo apenas para verificar conservacao e
# contabilizar eventos depois da jogada. A IA recebe a mesma view do jogo.
static func inventory(state: Dictionary) -> Array:
 var ids: Array = state.hand+state.draw+state.discard
 for entry in state.field:
  ids.append(entry.id)
  var material: String = str(entry.get("material",""))
  if not material.is_empty():
   ids.append(material)
 ids.sort()
 return ids

static func valid_state(game,expected: Array) -> bool:
 for side in range(2):
  var state: Dictionary = game.sides[side]
  if inventory(state)!=expected[side] or state.hp<0 or state.hp>state.max_hp or state.energy<0 or state.energy>state.cap or state.hand.size()>DuelEngine.HAND_LIMIT or state.field.size()>DuelEngine.REACTION_LIMIT:
   return false
 return true

static func bump(values: Dictionary,id: String,amount: int = 1) -> void:
 values[id] = int(values.get(id,0))+amount

static func empty_trap_metrics() -> Dictionary:
 return {"decisions":0,"available":0,"one_slot":0,"selected":0,"selected_one_slot":0,"revealed":0,"expired":0,"dispelled":0,"unresolved":0,"recipes":{}}

# Mede oportunidades legais, nao apenas pares possuidos. Cada receita conta
# uma vez por decisao, mesmo com copias identicas ou orientacao simetrica.
static func reaction_options(game,side: int) -> Dictionary:
 var options: Dictionary = {}
 var hand: Array = game.sides[side].hand
 if game.sides[side].field.size()>=DuelEngine.REACTION_LIMIT:
  return options
 for i in range(hand.size()):
  for j in game.fusion_partners(side,i):
   var card: Dictionary = game.fusion_card(side,i,int(j))
   if card.type=="reaction":
    options[recipe_id(str(hand[i]),str(hand[j]))] = true
 return options

static func merge_trap_metrics(target: Dictionary,source: Dictionary) -> void:
 for key in source:
  if key=="recipes":
   merge_counts(target.recipes,source.recipes)
  else:
   target[key] = int(target[key])+int(source[key])

static func match_duel(first: String,second: String,seed_value: int,first_override: Array = [],second_override: Array = []) -> Dictionary:
 var result: Dictionary = {"first":first,"second":second,"seed":seed_value,"winner":-1,"rounds":0,"turns":0,"moves":0,"fusions":0,"fusion_types":{"attack":0,"action":0,"reaction":0},"used_cards":{},"used_materials":{},"used_recipes":{},"errors":[],"timed_out":false,"hp":[0,0],"fatigue":[0,0],"trap_metrics":empty_trap_metrics()}
 var first_deck: Array = Catalog.DECKS[first] if first_override.is_empty() else first_override
 var second_deck: Array = Catalog.DECKS[second] if second_override.is_empty() else second_override
 var game = DuelEngine.new()
 if not game.setup(first_deck,second_deck,seed_value,int(Champions.BASE_HP[first]),int(Champions.BASE_HP[second])):
  result.errors.append("setup")
  return result
 var expected: Array = [first_deck.duplicate(),second_deck.duplicate()]
 for deck in expected:
  deck.sort()
 while game.winner==-1 and game.round_number<=MAX_ROUNDS:
  var side: int = game.active
  result.turns += 1
  for move in range(MAX_MOVES):
   if game.winner!=-1:
    break
   var metrics: Dictionary = result.trap_metrics
   metrics.decisions += 1
   var options: Dictionary = reaction_options(game,side)
   var one_slot: bool = game.sides[side].field.size()==DuelEngine.REACTION_LIMIT-1
   if not options.is_empty():
    metrics.available += 1
    metrics.one_slot += int(one_slot)
    for key in options:
     bump(metrics.recipes,str(key))
   var plan: Dictionary = AI.choose_plan(game.view_for(side),"balanced")
   var index: int = int(plan.index)
   var partner: int = int(plan.partner)
   if index<0:
    break
   var reason: String = game.fusion_reason(side,index,partner) if partner>=0 else game.invalid_reason(side,index)
   if not reason.is_empty() or (partner<0 and Catalog.DATA[game.sides[side].hand[index]].type=="combo"):
    result.errors.append("illegal plan: "+reason)
    return result
   var id: String = str(game.sides[side].hand[index])
   var material: String = str(game.sides[side].hand[partner]) if partner>=0 else ""
   var card: Dictionary = game.fusion_card(side,index,partner) if partner>=0 else game.effective_card(side,id)
   if not game.play(side,index,partner):
    result.errors.append("play rejected")
    return result
   result.moves += 1
   bump(result.used_cards,id)
   if partner>=0:
    result.fusions += 1
    bump(result.used_materials,material)
    bump(result.used_recipes,recipe_id(id,material))
    bump(result.fusion_types,"attack" if Catalog.is_offensive(card) else str(card.type))
    if card.type=="reaction":
     metrics.selected += 1
     metrics.selected_one_slot += int(one_slot)
     if not options.has(recipe_id(id,material)):
      result.errors.append("reaction not in legal options")
      return result
   if not valid_state(game,expected):
    result.errors.append("invalid state after move")
    return result
  if game.winner==-1:
   if not game.end_turn(side) or not valid_state(game,expected):
    result.errors.append("invalid state after end turn")
    return result
 # Ativacao e descarte de uma armadilha fundida sao eventos do motor.
 # Contar somente a primeira reacao evita duplicar os efeitos secundários.
 for event in game.events:
  if str(event.get("material","")).is_empty():
   continue
  match str(event.type):
   "reaction":
    result.trap_metrics.revealed += int(bool(event.get("first",true)))
   "expired":
    result.trap_metrics.expired += 1
   "dispel":
    result.trap_metrics.dispelled += 1
 for state in game.sides:
  for entry in state.field:
   if not str(entry.get("material","")).is_empty():
    result.trap_metrics.unresolved += 1
 if int(result.trap_metrics.selected)!=int(result.trap_metrics.revealed)+int(result.trap_metrics.expired)+int(result.trap_metrics.dispelled)+int(result.trap_metrics.unresolved):
  result.errors.append("fused reaction accounting")
 result.winner = game.winner
 result.rounds = mini(game.round_number,MAX_ROUNDS)
 result.timed_out = game.winner==-1
 for side in range(2):
  result.hp[side] = game.sides[side].hp
  result.fatigue[side] = game.sides[side].fatigue
 return result

static func empty_class() -> Dictionary:
 return {"matches":0,"wins":0,"losses":0,"unfinished":0,"first_matches":0,"first_wins":0,"second_matches":0,"second_wins":0,"round_sum":0}

static func merge_counts(target: Dictionary,source: Dictionary) -> void:
 for id in source:
  bump(target,str(id),int(source[id]))

static func summarize(matches: Array) -> Dictionary:
 var result: Dictionary = {"matches":matches.size(),"completed":0,"unfinished":0,"errors":0,"mirror_matches":0,"first_wins":0,"second_wins":0,"round_sum":0,"moves":0,"fusions":0,"fusion_types":{"attack":0,"action":0,"reaction":0},"classes":{},"used_cards":{},"used_materials":{},"used_recipes":{},"trap_metrics":empty_trap_metrics()}
 for hero in HEROES:
  result.classes[hero] = empty_class()
 for match_result in matches:
  if not match_result.errors.is_empty():
   result.errors += 1
   continue
  var winner: int = int(match_result.winner)
  if winner==-1:
   result.unfinished += 1
  else:
   result.completed += 1
   result.first_wins += int(winner==0)
   result.second_wins += int(winner==1)
  result.round_sum += int(match_result.rounds)
  result.moves += int(match_result.moves)
  result.fusions += int(match_result.fusions)
  merge_counts(result.fusion_types,match_result.fusion_types)
  merge_counts(result.used_cards,match_result.used_cards)
  merge_counts(result.used_materials,match_result.used_materials)
  merge_counts(result.used_recipes,match_result.used_recipes)
  merge_trap_metrics(result.trap_metrics,match_result.trap_metrics)
  if match_result.first==match_result.second:
   result.mirror_matches += 1
   continue
  for side in range(2):
   var hero: String = str(match_result.first if side==0 else match_result.second)
   var totals: Dictionary = result.classes[hero]
   totals.matches += 1
   totals.wins += int(winner==side)
   totals.losses += int(winner!=-1 and winner!=side)
   totals.unfinished += int(winner==-1)
   totals.round_sum += int(match_result.rounds)
   var seat: String = "first" if side==0 else "second"
   totals[seat+"_matches"] += 1
   totals[seat+"_wins"] += int(winner==side)
 return result
