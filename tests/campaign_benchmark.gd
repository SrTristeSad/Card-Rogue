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

func simulate(hero: String, enemy: Dictionary, attrs: Dictionary, seed_value: int) -> Dictionary:
 var game = DuelEngine.new()
 var deck: Array = Catalog.DECKS[hero]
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
 return {"winner":game.winner,"rounds":mini(game.round_number,Audit.MAX_ROUNDS),"hp":game.sides[0].hp}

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
  var enemy: Dictionary = Tower.story_encounter(int(row.step)-1,int(row.level))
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

func run() -> void:
 var rows: Array = []
 var errors: int = 0
 var attempts: int = 0
 var xp: int = 0
 var previous: Dictionary = {}
 for step in range(Campaign.TOTAL):
  var level_value: int = Champions.level_for(xp)
  var enemy: Dictionary = Tower.story_encounter(step,level_value)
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
 var args: PackedStringArray = OS.get_cmdline_user_args()
 var path: String = args[0] if not args.is_empty() else "user://campaign-report.json"
 var file = FileAccess.open(path,FileAccess.WRITE)
 if file==null:
  quit(1)
  return
 file.store_string(JSON.stringify({"method":"AI vs AI; free classes, starter decks, deterministic seeds, victory XP only, fixed attribute allocation; flags are exploratory, not human win rates","seeds":SEEDS,"attempts":attempts,"errors":errors,"encounters":rows,"confirmation":confirmed},"  "))
 file.close()
 print("CAMPAIGN_SUMMARY: "+JSON.stringify({"encounters":rows.size(),"attempts":attempts,"errors":errors,"confirmation_encounters":confirmed.encounters.size(),"confirmation_attempts":confirmed.attempts,"confirmation_errors":confirmed.errors}))
 quit(0 if errors==0 and attempts==Campaign.TOTAL*2*SEEDS.size() and confirmed.errors==0 and confirmed.attempts==confirmed.encounters.size()*2*VARIANTS.size()*CONFIRM_SEEDS.size() else 1)
