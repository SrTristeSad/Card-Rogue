extends RefCounted
const Champions = preload("res://scripts/duel/champions.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const History = preload("res://scripts/duel/duel_history.gd")

# Recibo temporario calculado exclusivamente a partir de perfis confirmados.
# Nao concede premios, nao chama o gravador e nao altera a versao do save.
static func receipt(before: Dictionary,after: Dictionary,slot: int,awards: Array = []) -> Dictionary:
 if slot<0 or slot>=2 or before.slots[slot].is_empty() or after.slots[slot].is_empty() or before.slots[slot].id!=after.slots[slot].id:
  return {}
 var old_entry: Dictionary = before.slots[slot]
 var new_entry: Dictionary = after.slots[slot]
 var old_xp: int = int(old_entry.xp)
 var new_xp: int = int(new_entry.xp)
 var cards: Array = []
 for id in after.collection:
  var gained: int = int(after.collection[id])-int(before.collection.get(id,0))
  if gained>0 and Catalog.DATA.has(id):
   cards.append({"id":str(id),"count":gained,"name":str(Catalog.DATA[id].name)})
 var unlocked: Array[String] = []
 for id in after.unlocked:
  if not before.unlocked.has(id):
   unlocked.append(str(Champions.CLASS_NAMES.get(id,id)))
 var challenges: Array = []
 for id in after.challenges:
  if not before.challenges.has(id):
   challenges.append(id)
 return {"xp":maxi(0,new_xp-old_xp),"gold":maxi(0,int(after.gold)-int(before.gold)),"xp_before":old_xp,"xp_after":new_xp,"level_before":Champions.level_for(old_xp),"level_after":Champions.level_for(new_xp),"points":Champions.available(new_entry),"gold_after":int(after.gold),"cards":cards,"unlocked":unlocked,"challenges":challenges,"campaign_before":int(before.campaign_step),"campaign_after":int(after.campaign_step),"awards":awards.duplicate()}

static func level_progress(xp: int) -> Dictionary:
 var level: int = Champions.level_for(xp)
 if level>=Champions.MAX_LEVEL:
  return {"level":level,"current":1,"needed":1,"remaining":0,"maxed":true}
 var bottom: int = Champions.threshold(level)
 var top: int = Champions.threshold(level+1)
 return {"level":level,"current":clampi(xp-bottom,0,top-bottom),"needed":top-bottom,"remaining":maxi(0,top-xp),"maxed":false}

# Somente valores observados. Nao fornece IDs de cartas ocultas ou
# pontuacao subjetiva. A perda total inclui fadiga e sacrificio.
static func fighter(state: Dictionary,stats: Dictionary) -> Dictionary:
 var max_hp: int = maxi(1,int(state.max_hp))
 var hp: int = clampi(int(state.hp),0,max_hp)
 return {"hp":hp,"max_hp":max_hp,"energy":int(state.energy),"loss":History.hp_lost(stats),"direct_damage":int(stats.damage),"status_damage":int(stats.status_damage),"other_loss":int(stats.fatigue)+int(stats.sacrifice),"fatigue":int(stats.fatigue),"sacrifice":int(stats.sacrifice),"blocked":int(stats.blocked),"healed":int(stats.healed),"attacks":int(stats.attacks),"actions":int(stats.actions),"prepared":int(stats.prepared),"revealed":int(stats.revealed),"fusions":int(stats.fusions)}

static func summary(view: Dictionary,history: Dictionary,training: bool,saved: bool,confirmed: Dictionary) -> Dictionary:
 var winner: int = int(view.winner)
 if winner not in [0,1]:
  return {}
 return {"winner":winner,"rounds":int(view.round),"fighters":[fighter(view.own,history.totals[0]),fighter(view.opponent,history.totals[1])],"reward_state":"training" if training else ("confirmed" if saved and not confirmed.is_empty() else "pending"),"receipt":confirmed.duplicate(true) if saved and not training else {}}

# Dicas opcionais, baseadas em valores observados, sem afirmar a causa da derrota.
# Limiar experimental de 8 HP; prioriza os dois maiores valores, sem dados ocultos.
const REVIEW_MIN_HP = 8
static func tactical_review(report: Dictionary) -> Array:
 if int(report.get("winner",-1))!=1 or not report.has("fighters") or report.fighters.size()!=2:
  return []
 var own: Dictionary = report.fighters[0]
 var enemy: Dictionary = report.fighters[1]
 var candidates: Array = [
  {"id":"blocked","amount":int(enemy.blocked),"label":"O adversário bloqueou %d de dano. Considere perfuração ou desarme de reações preparadas." % int(enemy.blocked)},
  {"id":"healed","amount":int(enemy.healed),"label":"O adversário recuperou %d HP. Concentre dano e, se houver reações de cura preparadas, experimente desarmá-las." % int(enemy.healed)},
  {"id":"status","amount":int(own.status_damage),"label":"Você perdeu %d HP por efeitos persistentes. Considere cartas de purificação." % int(own.status_damage)},
  {"id":"fatigue","amount":int(own.get("fatigue",0)),"label":"Você perdeu %d HP por fadiga. Evite compras desnecessárias quando o monte estiver acabando." % int(own.get("fatigue",0))}
 ]
 var tips: Array = []
 for i in range(2):
  var best: int = -1
  var best_amount: int = REVIEW_MIN_HP-1
  for j in range(candidates.size()):
   if int(candidates[j].amount)>best_amount:
    best_amount = int(candidates[j].amount)
    best = j
  if best<0:
   break
  tips.append(candidates[best])
  candidates.remove_at(best)
 return tips
