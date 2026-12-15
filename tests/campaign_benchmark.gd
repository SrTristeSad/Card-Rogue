extends SceneTree
const Campaign = preload("res://scripts/duel/campaign.gd")
const Tower = preload("res://scripts/duel/tower.gd")
const Champions = preload("res://scripts/duel/champions.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const DuelEngine = preload("res://scripts/duel/engine.gd")
const AI = preload("res://scripts/duel/ai.gd")
const Audit = preload("res://scripts/duel/balance_audit.gd")
const SEEDS = [17,101,503,2027,3037,4099,5003,6007]

# Independent seeds: the first scan selects encounters, never tunes on these draws.
const CONFIRM_SEEDS = [7001,7013,7027,7039,7043,7057,7069,7079,7103,7121,7129,7151,7177,7187,7211,7229]
const VARIANTS = ["baseline","hp_85","attributes_75","combined"]

func _initialize() -> void:
 call_deferred("run")

func simulate(hero: String, enemy: Dictionary, attrs: Dictionary, seed_value: int, deck_override: Array = [], collect_metrics: bool = false) -> Dictionary:
 var game = DuelEngine.new()
 var deck: Array = Catalog.DECKS[hero] if deck_override.is_empty() else deck_override
 var expected: Array = [deck.duplicate(),enemy.deck.duplicate()]
 for cards in expected:
  cards.sort()
 if not game.setup(deck,enemy.deck,seed_value,int(Champions.BASE_HP[hero]),enemy.hp,attrs,enemy.attributes,enemy.power):
  return {"error":"setup"}
 while game.winner==-1 and game.round_number<=Audit.MAX_ROUNDS:
  var side: int = game.active
  for move in range(Audit.MAX_MOVES):
   if game.winner!=-1:
    break
   var plan: Dictionary = AI.choose_plan(game.view_for(side),"balanced" if side==0 else str(enemy.style))
   if int(plan.index)<0:
    break
   if not game.play(side,int(plan.index),int(plan.partner)) or not Audit.valid_state(game,expected):
    return {"error":"move"}
  if game.winner==-1:
   if not game.end_turn(side) or not Audit.valid_state(game,expected):
    return {"error":"turn"}
 var result: Dictionary = {"winner":game.winner,"rounds":mini(game.round_number,Audit.MAX_ROUNDS),"hp":game.sides[0].hp}
 if collect_metrics:
  var metrics: Dictionary = {"enemy_max_hp":game.sides[1].max_hp,"enemy_hp":game.sides[1].hp,"enemy_healed":0,"enemy_blocked":0,"enemy_damage_taken":0,"enemy_power_uses":0,"enemy_heal_reactions":0}
  for event in game.events:
   if int(event.get("side",-1))!=1:
    continue
   match str(event.type):
    "heal":
     metrics.enemy_healed += int(event.amount)
    "damage":
     metrics.enemy_damage_taken += int(event.amount)
     metrics.enemy_blocked += int(event.get("blocked",0))
    "boss_power":
     metrics.enemy_power_uses += 1
    "reaction":
     metrics.enemy_heal_reactions += int(str(event.get("effect",""))=="heal")
  result.metrics = metrics
 return result

func hero_attributes(hero: String,level_value: int) -> Dictionary:
 var attrs: Dictionary = Champions.empty_attributes()
 var focus: Array = ["strength","vitality","resistance","energy"] if hero=="warrior" else ["intelligence","vitality","energy","recovery"]
 for i in range(level_value-1):
  attrs[focus[i%focus.size()]] += 1
 return attrs

func candidate(enemy: Dictionary,variant: String) -> Dictionary:
 var result: Dictionary = enemy.duplicate(true)
 if variant=="hp_85":
  result.hp = maxi(1,roundi(float(enemy.hp)*0.85))
 elif variant=="combined":
  result.hp = maxi(1,roundi(float(enemy.hp)*0.90))
 if variant in ["attributes_75","combined"]:
  for key in result.attributes:
   result.attributes[key] = roundi(float(enemy.attributes[key])*0.75)
 return result

func confirmation(rows: Array) -> Dictionary:
 var comparisons: Array = []
 var attempts: int = 0
 var errors: int = 0
 for row in rows:
  if row.rank!="CHEFE" and not (row.classes.warrior.wins<=2 and row.classes.mage.wins<=2) and row.classes.warrior.wins!=0 and row.classes.mage.wins!=0:
   continue
  var enemy: Dictionary = Tower.story_encounter(int(row.step)-1,int(row.level),false)
  var entry: Dictionary = {"step":row.step,"rank":row.rank,"enemy":row.enemy,"classes":{}}
  for hero in ["warrior","mage"]:
   var attrs: Dictionary = hero_attributes(hero,int(row.level))
   var baseline: Dictionary = {}
   var class_results: Dictionary = {}
   for variant in VARIANTS:
    var adjusted: Dictionary = candidate(enemy,variant)
    var totals: Dictionary = {"wins":0,"losses":0,"timeouts":0,"errors":0,"rescued":0,"regressed":0,"paired_valid":0}
    for seed_value in CONFIRM_SEEDS:
     attempts += 1
     var outcome: Dictionary = simulate(hero,adjusted,attrs,seed_value)
     if outcome.has("error"):
      errors += 1
      totals.errors += 1
      continue
     var won: bool = outcome.winner==0
     totals.wins += int(won)
     totals.losses += int(outcome.winner==1)
     totals.timeouts += int(outcome.winner==-1)
     if variant=="baseline":
      baseline[seed_value] = won
     elif baseline.has(seed_value):
      totals.paired_valid += 1
      totals.rescued += int(won and not bool(baseline[seed_value]))
      totals.regressed += int(not won and bool(baseline[seed_value]))
    totals.win_rate = float(totals.wins)/maxi(1,CONFIRM_SEEDS.size()-int(totals.errors))
    totals.enemy_hp = adjusted.hp
    totals.enemy_attributes = adjusted.attributes
    class_results[variant] = totals
   entry.classes[hero] = class_results
  comparisons.append(entry)
  print("CAMPAIGN_CONFIRM: "+JSON.stringify(entry))
 return {"method":"all bosses, both classes <=2 initial wins, or either class zero wins; independent seeds; paired results; no live balance changes","seeds":CONFIRM_SEEDS,"variants":VARIANTS,"attempts":attempts,"errors":errors,"encounters":comparisons}

# Experimental purchase orders, never applied to the player's save.
# The first column is the minimum number of completed story encounters.
const PATCH_SEEDS = [9001,9011,9013,9029,9041,9043,9049,9059,9067,9091,9103,9109,9127,9133,9137,9151]
const PROGRESSION_SEEDS = [8009,8011,8017,8039,8053,8059,8069,8081]
const UPGRADE_PLANS = {
 "warrior":[[2,"ward","physical_ward"],[4,"ambush","precision_cut"],[7,"heavy","warrior_crush"],[12,"dodge","action_mana"],[18,"strike","warrior_hammerfall"],[25,"renewal","field_salve"],[35,"heavy","warrior_execution"],[45,"strike","warrior_breaker"],[55,"dodge","action_disarm"]],
 "mage":[[2,"ambush","physical_ward"],[4,"ward","action_mana"],[7,"dodge","mage_channel"],[12,"ambush","mage_affliction"],[18,"arcane_combo","mage_arcane_harvest"],[25,"renewal","field_salve"],[35,"fire","mage_channel"],[45,"dodge","action_disarm"],[55,"arcane_combo","mage_emberstorm"]]
}

func new_progression(hero: String) -> Dictionary:
 var collection: Dictionary = Catalog.new_account_collection()
 return {"collection":collection,"gold":250,"deck":Catalog.initial_deck(hero,collection),"next":0,"spent":0,"upgrades":[]}

func advance_deck(hero: String, state: Dictionary, step: int) -> bool:
 var plan: Array = UPGRADE_PLANS[hero]
 while int(state.next)<plan.size():
  var change: Array = plan[int(state.next)]
  if step<int(change[0]):
   break
  var old: String = str(change[1])
  var id: String = str(change[2])
  var index: int = state.deck.find(old)
  if index<0 or not Catalog.allowed(id,hero):
   return false
  var needed: int = state.deck.count(id)+1
  var owned: int = int(state.collection.get(id,0))
  if needed>Catalog.copy_limit(id):
   return false
  var cost: int = maxi(0,needed-owned)*Catalog.price(id)
  if int(state.gold)<cost:
   break
  var updated_deck: Array = state.deck.duplicate()
  var updated_collection: Dictionary = state.collection.duplicate()
  updated_deck[index] = id
  updated_collection[id] = maxi(owned,needed)
  if not Catalog.valid_deck(updated_deck,hero,updated_collection):
   return false
  state.deck = updated_deck
  state.collection = updated_collection
  state.gold -= cost
  state.spent += cost
  state.next += 1
  state.upgrades.append({"before_encounter":step+1,"removed":old,"added":id,"cost":cost})
 return Catalog.valid_deck(state.deck,hero,state.collection) and int(state.gold)>=0

# Model a single successful completion of each prior encounter.
# No mission rewards, grinding, paid unlocks or modification of save files.
func earn_story_rewards(state: Dictionary,step: int) -> void:
 state.gold += Champions.gold_reward(true,false)+Campaign.gold_bonus(step)
 var tower: int = Campaign.reward_tower(step)
 var awards: Array[String] = []
 if tower>0:
  state.gold += 20*tower
  if Campaign.reward_floor(step)==3:
   state.gold += 100*tower
   state.gold += Champions.grant_card(state,str(Champions.TOWER_REWARDS[tower]),awards)
 if Campaign.CHAPTER_CARD_REWARDS.has(step):
  state.gold += Champions.grant_card(state,str(Campaign.CHAPTER_CARD_REWARDS[step]),awards)

# Independent seed pairs compare the actual live patch to the old encounter.
func compare_patch(hero: String,original: Dictionary,adjusted: Dictionary,attrs: Dictionary,deck: Array) -> Dictionary:
 var counts: Dictionary = {"original_wins":0,"adjusted_wins":0,"original_timeouts":0,"adjusted_timeouts":0,"rescued":0,"regressed":0,"paired_valid":0,"errors":0,"attempts":0}
 for seed_value in PATCH_SEEDS:
  counts.attempts += 2
  var a: Dictionary = simulate(hero,original,attrs,seed_value,deck)
  var b: Dictionary = simulate(hero,adjusted,attrs,seed_value,deck)
  if a.has("error") or b.has("error"):
   counts.errors += int(a.has("error"))+int(b.has("error"))
   continue
  var won_a: bool = a.winner==0
  var won_b: bool = b.winner==0
  counts.original_wins += int(won_a)
  counts.adjusted_wins += int(won_b)
  counts.original_timeouts += int(a.winner==-1)
  counts.adjusted_timeouts += int(b.winner==-1)
  counts.rescued += int(won_b and not won_a)
  counts.regressed += int(won_a and not won_b)
  counts.paired_valid += 1
 return counts

# Focused independent sample: the third boss has extreme sustain.
# No candidate modifies the actual campaign, the profile or the card catalogue.
const BLOOD_STEP = 29
const BLOOD_SEEDS = [10007,10009,10037,10039,10061,10067,10069,10079,10091,10093,10099,10103,10111,10133,10139,10141,10151,10159,10163,10169,10177,10181,10193,10211,10223,10243,10247,10253,10259,10267,10271,10273]
const BLOOD_VARIANTS = ["baseline","hp_70","attrs_50","sustain_deck","combined"]
# Independent follow-up: compare stronger candidates against the actual v0.0.95 patch.
const BLOOD_FOLLOWUP_SEEDS = [11003,11027,11047,11057,11059,11069,11071,11083,11087,11093,11113,11117,11119,11131,11149,11159,11161,11171,11173,11177,11197,11213,11239,11243,11251,11257,11261,11273,11279,11287,11299,11311]
const BLOOD_FOLLOWUP_VARIANTS = ["hp_70","hp_60","hp_70_attrs_50","hp_60_attrs_75"]
# Fourth boss: isolate armor scaling and life, preserving deck and power.
const BRONZE_STEP = 39
const BRONZE_SEEDS = [12007,12011,12037,12041,12043,12049,12071,12073,12097,12101,12107,12109,12113,12119,12143,12149,12157,12161,12163,12197,12203,12211,12227,12239,12241,12251,12253,12263,12269,12277,12281,12289]
const BRONZE_VARIANTS = ["baseline","hp_70","attrs_50","hp_70_resistance_50","hp_60_attrs_75"]
# Guards preceding the Bronze Commander: independent paired samples.
const WALL_STEPS = [37,38]
const WALL_VARIANTS = ["baseline","hp_70","hp_60","hp_70_attrs_50","hp_60_attrs_75"]
const WALL_SEEDS = [13001,13003,13007,13009,13033,13037,13043,13049,13063,13093,13099,13103,13109,13121,13127,13147,13151,13159,13163,13171,13177,13183,13187,13217,13219,13229,13241,13249,13259,13267,13291,13297]
# Chapter five: the regent and four enemies flagged by the evolved-deck audit.
const CROWN_STEPS = [41,42,45,48,49]
const CROWN_VARIANTS = ["baseline","hp_70","hp_60","hp_70_attrs_50","hp_60_attrs_75"]
const CROWN_SEEDS = [14009,14011,14029,14033,14051,14057,14071,14081,14083,14087,14107,14143,14149,14153,14159,14173,14177,14197,14207,14221,14243,14249,14251,14281,14293,14303,14321,14323,14327,14341,14347,14369]
# Novas sementes independentes; carcereiro e capitao precisam de mais opcoes.
# Para o regente, testar ajustes suaves em vez de repetir a reducao de 40%.
const CROWN_FOLLOWUP_STEPS = [41,45,49]
const CROWN_GUARD_VARIANTS = ["baseline","hp_60_attrs_75","hp_60_attrs_50","hp_50_attrs_75","hp_50_attrs_50"]
const CROWN_REGENT_VARIANTS = ["baseline","hp_90","hp_85","hp_90_attrs_75","hp_85_attrs_75"]
const CROWN_FOLLOWUP_SEEDS = [15013,15017,15031,15053,15061,15073,15077,15083,15091,15101,15107,15121,15131,15137,15139,15149]
const CROWN_FOLLOWUP_SCALING = {
 "hp_60_attrs_50":[60,50],"hp_50_attrs_75":[50,75],"hp_50_attrs_50":[50,50],
 "hp_90":[90,100],"hp_85":[85,100],"hp_90_attrs_75":[90,75],"hp_85_attrs_75":[85,75]
}
# Cidade dos Espelhos: os quatro confrontos com menor minimo de vitorias.
const MIRROR_STEPS = [50,55,56,59]
const MIRROR_VARIANTS = ["baseline","hp_70","hp_60","hp_70_attrs_50","hp_60_attrs_75"]
const MIRROR_SEEDS = [16001,16007,16033,16057,16061,16063,16067,16069,16073,16087,16091,16097,16103,16111,16127,16139,16141,16183,16187,16189,16193,16217,16223,16229,16231,16249,16253,16267,16273,16301,16319,16333]
const ROOT_VARIANTS = ["baseline","disarm","offense","combined"]
const ROOT_SEEDS = [17011,17021,17027,17029,17033,17041,17047,17053,17077,17093,17099,17107,17117,17123,17137,17159]
const ROOT_SWAPS = {
 "warrior":[["field_salve","action_disarm"],["strike","warrior_iron_finish"]],
 "mage":[["field_salve","mage_unbind"],["arcane_combo","mage_shattered_prism"]]
}
const BLOOD_SWAPS = [["blood_oath","guard"],["renegade_hunger","arcane"],["renegade_fangs","strike"]]

func blood_candidate(original: Dictionary,variant: String) -> Dictionary:
 var enemy: Dictionary = original.duplicate(true)
 if CROWN_FOLLOWUP_SCALING.has(variant):
  var scale_values: Array = CROWN_FOLLOWUP_SCALING[variant]
  enemy.hp = maxi(1,roundi(float(original.hp)*float(scale_values[0])/100.0))
  for key in enemy.attributes:
   enemy.attributes[key] = roundi(float(original.attributes[key])*float(scale_values[1])/100.0)
 if variant in ["hp_70","combined"]:
  enemy.hp = maxi(1,roundi(float(original.hp)*(0.70 if variant=="hp_70" else 0.80)))
 if variant in ["hp_60","hp_60_attrs_75"]:
  enemy.hp = maxi(1,roundi(float(original.hp)*0.60))
 elif variant=="hp_70_attrs_50":
  enemy.hp = maxi(1,roundi(float(original.hp)*0.70))
 if variant in ["attrs_50","combined","hp_70_attrs_50","hp_60_attrs_75"]:
  for key in enemy.attributes:
   enemy.attributes[key] = roundi(float(original.attributes[key])*(0.50 if variant in ["attrs_50","hp_70_attrs_50"] else 0.75))
 if variant in ["sustain_deck","combined"]:
  for pair in BLOOD_SWAPS:
   var index: int = enemy.deck.find(pair[0])
   if index<0:
    return {}
   enemy.deck[index] = pair[1]
 var collection: Dictionary = {}
 for id in enemy.deck:
  collection[id] = Catalog.copy_limit(id)
 if not Catalog.valid_deck(enemy.deck,str(enemy["class"]),collection) or enemy.power!=original.power:
  return {}
 return enemy

func bronze_candidate(original: Dictionary,variant: String) -> Dictionary:
 if variant!="hp_70_resistance_50":
  return blood_candidate(original,variant)
 var enemy: Dictionary = original.duplicate(true)
 enemy.hp = maxi(1,roundi(float(original.hp)*0.70))
 enemy.attributes.resistance = roundi(float(original.attributes.resistance)*0.50)
 return enemy

func boss_experiment(hero: String,original: Dictionary,attrs: Dictionary,deck: Array,variants: Array,seeds: Array,kind: String = "blood") -> Dictionary:
 var results: Dictionary = {}
 var baseline: Dictionary = {}
 var attempts: int = 0
 var errors: int = 0
 for variant in variants:
  var enemy: Dictionary = bronze_candidate(original,variant) if kind=="bronze" else blood_candidate(original,variant)
  if enemy.is_empty():
   errors += 1
   continue
  var counts: Dictionary = {"wins":0,"losses":0,"timeouts":0,"errors":0,"paired_valid":0,"rescued":0,"regressed":0,"round_sum":0,"metrics":{}}
  for seed_value in seeds:
   attempts += 1
   var outcome: Dictionary = simulate(hero,enemy,attrs,seed_value,deck,true)
   if outcome.has("error"):
    errors += 1
    counts.errors += 1
    continue
   var won: bool = outcome.winner==0
   counts.wins += int(won)
   counts.losses += int(outcome.winner==1)
   counts.timeouts += int(outcome.winner==-1)
   counts.round_sum += int(outcome.rounds)
   for key in outcome.metrics:
    counts.metrics[key] = int(counts.metrics.get(key,0))+int(outcome.metrics[key])
   if variant==variants[0]:
    baseline[seed_value] = won
   elif baseline.has(seed_value):
    counts.paired_valid += 1
    counts.rescued += int(won and not bool(baseline[seed_value]))
    counts.regressed += int(not won and bool(baseline[seed_value]))
  counts.enemy_base_hp = enemy.hp
  counts.enemy_attributes = enemy.attributes
  counts.enemy_deck = enemy.deck
  results[variant] = counts
 return {"attempts":attempts,"errors":errors,"variants":results}

# Contadores da curva ativa, separados da auditoria historica.
func live_counts() -> Dictionary:
 return {"original_wins":0,"wins":0,"losses":0,"timeouts":0,"rescued":0,"regressed":0,"paired_valid":0,"round_sum":0}

func add_live_sample(counts: Dictionary,original: Dictionary,current: Dictionary) -> void:
 var before: bool = int(original.winner)==0
 var after: bool = int(current.winner)==0
 counts.original_wins += int(before)
 counts.wins += int(after)
 counts.losses += int(current.winner==1)
 counts.timeouts += int(current.winner==-1)
 counts.rescued += int(after and not before)
 counts.regressed += int(before and not after)
 counts.paired_valid += 1
 counts.round_sum += int(current.rounds)

func merge_live_counts(target: Dictionary,source: Dictionary) -> void:
 for key in source:
  target[key] += source[key]

# Testa alternativas compraveis pelo jogador com as recompensas ja obtidas.
# As compras e trocas existem somente nesta copia de simulacao.
func root_counter_deck(hero: String,state: Dictionary,variant: String) -> Dictionary:
 var deck: Array = state.deck.duplicate()
 var collection: Dictionary = state.collection.duplicate()
 var spent: int = 0
 for index in range(2):
  if variant=="baseline" or (variant=="disarm" and index!=0) or (variant=="offense" and index!=1):
   continue
  var pair: Array = ROOT_SWAPS[hero][index]
  var old: String = str(pair[0])
  var id: String = str(pair[1])
  var position: int = deck.find(old)
  if position<0 or not Catalog.allowed(id,hero):
   return {}
  var needed: int = deck.count(id)+1
  if needed>Catalog.copy_limit(id):
   return {}
  var owned: int = int(collection.get(id,0))
  spent += maxi(0,needed-owned)*Catalog.price(id)
  collection[id] = maxi(owned,needed)
  deck[position] = id
 if spent>int(state.gold) or not Catalog.valid_deck(deck,hero,collection):
  return {}
 return {"deck":deck,"cost":spent}

func root_counterplay(hero: String,original: Dictionary,attrs: Dictionary,state: Dictionary) -> Dictionary:
 var report: Dictionary = {"attempts":0,"errors":0,"enemy_variants":{}}
 for enemy_variant in ["baseline","hp_60_attrs_75"]:
  var enemy: Dictionary = blood_candidate(original,enemy_variant)
  var baseline: Dictionary = {}
  var results: Dictionary = {}
  for variant in ROOT_VARIANTS:
   var candidate: Dictionary = root_counter_deck(hero,state,variant)
   if candidate.is_empty() or enemy.is_empty():
    report.errors += 1
    continue
   var counts: Dictionary = {"wins":0,"losses":0,"timeouts":0,"rescued":0,"regressed":0,"paired_valid":0,"metrics":{},"cost":candidate.cost,"deck":candidate.deck}
   for seed_value in ROOT_SEEDS:
    report.attempts += 1
    var outcome: Dictionary = simulate(hero,enemy,attrs,seed_value,candidate.deck,true)
    if outcome.has("error"):
     report.errors += 1
     continue
    var won: bool = outcome.winner==0
    counts.wins += int(won)
    counts.losses += int(outcome.winner==1)
    counts.timeouts += int(outcome.winner==-1)
    for key in outcome.metrics:
     counts.metrics[key] = int(counts.metrics.get(key,0))+int(outcome.metrics[key])
    if variant=="baseline":
     baseline[seed_value] = won
    elif baseline.has(seed_value):
     counts.paired_valid += 1
     counts.rescued += int(won and not bool(baseline[seed_value]))
     counts.regressed += int(not won and bool(baseline[seed_value]))
   results[variant] = counts
  report.enemy_variants[enemy_variant] = results
 return report

func progression() -> Dictionary:
 var rows: Array = []
 var blood: Dictionary = {"step":BLOOD_STEP+1,"seeds":BLOOD_SEEDS,"variants":BLOOD_VARIANTS,"classes":{},"attempts":0,"errors":0}
 var blood_followup: Dictionary = {"step":BLOOD_STEP+1,"seeds":BLOOD_FOLLOWUP_SEEDS,"variants":BLOOD_FOLLOWUP_VARIANTS,"classes":{},"attempts":0,"errors":0}
 var bronze: Dictionary = {"step":BRONZE_STEP+1,"seeds":BRONZE_SEEDS,"variants":BRONZE_VARIANTS,"classes":{},"attempts":0,"errors":0}
 var wall: Dictionary = {"steps":[38,39],"seeds":WALL_SEEDS,"variants":WALL_VARIANTS,"encounters":[],"attempts":0,"errors":0}
 var crown: Dictionary = {"steps":[42,43,46,49,50],"seeds":CROWN_SEEDS,"variants":CROWN_VARIANTS,"encounters":[],"attempts":0,"errors":0}
 var crown_followup: Dictionary = {"steps":[42,46,50],"seeds":CROWN_FOLLOWUP_SEEDS,"guard_variants":CROWN_GUARD_VARIANTS,"regent_variants":CROWN_REGENT_VARIANTS,"encounters":[],"attempts":0,"errors":0}
 var mirror: Dictionary = {"steps":[51,56,57,60],"seeds":MIRROR_SEEDS,"variants":MIRROR_VARIANTS,"encounters":[],"attempts":0,"errors":0}
 var root_trials: Dictionary = {"step":42,"seeds":ROOT_SEEDS,"variants":ROOT_VARIANTS,"classes":{},"attempts":0,"errors":0}
 var live: Dictionary = {"method":"evolved deck versus shipped campaign encounter; same seeds as historical progression; unmodified encounters reuse identical outcomes","seeds":PROGRESSION_SEEDS,"attempts":0,"errors":0,"totals":{},"chapters":{},"weak_steps":[],"encounters":0}
 var patch_rows: Array = []
 var patch_attempts: int = 0
 var patch_errors: int = 0
 var states: Dictionary = {}
 var starters: Dictionary = {}
 var totals: Dictionary = {}
 var attempts: int = 0
 var errors: int = 0
 var xp: int = 0
 for hero in ["warrior","mage"]:
  states[hero] = new_progression(hero)
  starters[hero] = states[hero].deck.duplicate()
  totals[hero] = {"starter_wins":0,"upgraded_wins":0,"rescued":0,"regressed":0}
  live.totals[hero] = live_counts()
 for step in range(Campaign.TOTAL):
  var level_value: int = Champions.level_for(xp)
  var enemy: Dictionary = Tower.story_encounter(step,level_value,false)
  if enemy.is_empty():
   errors += 1
   break
  var row: Dictionary = {"step":step+1,"chapter":Campaign.chapter(step),"rank":Campaign.rank(step),"enemy":enemy.name,"level":level_value,"classes":{}}
  var patch_row: Dictionary = {"step":step+1,"enemy":enemy.name,"classes":{}}
  var wall_row: Dictionary = {"step":step+1,"enemy":enemy.name,"level":level_value,"classes":{},"attempts":0,"errors":0}
  var crown_row: Dictionary = {"step":step+1,"enemy":enemy.name,"level":level_value,"classes":{},"attempts":0,"errors":0}
  var followup_row: Dictionary = {"step":step+1,"enemy":enemy.name,"level":level_value,"classes":{},"attempts":0,"errors":0}
  var mirror_row: Dictionary = {"step":step+1,"enemy":enemy.name,"level":level_value,"classes":{},"attempts":0,"errors":0}
  var patched: bool = Tower.STORY_BALANCE.has(step)
  var adjusted: Dictionary = Tower.story_encounter(step,level_value) if patched else {}
  var actual_enemy: Dictionary = adjusted if patched else enemy
  var live_row: Dictionary = {"step":step+1,"chapter":row.chapter,"enemy":enemy.name,"level":level_value,"patched":patched,"enemy_hp":int(Tower.public_preview(actual_enemy).hp),"classes":{},"flags":[]}
  var chapter_key: String = str(row.chapter)
  if not live.chapters.has(chapter_key):
   live.chapters[chapter_key] = {"warrior":live_counts(),"mage":live_counts()}
  for hero in ["warrior","mage"]:
   var state: Dictionary = states[hero]
   if not advance_deck(hero,state,step):
    errors += 1
    continue
   var attrs: Dictionary = hero_attributes(hero,level_value)
   var live_stats: Dictionary = live_counts()
   var counts: Dictionary = {"starter_wins":0,"upgraded_wins":0,"starter_timeouts":0,"upgraded_timeouts":0,"rescued":0,"regressed":0,"paired_valid":0,"errors":0,"gold":state.gold,"spent":state.spent,"deck":state.deck.duplicate(),"upgrades":state.upgrades.duplicate(true)}
   for seed_value in PROGRESSION_SEEDS:
    attempts += 2
    var fixed: Dictionary = simulate(hero,enemy,attrs,seed_value,starters[hero])
    var improved: Dictionary = simulate(hero,enemy,attrs,seed_value,state.deck)
    if fixed.has("error") or improved.has("error"):
     errors += int(fixed.has("error"))+int(improved.has("error"))
     counts.errors += 1
     continue
    var a: bool = fixed.winner==0
    var b: bool = improved.winner==0
    counts.starter_wins += int(a)
    counts.upgraded_wins += int(b)
    counts.starter_timeouts += int(fixed.winner==-1)
    counts.upgraded_timeouts += int(improved.winner==-1)
    counts.rescued += int(b and not a)
    counts.regressed += int(a and not b)
    counts.paired_valid += 1
    # A curva historica nao muda. Reexecuta somente os encontros ajustados.
    var actual: Dictionary = improved
    if patched:
     live.attempts += 1
     actual = simulate(hero,actual_enemy,attrs,seed_value,state.deck)
    if actual.has("error"):
     live.errors += 1
     continue
    add_live_sample(live_stats,improved,actual)
   live_row.classes[hero] = live_stats
   merge_live_counts(live.totals[hero],live_stats)
   merge_live_counts(live.chapters[chapter_key][hero],live_stats)
   if int(live_stats.paired_valid)==PROGRESSION_SEEDS.size() and int(live_stats.wins)<=2:
    live_row.flags.append(hero+":low_wins")
   for key in totals[hero]:
    totals[hero][key] += counts[key]
   row.classes[hero] = counts
   if patched:
    var patch: Dictionary = compare_patch(hero,enemy,adjusted,attrs,state.deck)
    patch_row.classes[hero] = patch
    patch_attempts += int(patch.attempts)
    patch_errors += int(patch.errors)
   if step==BLOOD_STEP:
    var boss_test: Dictionary = boss_experiment(hero,enemy,attrs,state.deck,BLOOD_VARIANTS,BLOOD_SEEDS)
    blood.classes[hero] = boss_test.variants
    blood.attempts += int(boss_test.attempts)
    blood.errors += int(boss_test.errors)
    var followup: Dictionary = boss_experiment(hero,enemy,attrs,state.deck,BLOOD_FOLLOWUP_VARIANTS,BLOOD_FOLLOWUP_SEEDS)
    blood_followup.classes[hero] = followup.variants
    blood_followup.attempts += int(followup.attempts)
    blood_followup.errors += int(followup.errors)
   if step==BRONZE_STEP:
    var bronze_test: Dictionary = boss_experiment(hero,enemy,attrs,state.deck,BRONZE_VARIANTS,BRONZE_SEEDS,"bronze")
    bronze.classes[hero] = bronze_test.variants
    bronze.attempts += int(bronze_test.attempts)
    bronze.errors += int(bronze_test.errors)
   if step in WALL_STEPS:
    var wall_test: Dictionary = boss_experiment(hero,enemy,attrs,state.deck,WALL_VARIANTS,WALL_SEEDS)
    wall_row.classes[hero] = wall_test.variants
    wall_row.attempts += int(wall_test.attempts)
    wall_row.errors += int(wall_test.errors)
   if step in CROWN_STEPS:
    var crown_test: Dictionary = boss_experiment(hero,enemy,attrs,state.deck,CROWN_VARIANTS,CROWN_SEEDS)
    crown_row.classes[hero] = crown_test.variants
    crown_row.attempts += int(crown_test.attempts)
    crown_row.errors += int(crown_test.errors)
   if step in CROWN_FOLLOWUP_STEPS:
    var followup_variants: Array = CROWN_REGENT_VARIANTS if step==49 else CROWN_GUARD_VARIANTS
    var crown_retest: Dictionary = boss_experiment(hero,enemy,attrs,state.deck,followup_variants,CROWN_FOLLOWUP_SEEDS)
    followup_row.classes[hero] = crown_retest.variants
    followup_row.attempts += int(crown_retest.attempts)
    followup_row.errors += int(crown_retest.errors)
   if step in MIRROR_STEPS:
    var mirror_test: Dictionary = boss_experiment(hero,enemy,attrs,state.deck,MIRROR_VARIANTS,MIRROR_SEEDS)
    mirror_row.classes[hero] = mirror_test.variants
    mirror_row.attempts += int(mirror_test.attempts)
    mirror_row.errors += int(mirror_test.errors)
   if step==41:
    var counter_test: Dictionary = root_counterplay(hero,enemy,attrs,state)
    root_trials.classes[hero] = counter_test.enemy_variants
    root_trials.attempts += int(counter_test.attempts)
    root_trials.errors += int(counter_test.errors)
   earn_story_rewards(state,step)
  if step in WALL_STEPS:
   wall.encounters.append(wall_row)
   wall.attempts += int(wall_row.attempts)
   wall.errors += int(wall_row.errors)
   print("CAMPAIGN_WALL: "+JSON.stringify(wall_row))
  if step in CROWN_STEPS:
   crown.encounters.append(crown_row)
   crown.attempts += int(crown_row.attempts)
   crown.errors += int(crown_row.errors)
   print("CAMPAIGN_CROWN: "+JSON.stringify(crown_row))
  if step in CROWN_FOLLOWUP_STEPS:
   crown_followup.encounters.append(followup_row)
   crown_followup.attempts += int(followup_row.attempts)
   crown_followup.errors += int(followup_row.errors)
   print("CAMPAIGN_CROWN_FOLLOWUP: "+JSON.stringify(followup_row))
  if step in MIRROR_STEPS:
   mirror.encounters.append(mirror_row)
   mirror.attempts += int(mirror_row.attempts)
   mirror.errors += int(mirror_row.errors)
   print("CAMPAIGN_MIRROR: "+JSON.stringify(mirror_row))
  if step==41:
   print("CAMPAIGN_ROOT_COUNTERPLAY: "+JSON.stringify(root_trials))
  if step==BRONZE_STEP:
   print("CAMPAIGN_BRONZE: "+JSON.stringify(bronze))
  if step==BLOOD_STEP:
   print("CAMPAIGN_BLOOD: "+JSON.stringify(blood))
   print("CAMPAIGN_BLOOD_FOLLOWUP: "+JSON.stringify(blood_followup))
  if patched:
   patch_rows.append(patch_row)
   print("CAMPAIGN_PATCH: "+JSON.stringify(patch_row))
  row.live = live_row
  live.encounters += 1
  if not live_row.flags.is_empty():
   live.weak_steps.append({"step":step+1,"enemy":enemy.name,"flags":live_row.flags})
  rows.append(row)
  print("CAMPAIGN_LIVE: "+JSON.stringify(live_row))
  print("CAMPAIGN_PROGRESSION: "+JSON.stringify(row))
  xp += Campaign.experience(step)
 return {"method":"actual new-profile starter vs affordable scripted deck changes, identical seed and attributes; assumes each prior encounter completed once, no mission or loss rewards","seeds":PROGRESSION_SEEDS,"attempts":attempts,"errors":errors,"encounters":rows,"totals":totals,"plans":UPGRADE_PLANS,"blood_experiment":blood,"blood_followup":blood_followup,"bronze_experiment":bronze,"wall_experiment":wall,"crown_experiment":crown,"crown_followup":crown_followup,"mirror_experiment":mirror,"root_counterplay":root_trials,"live_progression":live,"patch":{"method":"live adjustment vs original; same evolved deck, attributes and independent seed","seeds":PATCH_SEEDS,"attempts":patch_attempts,"errors":patch_errors,"encounters":patch_rows}}

# Focused mode preserves the same progression economy and skips unrelated duels.
func run_focused(path: String,mode: String) -> void:
 var targets: Array = WALL_STEPS+[BRONZE_STEP] if mode=="wall" else CROWN_STEPS.duplicate()
 var variants: Array = WALL_VARIANTS if mode=="wall" else CROWN_VARIANTS
 var seeds: Array = WALL_SEEDS if mode=="wall" else CROWN_SEEDS
 var expected: int = 2*targets.size()*variants.size()*seeds.size()
 if mode=="wall":
  expected = 2*WALL_STEPS.size()*variants.size()*seeds.size()+4*targets.size()*PATCH_SEEDS.size()
 var states: Dictionary = {}
 for hero in ["warrior","mage"]:
  states[hero] = new_progression(hero)
 var rows: Array = []
 var xp: int = 0
 var attempts: int = 0
 var errors: int = 0
 for step in range(int(targets.back())+1):
  var level_value: int = Champions.level_for(xp)
  var selected: bool = targets.has(step)
  var enemy: Dictionary = Tower.story_encounter(step,level_value,false) if selected else {}
  if selected and enemy.is_empty():
   printerr("CAMPAIGN_INVALID: focused encounter ",step)
   quit(1)
   return
  var live_patch: bool = mode=="wall" and step==BRONZE_STEP
  var row: Dictionary = {"step":step+1,"level":level_value,"classes":{},"type":"live_patch" if live_patch else ("candidates_and_live_patch" if mode=="wall" else "candidates")}
  if selected:
   row.enemy = enemy.name
   if mode=="wall" and not live_patch:
    row.live_classes = {}
  for hero in ["warrior","mage"]:
   var state: Dictionary = states[hero]
   if not advance_deck(hero,state,step):
    printerr("CAMPAIGN_INVALID: focused progression ",hero," ",step)
    quit(1)
    return
   if selected:
    var attrs: Dictionary = hero_attributes(hero,level_value)
    var result: Dictionary = {}
    if live_patch:
     result = compare_patch(hero,enemy,Tower.story_encounter(step,level_value),attrs,state.deck)
    else:
     result = boss_experiment(hero,enemy,attrs,state.deck,variants,seeds)
    row.classes[hero] = result
    attempts += int(result.attempts)
    errors += int(result.errors)
    if mode=="wall" and not live_patch:
     var applied: Dictionary = compare_patch(hero,enemy,Tower.story_encounter(step,level_value),attrs,state.deck)
     row.live_classes[hero] = applied
     attempts += int(applied.attempts)
     errors += int(applied.errors)
   earn_story_rewards(state,step)
  if selected:
   rows.append(row)
   print("CAMPAIGN_FOCUS: "+JSON.stringify(row))
  xp += Campaign.experience(step)
 var report: Dictionary = {"mode":mode,"method":"focused AI vs AI; affordable evolved decks, paired independent seeds, victory XP only; no profile changes","variants":variants,"seeds":seeds,"patch_seeds":PATCH_SEEDS if mode=="wall" else [],"attempts":attempts,"expected_attempts":expected,"errors":errors,"encounters":rows}
 var file = FileAccess.open(path,FileAccess.WRITE)
 if file==null:
  printerr("CAMPAIGN_INVALID: focused report could not be written")
  quit(1)
  return
 file.store_string(JSON.stringify(report,"  "))
 file.close()
 print("CAMPAIGN_SUMMARY: "+JSON.stringify({"mode":mode,"encounters":rows.size(),"attempts":attempts,"expected_attempts":expected,"errors":errors}))
 quit(0 if errors==0 and attempts==expected and rows.size()==targets.size() else 1)

func run() -> void:
 var args: PackedStringArray = OS.get_cmdline_user_args()
 var path: String = args[0] if not args.is_empty() else "user://campaign-report.json"
 var mode: String = args[1] if args.size()>1 else "full"
 if args.size()>2 or mode not in ["full","wall","crown"]:
  printerr("CAMPAIGN_INVALID: expected report path and optional full, wall or crown")
  quit(2)
  return
 if mode!="full":
  run_focused(path,mode)
  return
 var rows: Array = []
 var errors: int = 0
 var attempts: int = 0
 var xp: int = 0
 var previous: Dictionary = {}
 for step in range(Campaign.TOTAL):
  var level_value: int = Champions.level_for(xp)
  var enemy: Dictionary = Tower.story_encounter(step,level_value,false)
  if enemy.is_empty():
   printerr("CAMPAIGN_INVALID: encounter ",step)
   quit(1)
   return
  var row: Dictionary = {"step":step+1,"chapter":Campaign.chapter(step),"rank":Campaign.rank(step),"enemy":enemy.name,"level":level_value,"enemy_hp":enemy.hp,"classes":{},"flags":[]}
  for hero in ["warrior","mage"]:
   var attrs: Dictionary = hero_attributes(hero,level_value)
   var totals: Dictionary = {"wins":0,"losses":0,"timeouts":0,"errors":0,"round_sum":0,"remaining_hp_sum":0}
   for seed_value in SEEDS:
    attempts += 1
    var outcome: Dictionary = simulate(hero,enemy,attrs,seed_value)
    if outcome.has("error"):
     errors += 1
     totals.errors += 1
     continue
    totals.wins += int(outcome.winner==0)
    totals.losses += int(outcome.winner==1)
    totals.timeouts += int(outcome.winner==-1)
    totals.round_sum += int(outcome.rounds)
    totals.remaining_hp_sum += int(outcome.hp)
   var valid: int = SEEDS.size()-int(totals.errors)
   totals.win_rate = float(totals.wins)/maxi(1,valid)
   row.classes[hero] = totals
   if totals.errors==0:
    if totals.wins<=2:
     row.flags.append(hero+":low_wins")
    if previous.has(hero) and float(previous[hero])-float(totals.win_rate)>=0.375:
     row.flags.append(hero+":difficulty_jump")
    previous[hero] = totals.win_rate
   else:
    previous.erase(hero)
  rows.append(row)
  print("CAMPAIGN_STEP: "+JSON.stringify(row))
  xp += Campaign.experience(step)
 var confirmed: Dictionary = confirmation(rows)
 var progressed: Dictionary = progression()
 var file = FileAccess.open(path,FileAccess.WRITE)
 if file==null:
  quit(1)
  return
 file.store_string(JSON.stringify({"method":"AI vs AI; free classes, historical Catalog.DECKS (not current new-account mage), deterministic seeds, victory XP only, fixed attribute allocation; flags are exploratory, not human win rates","seeds":SEEDS,"attempts":attempts,"errors":errors,"encounters":rows,"confirmation":confirmed,"progression":progressed},"  "))
 file.close()
 print("CAMPAIGN_SUMMARY: "+JSON.stringify({"encounters":rows.size(),"attempts":attempts,"errors":errors,"confirmation_encounters":confirmed.encounters.size(),"confirmation_attempts":confirmed.attempts,"confirmation_errors":confirmed.errors,"progression_attempts":progressed.attempts,"progression_errors":progressed.errors,"progression_totals":progressed.totals,"patch_attempts":progressed.patch.attempts,"patch_errors":progressed.patch.errors,"blood_attempts":progressed.blood_experiment.attempts,"blood_errors":progressed.blood_experiment.errors,"blood_followup_attempts":progressed.blood_followup.attempts,"blood_followup_errors":progressed.blood_followup.errors,"bronze_attempts":progressed.bronze_experiment.attempts,"bronze_errors":progressed.bronze_experiment.errors,"wall_attempts":progressed.wall_experiment.attempts,"wall_errors":progressed.wall_experiment.errors,"crown_attempts":progressed.crown_experiment.attempts,"crown_errors":progressed.crown_experiment.errors,"crown_followup_attempts":progressed.crown_followup.attempts,"crown_followup_errors":progressed.crown_followup.errors,"mirror_attempts":progressed.mirror_experiment.attempts,"mirror_errors":progressed.mirror_experiment.errors,"root_attempts":progressed.root_counterplay.attempts,"root_errors":progressed.root_counterplay.errors,"live_attempts":progressed.live_progression.attempts,"live_errors":progressed.live_progression.errors,"live_totals":progressed.live_progression.totals,"live_weak_steps":progressed.live_progression.weak_steps.size()}))
 quit(0 if errors==0 and attempts==Campaign.TOTAL*2*SEEDS.size() and confirmed.errors==0 and confirmed.attempts==confirmed.encounters.size()*2*VARIANTS.size()*CONFIRM_SEEDS.size() and progressed.errors==0 and progressed.attempts==Campaign.TOTAL*4*PROGRESSION_SEEDS.size() and progressed.patch.errors==0 and progressed.patch.attempts==Tower.STORY_BALANCE.size()*4*PATCH_SEEDS.size() and progressed.blood_experiment.errors==0 and progressed.blood_experiment.attempts==2*BLOOD_VARIANTS.size()*BLOOD_SEEDS.size() and progressed.blood_followup.errors==0 and progressed.blood_followup.attempts==2*BLOOD_FOLLOWUP_VARIANTS.size()*BLOOD_FOLLOWUP_SEEDS.size() and progressed.bronze_experiment.errors==0 and progressed.bronze_experiment.attempts==2*BRONZE_VARIANTS.size()*BRONZE_SEEDS.size() and progressed.wall_experiment.errors==0 and progressed.wall_experiment.encounters.size()==WALL_STEPS.size() and progressed.wall_experiment.attempts==2*WALL_STEPS.size()*WALL_VARIANTS.size()*WALL_SEEDS.size() and progressed.crown_experiment.errors==0 and progressed.crown_experiment.encounters.size()==CROWN_STEPS.size() and progressed.crown_experiment.attempts==2*CROWN_STEPS.size()*CROWN_VARIANTS.size()*CROWN_SEEDS.size() and progressed.crown_followup.errors==0 and progressed.crown_followup.encounters.size()==CROWN_FOLLOWUP_STEPS.size() and progressed.crown_followup.attempts==2*(2*CROWN_GUARD_VARIANTS.size()+CROWN_REGENT_VARIANTS.size())*CROWN_FOLLOWUP_SEEDS.size() and progressed.mirror_experiment.errors==0 and progressed.mirror_experiment.encounters.size()==MIRROR_STEPS.size() and progressed.mirror_experiment.attempts==2*MIRROR_STEPS.size()*MIRROR_VARIANTS.size()*MIRROR_SEEDS.size() and progressed.root_counterplay.errors==0 and progressed.root_counterplay.attempts==4*ROOT_VARIANTS.size()*ROOT_SEEDS.size() and progressed.live_progression.errors==0 and progressed.live_progression.attempts==2*Tower.STORY_BALANCE.size()*PROGRESSION_SEEDS.size() and progressed.live_progression.encounters==Campaign.TOTAL and progressed.live_progression.totals.warrior.paired_valid==Campaign.TOTAL*PROGRESSION_SEEDS.size() and progressed.live_progression.totals.mage.paired_valid==Campaign.TOTAL*PROGRESSION_SEEDS.size() else 1)
