extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const MAX_DEPTH = 4

# Avalia sequencias legais do proprio turno, sem consultar cartas ocultas.
static func choose(view: Dictionary) -> int:
 if int(view.winner)!=-1:
  return -1
 var own: Dictionary = view.own
 var opponent: Dictionary = view.opponent
 var plan: Dictionary = search(own.hand.duplicate(),int(own.energy),bool(own.attacked),own.field.duplicate(true),own,opponent,0)
 return int(plan.index)

static func search(hand: Array, energy: int, attacked: bool, field: Array, own: Dictionary, enemy: Dictionary, depth: int) -> Dictionary:
 var best: Dictionary = {"index":-1,"score":reserve_value(energy,own,enemy)}
 if depth>=MAX_DEPTH:
  return best
 var seen: Array[String] = []
 for i in range(hand.size()):
  var id: String = hand[i]
  if seen.has(id):
   continue
  seen.append(id)
  var card: Dictionary = Catalog.DATA[id]
  var cost: int = int(card.cost)
  if cost>energy:
   continue
  var reaction: bool = card.type=="reaction"
  if (reaction and field.size()>=3) or (not reaction and attacked):
   continue
  var score: float = reaction_score(card,id,field,own,enemy) if reaction else attack_score(card,own,enemy)
  if score<=0.0:
   continue
  var remaining: Array = hand.duplicate()
  remaining.remove_at(i)
  var next_field: Array = field.duplicate()
  if reaction:
   next_field.append({"id":id,"remaining":card.duration})
  var follow: Dictionary = search(remaining,energy-cost,attacked or not reaction,next_field,own,enemy,depth+1)
  var total: float = score+float(follow.score)*0.90
  if total>float(best.score)+0.001:
   best = {"index":i,"score":total}
 return best

static func reserve_value(energy: int, own: Dictionary, enemy: Dictionary) -> float:
 # Valor de poupar recursos ate a proxima recuperacao.
 var usable: int = mini(energy,maxi(0,int(own.cap)-3))
 return float(usable)*(1.6 if int(own.hp)>20 else 0.8)

static func attack_score(card: Dictionary, own: Dictionary, enemy: Dictionary) -> float:
 var bonus: Dictionary = own.get("bonuses",{})
 var damage: float = 0.0
 for hit in card.hits:
  damage += float(hit)
 damage += float(bonus.get("magic" if card.school=="magic" else "physical",0))
 if card.type=="combo":
  damage += float(bonus.get("combo",0))
 damage += float(card.hits[0])*0.5*float(bonus.get("critical",0))/100.0
 var hidden: int = int(enemy.field_count)
 # Estimativa conservadora: nenhuma identidade de armadilha e consultada.
 var risk: float = float(hidden)*(2.5+float(card.level)*0.9)
 if card.type=="combo":
  risk += float(hidden)*1.5
 risk = maxf(0.0,risk-minf(float(card.get("pierce",0)),float(hidden)*2.0))
 var expected: float = maxf(0.0,damage-risk)
 var score: float = minf(expected,float(enemy.hp))*0.9
 var heal: float = minf(float(own.max_hp)-float(own.hp),minf(expected,float(enemy.hp))*float(card.get("lifesteal",0))/100.0)
 score += heal*0.85
 if damage>=float(enemy.hp):
  score += 22.0/(1.0+float(hidden)*1.8)
 if hidden>0 and int(own.hp)<=hidden*9:
  score -= 4.0*hidden
 if hidden>0 and int(card.level)==1:
  score += 2.0
 return score

static func reaction_score(card: Dictionary,id: String,field: Array,own: Dictionary,enemy: Dictionary) -> float:
 var bonus: Dictionary = own.get("bonuses",{})
 var hp: float = float(own.hp)
 var history: Dictionary = enemy.get("attack_history",{})
 var observed: float = float(history.get("total",0))
 var likely: float = 1.0
 match card.trigger:
  "heavy": likely = (float(history.get("heavy",0))+2.0)/(observed+4.0)
  "light": likely = (observed-float(history.get("heavy",0))+2.0)/(observed+4.0)
  "physical": likely = (observed-float(history.get("magic",0))+2.0)/(observed+4.0)
  "magic": likely = (float(history.get("magic",0))+2.0)/(observed+4.0)
  "combo": likely = (float(history.get("combo",0))+1.0)/(observed+4.0)
  "low_hp": likely = 0.95 if hp*3<=float(own.max_hp) else (0.30 if hp*2<=float(own.max_hp) else 0.08)
 var duration: int = int(card.duration)
 if card.effect=="cancel":
  duration += int(bonus.get("dodge_duration",0))
 var exposure: float = minf(0.95,likely*(1.0+0.2*maxi(0,duration-1))) if likely<1.0 else 1.0
 var value: float = float(card.value)
 var urgency: float = 1.4 if hp<=20 else 1.0
 match card.effect:
  "shield": value = minf(18.0,value+float(bonus.get("shield",0)))*urgency
  "counter": value = minf(float(enemy.hp),value+float(bonus.get("counter",0)))
  "heal": value = minf(value+float(bonus.get("heal",0)),float(own.max_hp)-hp)*urgency
  "energy": value = minf(value,maxf(0.0,float(own.cap)-float(own.energy)+float(card.cost)))*2.4
  "drain_energy": value = minf(value,maxf(0.0,float(enemy.energy)+3.0-2.0))*2.6
  "cancel": value = 17.0*urgency
 var score: float = value*exposure*0.85
 for entry in field:
  var prepared: Dictionary = Catalog.DATA[entry.id]
  if entry.id==id:
   score *= 0.30
  elif prepared.effect==card.effect:
   score *= 0.65
  elif prepared.effect=="cancel" and prepared.trigger==card.trigger:
   score *= 0.50
 if field.size()==2:
  score -= 2.0
 if int(enemy.energy)<1:
  score *= 0.7
 return score
