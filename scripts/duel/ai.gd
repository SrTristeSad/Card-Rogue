extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const MAX_DEPTH = 4
const MAX_NODES = 1600
const DuelEngine = preload("res://scripts/duel/engine.gd")
const STYLES = {
 "balanced":{"attack":1.0,"shield":1.0,"counter":1.0,"heal":1.0,"cancel":1.0,"energy":1.0,"drain_energy":1.0,"reserve":1.0},
 "aggressive":{"attack":1.22,"shield":0.85,"counter":1.05,"heal":0.85,"cancel":0.90,"energy":1.0,"drain_energy":0.95,"reserve":0.85},
 "defensive":{"attack":0.98,"shield":1.30,"counter":1.10,"heal":1.05,"cancel":1.12,"energy":1.05,"drain_energy":1.0,"reserve":1.08},
 "control":{"attack":1.0,"shield":1.02,"counter":0.90,"heal":1.0,"cancel":1.0,"energy":1.35,"drain_energy":1.40,"reserve":1.22},
 "trickster":{"attack":1.0,"shield":0.90,"counter":1.25,"heal":0.90,"cancel":1.25,"energy":1.0,"drain_energy":1.20,"reserve":1.10},
 "sustain":{"attack":1.0,"shield":1.12,"counter":1.0,"heal":1.40,"cancel":1.0,"energy":1.0,"drain_energy":0.95,"reserve":1.05},
 "counter":{"attack":1.03,"shield":1.0,"counter":1.35,"heal":0.90,"cancel":1.10,"energy":1.0,"drain_energy":1.0,"reserve":1.08}
}

# Avalia sequencias legais do proprio turno, sem consultar cartas ocultas.
static func choose(view: Dictionary,style: String = "balanced") -> int:
 return int(choose_plan(view,style).index)

static func choose_partner(view: Dictionary,index: int,style: String = "balanced") -> int:
 var plan: Dictionary = choose_plan(view,style)
 return int(plan.partner) if int(plan.index)==index else -1

static func choose_plan(view: Dictionary,style: String = "balanced") -> Dictionary:
 if int(view.winner)!=-1:
  return {"index":-1,"partner":-1}
 var own: Dictionary = view.own.duplicate(true)
 own["weights"] = STYLES.get(style,STYLES.balanced)
 var enemy: Dictionary = view.opponent.duplicate(true)
 enemy["completed_turns"] = maxi(0,int(view.round)-1+int(view.active==1))
 var lethal: Dictionary = lethal_plan(own,enemy)
 if int(lethal.index)>=0:
  lethal.reason = "lethal"
  lethal.nodes = 0
  return lethal
 var setup: Dictionary = support_lethal_plan(own,enemy)
 if int(setup.index)>=0:
  setup.reason = "support_lethal"
  setup.nodes = 0
  return setup
 # Cache e limite por decisao. Nao ha estado global nem acesso ao motor real.
 var context: Dictionary = {"nodes":0,"fusion_values":{}}
 var plan: Dictionary = search(own.hand.duplicate(),int(own.energy),bool(own.attacked),own.field.duplicate(true),own,enemy,0,context)
 plan.nodes = context.nodes
 plan.reason = "reserve" if int(plan.index)<0 else "tactical"
 return plan

static func candidate_partners(hand: Array,index: int,energy: int) -> Array:
 var options: Array = []
 if Catalog.is_fusion_activator(str(hand[index])):
  return options
 if Catalog.DATA[hand[index]].type!="combo":
  options.append(-1)
 var seen: Dictionary = {}
 for partner in Catalog.combo_partners(hand,index,energy):
  if partner<index and Catalog.can_fuse(str(hand[partner]),str(hand[index])):
   continue
  var id: String = str(hand[partner])
  if seen.has(id):
   continue
  seen[id] = true
  options.append(partner)
 return options

static func candidate_card(hand: Array,index: int,partner: int) -> Dictionary:
 return Catalog.DATA[hand[index]] if partner<0 else Catalog.fuse_cards(str(hand[index]),str(hand[partner]))

# Valida efeitos que o motor exige antes de executar a acao.
static func action_legal(card: Dictionary,own: Dictionary,enemy: Dictionary,hand_size: int) -> bool:
 if bool(own.get("action_used",false)) or int(card.cost)>int(own.energy):
  return false
 for item in Catalog.effect_list(card):
  match str(item.effect):
   "draw":
    if int(own.draw_count)<=0 or hand_size>DuelEngine.HAND_LIMIT:
     return false
   "cleanse":
    if own.statuses.is_empty():
     return false
   "dispel":
    if int(enemy.field_count)<=0:
     return false
   "sacrifice":
    if int(own.hp)<=int(item.hp_cost):
     return false
   "regen":
    if int(own.regen_ticks)>0:
     return false
 return true

static func remaining_hand(hand: Array,index: int,partner: int) -> Array:
 var remaining: Array = hand.duplicate()
 if partner>=0:
  remaining.remove_at(maxi(index,partner))
  remaining.remove_at(mini(index,partner))
  if Catalog.requires_fusion_seal(str(hand[index]),str(hand[partner])):
   remaining.erase(Catalog.fusion_activator_id(str(hand[index]),str(hand[partner])))
 else:
  remaining.remove_at(index)
 return remaining

# Simula apenas resultados publicos e deterministas. Uma compra reduz o
# monte conhecido, mas nunca inventa o ID da carta comprada.
static func simulate_action(card: Dictionary,own: Dictionary,enemy: Dictionary,remaining: Array) -> void:
 own.action_used = true
 own.energy = int(own.energy)-int(card.cost)
 own.hand = remaining
 var drawn: int = 0
 for item in Catalog.effect_list(card):
  match str(item.effect):
   "focus":
    own.focus = maxi(int(own.focus),int(item.value))
   "heal":
    own.hp = mini(int(own.max_hp),int(own.hp)+int(item.value)+int(own.bonuses.heal))
   "cleanse":
    for effect in Catalog.cleanse_order(own.statuses,int(item.value)):
     own.statuses.erase(effect)
   "energy":
    own.energy = mini(int(own.cap),int(own.energy)+int(item.value))
   "sacrifice":
    own.hp = int(own.hp)-int(item.hp_cost)
    own.energy = mini(int(own.cap),int(own.energy)+int(item.value))
   "regen":
    own.regen_ticks = int(item.ticks)
   "dispel":
    enemy.field_count = maxi(0,int(enemy.field_count)-int(item.value))
   "draw":
    var count: int = mini(int(own.draw_count),mini(int(item.value),maxi(0,DuelEngine.HAND_LIMIT-remaining.size()-drawn)))
    drawn += count
    own.draw_count = int(own.draw_count)-count

# Uma acao de suporte que torna possivel um ataque letal tem prioridade
# sobre heuristicas. A prova usa apenas as cartas ja conhecidas na mao.
static func support_lethal_plan(own: Dictionary,enemy: Dictionary) -> Dictionary:
 var best: Dictionary = {"index":-1,"partner":-1}
 if bool(own.attacked) or bool(own.action_used):
  return best
 var best_cost: float = INF
 var hand: Array = own.hand
 for i in range(hand.size()):
  for partner in candidate_partners(hand,i,int(own.energy)):
   var card: Dictionary = candidate_card(hand,i,int(partner))
   if card.type!="action" or not action_legal(card,own,enemy,hand.size()):
    continue
   var next_own: Dictionary = own.duplicate(true)
   var next_enemy: Dictionary = enemy.duplicate(true)
   simulate_action(card,next_own,next_enemy,remaining_hand(hand,i,int(partner)))
   var lethal: Dictionary = lethal_plan(next_own,next_enemy)
   if int(lethal.index)<0:
    continue
   var attack: Dictionary = candidate_card(next_own.hand,int(lethal.index),int(lethal.partner))
   # Conserva energia, vida e materiais quando ha mais de uma finalizacao.
   var cost: float = float(int(own.energy)-int(next_own.energy)+int(attack.cost))+float(int(own.hp)-int(next_own.hp))*0.3
   cost += 0.15*float(int(partner>=0)+int(int(lethal.partner)>=0))
   if cost<best_cost:
    best_cost = cost
    best = {"index":i,"partner":int(partner)}
 return best

static func search(hand: Array,energy: int,attacked: bool,field: Array,own: Dictionary,enemy: Dictionary,depth: int,context: Dictionary) -> Dictionary:
 var best: Dictionary = {"index":-1,"partner":-1,"score":reserve_value(energy,own,enemy)+future_fusion_value(hand,energy,own,context)}
 if depth>=MAX_DEPTH or int(context.nodes)>=MAX_NODES:
  return best
 context.nodes = int(context.nodes)+1
 var seen: Array[String] = []
 for i in range(hand.size()):
  var id: String = hand[i]
  if seen.has(id):
   continue
  seen.append(id)
  for partner in candidate_partners(hand,i,energy):
   var card: Dictionary = candidate_card(hand,i,int(partner))
   var cost: int = int(card.cost)
   if cost>energy:
    continue
   var reaction: bool = card.type=="reaction"
   var is_action: bool = card.type=="action"
   if (reaction and field.size()>=DuelEngine.REACTION_LIMIT) or (Catalog.is_offensive(card) and attacked) or (is_action and not action_legal(card,own,enemy,hand.size())):
    continue
   var remaining: Array = remaining_hand(hand,i,int(partner))
   var score: float = reaction_score(card,id,field,own,enemy) if reaction else (action_score(card,own,enemy,hand,attacked,3 if not str(card.get("activation","")).is_empty() else (2 if partner>=0 else 1)) if is_action else attack_score(card,own,enemy))
   # A fusao gasta uma segunda carta fisica. Nao e automaticamente melhor.
   if partner>=0:
    score -= 2.2 if not str(card.get("activation","")).is_empty() else 1.1
   if score<=0.0:
    continue
   var next_field: Array = field.duplicate()
   if reaction:
    next_field.append({"id":id,"material":str(hand[partner]) if partner>=0 else "","remaining":card.duration})
   var next_own: Dictionary = own.duplicate(true)
   var next_enemy: Dictionary = enemy.duplicate(true)
   next_own.hand = remaining
   next_own.energy = energy-cost
   if is_action:
    next_own.energy = energy
    simulate_action(card,next_own,next_enemy,remaining)
   elif Catalog.is_offensive(card):
    if int(enemy.field_count)==0:
     var dealt: int = mini(int(enemy.hp),guaranteed_damage(card,own,enemy))
     if dealt>=int(enemy.hp):
      var terminal: float = 1000.0-float(cost)-float(int(partner>=0))*0.15
      if terminal>float(best.score):
       best = {"index":i,"partner":int(partner),"score":terminal}
      continue
     next_enemy.hp = int(enemy.hp)-dealt
     if dealt>0:
      next_own.energy = mini(int(own.cap),int(next_own.energy)+int(card.get("energy_on_hit",0)))
      next_own.hp = mini(int(own.max_hp),int(own.hp)+floori(float(dealt)*float(card.get("lifesteal",0))/100.0))
    # Com armadilhas ocultas, dano, cura e recarga nao sao garantidos.
    next_own.focus = 0
    next_own.attacked = true
   var follow: Dictionary = search(remaining,int(next_own.energy),attacked or Catalog.is_offensive(card),next_field,next_own,next_enemy,depth+1,context)
   var total: float = score+float(follow.score)*0.90
   if total>float(best.score)+0.001:
    best = {"index":i,"partner":int(partner),"score":total}
 return best

static func reserve_value(energy: int,own: Dictionary,enemy: Dictionary) -> float:
 # Energia acima do limite menos a recuperacao seria desperdicada.
 var usable: int = mini(energy,maxi(0,int(own.cap)-DuelEngine.ENERGY_GAIN))
 var impending: int = 0
 for item in own.get("statuses",{}).values():
  impending += int(item.get("damage",0))
 var effective_hp: int = int(own.hp)-impending
 return float(usable)*(1.6 if effective_hp>20 else 0.8)*weight(own,"reserve")

# Pequeno valor de conservar um par real para a proxima rodada; nao supoe
# uma compra futura especifica. Limitado para nao trocar sobrevivencia por combo.
static func future_fusion_value(hand: Array,energy: int,own: Dictionary,context: Dictionary) -> float:
 if hand.size()<2 or int(own.hp)<=20:
  return 0.0
 var next_energy: int = mini(int(own.cap),energy+DuelEngine.ENERGY_GAIN)
 var sorted: Array = hand.duplicate()
 sorted.sort()
 var key: String = ",".join(sorted)+"|"+str(next_energy)
 var cache: Dictionary = context.fusion_values
 if cache.has(key):
  return float(cache[key])*weight(own,"reserve")
 var value: float = 0.0
 for recipe in Catalog.deck_fusions(hand):
  var card: Dictionary = recipe.card
  if int(card.cost)>next_energy:
   continue
  var mandatory: bool = Catalog.DATA[recipe.first].type=="combo" or Catalog.DATA[recipe.second].type=="combo"
  var benefit: float = 2.0 if mandatory else 0.8
  if Catalog.is_offensive(card):
   benefit += minf(0.8,float(card.hits[0])*0.025)
  value = maxf(value,benefit)
 if hand.size()>=DuelEngine.HAND_LIMIT:
  value *= 0.55
 cache[key] = value
 return value*weight(own,"reserve")

# Dano minimo com campo adversario vazio, sem critico.
static func guaranteed_damage(card: Dictionary,own: Dictionary,enemy: Dictionary) -> int:
 var amount: int = 0
 for hit in card.hits:
  amount += int(hit)
 var bonus: Dictionary = own.get("bonuses",{})
 amount += int(bonus.get("magic" if card.school=="magic" else "physical",0))+int(own.get("focus",0))
 if card.type=="combo":
  amount += int(bonus.get("combo",0))
 if int(enemy.hp)*3<=int(enemy.max_hp):
  amount += int(card.get("execute_bonus",0))
 if not enemy.get("statuses",{}).is_empty():
  amount += int(card.get("status_bonus",0))
 return amount

static func attack_score(card: Dictionary, own: Dictionary, enemy: Dictionary) -> float:
 var bonus: Dictionary = own.get("bonuses",{})
 var damage: float = 0.0
 for hit in card.hits:
  damage += float(hit)
 damage += float(bonus.get("magic" if card.school=="magic" else "physical",0))+float(own.get("focus",0))
 if card.type=="combo":
  damage += float(bonus.get("combo",0))
 damage += float(card.hits[0])*0.5*float(bonus.get("critical",0))/100.0
 if int(enemy.hp)*3<=int(enemy.max_hp):
  damage += float(card.get("execute_bonus",0))
 if not enemy.get("statuses",{}).is_empty():
  damage += float(card.get("status_bonus",0))
 var hidden: int = int(enemy.field_count)
 # Estimativa conservadora: nenhuma identidade de armadilha e consultada.
 var risk: float = float(hidden)*(2.5+float(card.level)*0.9)
 if card.type=="combo":
  risk += float(hidden)*1.5
 risk = maxf(0.0,risk-minf(float(card.get("pierce",0)),float(hidden)*2.0))
 var expected: float = maxf(0.0,damage-risk)
 var score: float = minf(expected,float(enemy.hp))*0.9*weight(own,"attack")
 if expected>0.0:
  for effect in Catalog.attack_statuses(card):
   var previous: Dictionary = enemy.get("statuses",{}).get(effect.id,{})
   var old_damage: int = int(previous.get("damage",0))*int(previous.get("remaining",0))
   var future_damage: int = maxi(int(effect.damage),int(previous.get("damage",0)))*maxi(int(effect.ticks),int(previous.get("remaining",0)))
   score += float(future_damage-old_damage)*0.48/(1.0+float(hidden)*0.35)
 var heal: float = minf(float(own.max_hp)-float(own.hp),minf(expected,float(enemy.hp))*float(card.get("lifesteal",0))/100.0)
 score += heal*0.85*weight(own,"heal")
 if expected>0.0:
  # Recarga garantida ja entra na simulacao de recursos; com armadilhas,
  # usa apenas uma estimativa pequena.
  score += float(card.get("energy_on_hit",0))*(0.35 if hidden==0 else 0.7)
  score += float(mini(hidden,int(card.get("rupture",0))))*2.0
 if damage>=float(enemy.hp):
  score += 22.0/(1.0+float(hidden)*1.8)
 if hidden>0 and int(own.hp)<=hidden*9:
  score -= 4.0*hidden
 if hidden>0 and int(card.level)==1:
  score += 2.0
 return score

# A probabilidade de ativacao depende dos ataques publicamente observados
# e da duracao real da reacao. A priori evita assumir certeza de ataque.
static func reaction_exposure(card: Dictionary,own: Dictionary,enemy: Dictionary) -> float:
 if int(enemy.get("hand_count",1))==0 and int(enemy.get("draw_count",1))==0:
  return 0.0
 var history: Dictionary = enemy.get("attack_history",{})
 var observed: int = int(history.get("total",0))
 var turns: int = maxi(observed,int(enemy.get("completed_turns",observed)))
 var cadence: float = (float(observed)+4.0)/(float(turns)+5.0)
 if int(enemy.get("hand_count",1))==0:
  cadence *= 0.5
 var likely: float = 1.0
 match card.trigger:
  "heavy": likely = (float(history.get("heavy",0))+2.0)/(float(observed)+4.0)
  "light": likely = (float(observed-int(history.get("heavy",0)))+2.0)/(float(observed)+4.0)
  "physical": likely = (float(observed-int(history.get("magic",0)))+2.0)/(float(observed)+4.0)
  "magic": likely = (float(history.get("magic",0))+2.0)/(float(observed)+4.0)
  "combo": likely = (float(history.get("combo",0))+1.0)/(float(observed)+4.0)
  "low_hp":
   likely = 0.95 if int(own.hp)*3<=int(own.max_hp) else (0.30 if int(own.hp)*2<=int(own.max_hp) else 0.08)
 var duration: int = int(card.duration)
 if card.effect=="cancel" and not card.has("fusion_effects"):
  duration += int(own.get("bonuses",{}).get("dodge_duration",0))
 var horizon: int = 3 if duration==0 else maxi(1,duration)
 var chance: float = clampf(cadence*likely,0.0,1.0)
 return 1.0-pow(1.0-chance,float(horizon))

static func reaction_score(card: Dictionary,id: String,field: Array,own: Dictionary,enemy: Dictionary) -> float:
 var total: float = 0.0
 if card.has("fusion_effects"):
  for item in card.fusion_effects:
   var single: Dictionary = card.duplicate()
   single.erase("fusion_effects")
   single.effect = item.effect
   single.value = item.value
   total += reaction_effect_score(single,id,field,own,enemy)
  total *= 0.93
 else:
  total = reaction_effect_score(card,id,field,own,enemy)
 # Dois efeitos continuam ocupando apenas um espaco. Nao penalizar duas vezes.
 if field.size()==DuelEngine.REACTION_LIMIT-1:
  total -= 2.0
 return total

static func reaction_effect_score(card: Dictionary,id: String,field: Array,own: Dictionary,enemy: Dictionary) -> float:
 var bonus: Dictionary = own.get("bonuses",{})
 var hp: float = float(own.hp)
 var exposure: float = reaction_exposure(card,own,enemy)
 var value: float = float(card.value)
 var urgency: float = 1.4 if hp<=20 else 1.0
 match card.effect:
  "shield": value = minf(18.0,value+float(bonus.get("shield",0)))*urgency
  "counter": value = minf(float(enemy.hp),value+float(bonus.get("counter",0)))
  "heal": value = minf(value+float(bonus.get("heal",0)),float(own.max_hp)-hp)*urgency
  "energy": value = minf(value,maxf(0.0,float(own.cap)-float(own.energy)+float(card.cost)))*2.4
  "drain_energy": value = minf(value,maxf(0.0,float(enemy.energy)+3.0-2.0))*2.6
  "cancel": value = 17.0*urgency
  "weaken": value = minf(20.0,value)*urgency
 var score: float = value*exposure*0.85*weight(own,str(card.effect))
 for entry in field:
  var prepared: Dictionary = Catalog.field_card(entry)
  if entry.id==id and str(entry.get("material",""))==str(card.get("fusion_material","")):
   score *= 0.30
   continue
  if not triggers_overlap(str(prepared.trigger),str(card.trigger)):
   continue
  # Tambem reconhece o segundo efeito de uma armadilha fundida.
  var overlap: float = 1.0
  for item in Catalog.effect_list(prepared):
   if item.effect==card.effect:
    overlap = minf(overlap,0.65)
   elif item.effect=="cancel" and prepared.trigger==card.trigger:
    overlap = minf(overlap,0.50)
  score *= overlap
 return score

static func triggers_overlap(first: String,second: String) -> bool:
 if (first=="physical" and second=="magic") or (first=="magic" and second=="physical"):
  return false
 if (first=="heavy" and second=="light") or (first=="light" and second=="heavy"):
  return false
 return true

static func weight(own: Dictionary,key: String) -> float:
 var weights: Dictionary = own.get("weights",STYLES.balanced)
 return float(weights.get(key,1.0))

# Finalizacao garantida usa apenas HP publico e ausencia de reacoes.
# Nao depende de critico, nem consulta a mao/monte adversario.
static func guaranteed_lethal(own: Dictionary,enemy: Dictionary) -> int:
 return int(lethal_plan(own,enemy).index)

static func lethal_plan(own: Dictionary,enemy: Dictionary) -> Dictionary:
 var best: Dictionary = {"index":-1,"partner":-1}
 if own.attacked or int(enemy.field_count)>0:
  return best
 var cheapest: int = 999
 for i in range(own.hand.size()):
  for partner in candidate_partners(own.hand,i,int(own.energy)):
   var card: Dictionary = candidate_card(own.hand,i,int(partner))
   var cost: int = int(card.cost)
   if not Catalog.is_offensive(card) or cost>int(own.energy) or cost>=cheapest:
    continue
   if guaranteed_damage(card,own,enemy)>=int(enemy.hp):
    best = {"index":i,"partner":int(partner)}
    cheapest = cost
 return best

static func action_score(card: Dictionary,own: Dictionary,enemy: Dictionary,hand: Array,attacked: bool,consumed: int = 1) -> float:
 if card.has("fusion_effects"):
  var total: float = 0.0
  for item in card.fusion_effects:
   if item.effect=="draw" and int(own.draw_count)<=0:
    return 0.0
   var single: Dictionary = item.duplicate()
   single.cost = card.cost
   total += action_score(single,own,enemy,hand,attacked,consumed)
  return total*0.95
 match card.effect:
  "heal": return minf(float(own.max_hp)-float(own.hp),float(card.value)+float(own.bonuses.heal))*weight(own,"heal")
  "draw": return float(mini(int(own.draw_count),mini(int(card.value),maxi(0,DuelEngine.HAND_LIMIT-hand.size()+consumed))))*3.1
  "focus": return float(maxi(0,int(card.value)-int(own.get("focus",0))))*0.85 if not attacked else 0.0
  "energy": return 1.4*float(mini(int(card.value),int(own.cap)-int(own.energy)+int(card.cost)))
  "sacrifice":
   if int(own.hp)<=int(card.hp_cost)+8:
    return 0.0
   return maxf(0.0,float(mini(int(card.value),int(own.cap)-int(own.energy)+int(card.cost)))*3.0-float(card.hp_cost)*0.6)
  "regen":
   if int(own.get("regen_ticks",0))>0:
    return 0.0
   return minf(float(own.max_hp)-float(own.hp),float(card.value)*float(card.ticks))*0.75
  "dispel": return float(mini(int(enemy.field_count),int(card.value)))*6.0
  "cleanse":
   var saved: float = 0.0
   for effect in Catalog.cleanse_order(own.statuses,int(card.value)):
    saved += float(own.statuses[effect].damage)*float(own.statuses[effect].remaining)
   return saved*0.95*weight(own,"heal")
 return 0.0
