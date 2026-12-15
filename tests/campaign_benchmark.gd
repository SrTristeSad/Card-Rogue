extends SceneTree
const Campaign = preload("res://scripts/duel/campaign.gd")
const Tower = preload("res://scripts/duel/tower.gd")
const Champions = preload("res://scripts/duel/champions.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const DuelEngine = preload("res://scripts/duel/engine.gd")
const AI = preload("res://scripts/duel/ai.gd")
const Audit = preload("res://scripts/duel/balance_audit.gd")
const SEEDS = [17,101,503,2027,3037,4099,5003,6007]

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
   var attrs: Dictionary = Champions.empty_attributes()
   var focus: Array = ["strength","vitality","resistance","energy"] if hero=="warrior" else ["intelligence","vitality","energy","recovery"]
   for i in range(level_value-1):
    attrs[focus[i%focus.size()]] += 1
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
 var args: PackedStringArray = OS.get_cmdline_user_args()
 var path: String = args[0] if not args.is_empty() else "user://campaign-report.json"
 var file = FileAccess.open(path,FileAccess.WRITE)
 if file==null:
  quit(1)
  return
 file.store_string(JSON.stringify({"method":"AI vs AI; free classes, starter decks, deterministic seeds, victory XP only, fixed attribute allocation; flags are exploratory, not human win rates","seeds":SEEDS,"attempts":attempts,"errors":errors,"encounters":rows},"  "))
 file.close()
 print("CAMPAIGN_SUMMARY: "+JSON.stringify({"encounters":rows.size(),"attempts":attempts,"errors":errors}))
 quit(0 if errors==0 and attempts==Campaign.TOTAL*2*SEEDS.size() else 1)
