extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const Champions = preload("res://scripts/duel/champions.gd")
const INITIAL_HAND = 5
const HAND_LIMIT = 7
const REACTION_LIMIT = 3
const ENERGY_GAIN = 3
const ENERGY_LIMIT = 9
var sides: Array[Dictionary] = []
var active: int = 0
var round_number: int = 1
var winner: int = -1
var events: Array[Dictionary] = []
var rng = RandomNumberGenerator.new()
var enemy_power: Dictionary = {}
var enemy_power_used: bool = false

func setup(first_deck: Array, second_deck: Array, seed_value: int, first_hp: int = 72, second_hp: int = 72, first_attrs: Dictionary = {}, second_attrs: Dictionary = {}, power: Dictionary = {}) -> bool:
 if first_hp<=0 or second_hp<=0:
  return false
 for deck in [first_deck,second_deck]:
  if deck.size()<INITIAL_HAND:
   return false
  for id in deck:
   if not Catalog.DATA.has(id):
    return false
 enemy_power = power.duplicate(true)
 enemy_power_used = false
 rng.seed = seed_value
 sides.clear()
 events.clear()
 active = 0
 round_number = 1
 winner = -1
 sides.append(make_side(first_deck,first_hp,first_attrs))
 sides.append(make_side(second_deck,second_hp,second_attrs))
 for i in range(2):
  for j in range(INITIAL_HAND):
   draw(i)
 sides[0].started = true
 return true

func make_side(deck: Array, life: int, attrs: Dictionary = {}) -> Dictionary:
 var bonuses: Dictionary = Champions.bonuses(attrs)
 life += int(bonuses.hp)
 var pile: Array = deck.duplicate()
 for i in range(pile.size()-1,0,-1):
  var j: int = rng.randi_range(0,i)
  var temp = pile[i]
  pile[i] = pile[j]
  pile[j] = temp
 return {"hp":life,"max_hp":life,"energy":ENERGY_GAIN,"cap":ENERGY_LIMIT+int(bonuses.capacity),"bonuses":bonuses,"damage_dealt":0,"attack_history":{"total":0,"heavy":0,"magic":0,"combo":0},"attacked":false,"action_used":false,"focus":0,"statuses":{},"regen_value":0,"regen_ticks":0,"started":false,"hand":[],"draw":pile,"discard":[],"field":[],"fatigue":0}

func draw(side: int) -> void:
 var s: Dictionary = sides[side]
 if s.draw.is_empty():
  s.fatigue += 1
  var dealt: int = damage(side,2*int(s.fatigue))
  events.append({"type":"fatigue","side":side,"amount":dealt,"hp_after":s.hp})
 elif s.hand.size()>=HAND_LIMIT:
  s.discard.append(s.draw.pop_back())
  events.append({"type":"overflow","side":side})
 else:
  s.hand.append(s.draw.pop_back())

func damage(side: int, amount: int) -> int:
 var s: Dictionary = sides[side]
 var actual: int = mini(int(s.hp),maxi(0,amount))
 s.hp -= actual
 if s.hp<=0:
  winner = 1-side
 return actual

func hand_reason(side: int,index: int) -> String:
 if sides.size()!=2 or winner!=-1:
  return "Duelo encerrado ou nao iniciado"
 if side!=active:
  return "Aguarde seu turno"
 if index<0 or index>=sides[side].hand.size():
  return "Carta inexistente"
 return ""

func card_reason(side: int,card: Dictionary) -> String:
 if card.get("fusion_activator",false):
  return "Ative esta carta de fusão com seus dois materiais específicos"
 var s: Dictionary = sides[side]
 if int(card.cost)>int(s.energy):
  return "Energia insuficiente"
 if card.type=="reaction" and s.field.size()>=REACTION_LIMIT:
  return "Tres espacos de reacao ocupados"
 if card.type=="action" and s.action_used:
  return "Acao deste turno ja utilizada"
 if card.type=="action":
  for item in Catalog.effect_list(card):
   if item.effect=="draw" and (s.draw.is_empty() or s.hand.size()>HAND_LIMIT):
    return "Sem cartas para comprar"
   if item.effect=="cleanse" and s.statuses.is_empty():
    return "Nenhum efeito negativo ativo"
   if item.effect=="dispel" and sides[1-side].field.is_empty():
    return "Nenhuma reacao inimiga preparada"
   if item.effect=="sacrifice" and int(s.hp)<=int(item.hp_cost):
    return "HP insuficiente para sacrificio"
   if item.effect=="regen" and int(s.regen_ticks)>0:
    return "Regeneracao ja ativa"
 if Catalog.is_offensive(card) and s.attacked:
  return "Ataque deste turno ja utilizado"
 return ""

func invalid_reason(side: int,index: int) -> String:
 var why: String = hand_reason(side,index)
 if not why.is_empty():
  return why
 var card: Dictionary = Catalog.DATA[sides[side].hand[index]]
 why = card_reason(side,card)
 if not why.is_empty():
  return why
 if card.type=="combo":
  if Catalog.combo_partners(sides[side].hand,index).is_empty():
   return "Nenhum material compativel na mao"
  if fusion_partners(side,index).is_empty():
   return "Energia insuficiente para as duas cartas"
 return ""

func fusion_reason(side: int,index: int,partner: int,activation: int = -1) -> String:
 var why: String = hand_reason(side,index)
 if not why.is_empty():
  return why
 var state: Dictionary = sides[side]
 if partner<0 or partner>=state.hand.size() or partner==index or not Catalog.can_fuse(str(state.hand[index]),str(state.hand[partner])):
  return "Selecione outra carta compatível da mão"
 if Catalog.requires_fusion_seal(str(state.hand[index]),str(state.hand[partner])):
  if Catalog.activation_index(state.hand,index,partner,activation)<0:
   return "Carta iniciadora obrigatória: "+str(Catalog.DATA[Catalog.fusion_activator_id(str(state.hand[index]),str(state.hand[partner]))].name)
 elif activation!=-1:
  return "Esta abertura já inicia o combo"
 var result: Dictionary = fusion_card(side,index,partner)
 return card_reason(side,result)

func fusion_partners(side: int,index: int) -> Array:
 var available: Array = []
 if not hand_reason(side,index).is_empty():
  return available
 for partner in Catalog.combo_partners(sides[side].hand,index):
  if fusion_reason(side,index,int(partner)).is_empty():
   available.append(partner)
 return available

func fusion_card(side: int,index: int,partner: int) -> Dictionary:
 var state: Dictionary = sides[side]
 if index<0 or index>=state.hand.size() or partner<0 or partner>=state.hand.size() or index==partner:
  return {}
 var result: Dictionary = Catalog.fuse_cards(str(state.hand[index]),str(state.hand[partner]))
 return apply_bonuses(side,result) if not result.is_empty() else {}

func play(side: int,index: int,partner: int = -1,activation: int = -1) -> bool:
 if not hand_reason(side,index).is_empty():
  return false
 var s: Dictionary = sides[side]
 var id: String = s.hand[index]
 var material: String = ""
 var card: Dictionary = effective_card(side,id)
 if partner!=-1 or card.type=="combo":
  if not fusion_reason(side,index,partner,activation).is_empty():
   return false
  material = str(s.hand[partner])
  card = fusion_card(side,index,partner)
  var consumed: Array[int] = [index,partner]
  if Catalog.requires_fusion_seal(id,material):
   consumed.append(Catalog.activation_index(s.hand,index,partner,activation))
   # O iniciador e consumido de imediato; materiais de armadilhas ficam ocultos no campo.
   s.discard.append(str(card.activation))
  consumed.sort()
  consumed.reverse()
  for position in consumed:
   s.hand.remove_at(position)
 else:
  if activation!=-1 or not invalid_reason(side,index).is_empty():
   return false
  s.hand.remove_at(index)
 s.energy -= int(card.cost)
 if card.type=="reaction":
  var entry: Dictionary = {"id":id,"remaining":int(card.duration)}
  if not material.is_empty():
   entry.material = material
  s.field.append(entry)
  events.append({"type":"prepared","side":side,"energy_after":s.energy})
 elif card.type=="action":
  s.action_used = true
  s.discard.append(id)
  if not material.is_empty():
   s.discard.append(material)
  events.append({"type":"action","side":side,"id":id,"material":material,"name":card.name,"energy_after":s.energy})
  for item in Catalog.effect_list(card):
   resolve_action(side,item)
 else:
  s.attacked = true
  s.attack_history.total += 1
  if int(card.level)>=2:
   s.attack_history.heavy += 1
  if card.school=="magic":
   s.attack_history.magic += 1
  if card.type=="combo":
   s.attack_history.combo += 1
  s.discard.append(id)
  if not material.is_empty():
   s.discard.append(material)
  s.focus = 0
  card["id"] = id
  events.append({"type":"attack","side":side,"id":id,"material":material,"name":card.name,"school":card.school,"cost":int(card.cost),"energy_after":s.energy})
  resolve_attack(side,card)
 return true

func resolve_action(side: int,card: Dictionary) -> void:
 var s: Dictionary = sides[side]
 match card.effect:
  "heal":
   var recovered: int = mini(int(s.max_hp)-int(s.hp),int(card.value))
   s.hp += recovered
   events.append({"type":"heal","side":side,"amount":recovered,"hp_after":s.hp})
  "draw":
   var amount: int = mini(int(card.value),mini(s.draw.size(),HAND_LIMIT-s.hand.size()))
   for i in range(amount):
    draw(side)
   events.append({"type":"action_draw","side":side,"amount":amount})
  "focus":
   s.focus = maxi(int(s.focus),int(card.value))
  "energy":
   change_energy(side,int(card.value))
  "cleanse":
   var removed: Array = Catalog.cleanse_order(s.statuses,int(card.value))
   for effect in removed:
    s.statuses.erase(effect)
   events.append({"type":"cleanse","side":side,"removed":removed})
  "sacrifice":
   s.hp -= int(card.hp_cost)
   events.append({"type":"sacrifice","side":side,"amount":int(card.hp_cost),"hp_after":s.hp})
   change_energy(side,int(card.value))
  "regen":
   s.regen_value = int(card.value)
   s.regen_ticks = int(card.ticks)
   events.append({"type":"regen_start","side":side,"amount":s.regen_value,"remaining":s.regen_ticks})
  "dispel":
   var opponent: Dictionary = sides[1-side]
   var count: int = mini(int(card.value),opponent.field.size())
   for i in range(count):
    var removed: Dictionary = opponent.field.pop_front()
    discard_field(opponent,removed)
    events.append({"type":"dispel","side":1-side,"id":removed.id,"material":removed.get("material","")})

func discard_field(state: Dictionary,entry: Dictionary) -> void:
 state.discard.append(entry.id)
 if not str(entry.get("material","")).is_empty():
  state.discard.append(entry.material)

func matches_reaction(reaction: Dictionary, attack: Dictionary, defender: int) -> bool:
 match reaction.trigger:
  "attack": return true
  "heavy": return int(attack.level)>=2
  "light": return int(attack.level)==1
  "physical": return attack.school=="physical"
  "magic": return attack.school=="magic"
  "combo": return attack.type=="combo"
  "low_hp": return int(sides[defender].hp)*3<=int(sides[defender].max_hp)
 return false

func resolve_attack(attacker: int, card: Dictionary) -> bool:
 var defender: int = 1-attacker
 var target: Dictionary = sides[defender]
 var protection: int = 0
 var reduction: int = 0
 var cancelled: bool = false
 # Ordem previsivel: primeira carta preparada, primeira a reagir.
 var index: int = 0
 while index<target.field.size() and winner==-1 and not cancelled:
  var entry: Dictionary = target.field[index]
  var reaction: Dictionary = apply_bonuses(defender,Catalog.field_card(entry))
  if not matches_reaction(reaction,card,defender):
   index += 1
   continue
  target.field.remove_at(index)
  discard_field(target,entry)
  var first: bool = true
  for item in Catalog.effect_list(reaction):
   if winner!=-1:
    break
   events.append({"type":"reaction","side":defender,"id":entry.id,"material":entry.get("material",""),"name":reaction.name,"first":first,"effect":item.effect,"value":item.value})
   first = false
   match item.effect:
    "shield": protection += int(item.value)
    "weaken": reduction += int(item.value)
    "counter":
     var dealt: int = damage(attacker,int(item.value))
     target.damage_dealt += dealt
     events.append({"type":"damage","side":attacker,"amount":dealt,"source":defender,"school":"counter","blocked":0,"hp_after":sides[attacker].hp,"hit":1,"hit_count":1})
    "heal":
     var healed: int = mini(int(target.max_hp)-int(target.hp),int(item.value))
     target.hp += healed
     events.append({"type":"heal","side":defender,"amount":healed,"hp_after":target.hp})
    "energy":
     change_energy(defender,int(item.value))
    "drain_energy":
     change_energy(attacker,-int(item.value))
    "cancel": cancelled = true
 if winner!=-1 or cancelled:
  events.append({"type":"interrupted","side":attacker,"reason":"counter" if winner!=-1 else "dodge"})
  return false
 var ignored: int = mini(protection,int(card.get("pierce",0)))
 protection -= ignored
 if ignored>0:
  events.append({"type":"pierce","side":attacker,"amount":ignored})
 var total_dealt: int = 0
 var hits: Array = card.hits.duplicate()
 if int(target.hp)*3<=int(target.max_hp) and int(card.get("execute_bonus",0))>0:
  hits[0] += int(card.execute_bonus)
  events.append({"type":"conditional_bonus","side":attacker,"kind":"execution","amount":int(card.execute_bonus)})
 if not target.statuses.is_empty() and int(card.get("status_bonus",0))>0:
  hits[0] += int(card.status_bonus)
  events.append({"type":"conditional_bonus","side":attacker,"kind":"opportunity","amount":int(card.status_bonus)})
 var critical: int = int(sides[attacker].bonuses.critical)
 if critical>0 and rng.randi_range(1,100)<=critical:
  hits[0] += floori(float(hits[0])*0.5)
  events.append({"type":"critical","side":attacker})
 for i in range(hits.size()):
  var hit: int = int(hits[i])
  var weakened: int = mini(hit,reduction)
  reduction -= weakened
  hit -= weakened
  if weakened>0:
   events.append({"type":"weaken","side":attacker,"amount":weakened})
  var blocked: int = mini(protection,hit)
  protection -= blocked
  var dealt: int = damage(defender,int(hit)-blocked)
  sides[attacker].damage_dealt += dealt
  total_dealt += dealt
  events.append({"type":"damage","side":defender,"amount":dealt,"blocked":blocked,"source":attacker,"school":card.school,"hp_after":target.hp,"hit":i+1,"hit_count":hits.size(),"id":card.get("id",""),"material":card.get("fusion_material","")})
  if winner!=-1:
   break
 if winner==-1 and total_dealt>0:
  for status in Catalog.attack_statuses(card):
   var effect: String = str(status.id)
   var old: Dictionary = target.statuses.get(effect,{})
   target.statuses[effect] = {"damage":maxi(int(status.damage),int(old.get("damage",0))),"remaining":maxi(int(status.ticks),int(old.get("remaining",0))),"source":attacker}
   events.append({"type":"status","side":defender,"status":effect,"remaining":target.statuses[effect].remaining})
 if winner==-1 and total_dealt>0:
  if int(card.get("energy_on_hit",0))>0:
   change_energy(attacker,int(card.energy_on_hit))
  for i in range(mini(int(card.get("rupture",0)),target.field.size())):
   var removed: Dictionary = target.field.pop_front()
   discard_field(target,removed)
   events.append({"type":"dispel","side":defender,"id":removed.id,"material":removed.get("material","")})
 var steal: int = int(card.get("lifesteal",0))
 if steal>0 and total_dealt>0:
  var source: Dictionary = sides[attacker]
  var recovered: int = mini(int(source.max_hp)-int(source.hp),floori(float(total_dealt)*float(steal)/100.0))
  if recovered>0:
   source.hp += recovered
   events.append({"type":"heal","side":attacker,"amount":recovered,"hp_after":source.hp})
 return true

func change_energy(side: int,delta: int) -> void:
 var state: Dictionary = sides[side]
 var before: int = int(state.energy)
 state.energy = clampi(before+delta,0,int(state.cap))
 events.append({"type":"energy","side":side,"amount":int(state.energy)-before,"energy_after":state.energy})

func end_turn(side: int) -> bool:
 if sides.size()!=2 or winner!=-1 or side!=active:
  return false
 # Duracao conta turnos completos do adversario, nunca o turno de preparo.
 var other: Dictionary = sides[1-side]
 for i in range(other.field.size()-1,-1,-1):
  var entry: Dictionary = other.field[i]
  if int(entry.remaining)==0:
   continue
  entry.remaining -= 1
  if entry.remaining==0:
   discard_field(other,entry)
   other.field.remove_at(i)
   events.append({"type":"expired","side":1-side,"id":entry.id,"material":entry.get("material","")})
 active = 1-side
 if active==0:
  round_number += 1
 var s: Dictionary = sides[active]
 s.attacked = false
 s.action_used = false
 tick_statuses(active)
 if winner!=-1:
  return true
 if int(s.regen_ticks)>0:
  var recovered: int = mini(int(s.regen_value),int(s.max_hp)-int(s.hp))
  s.hp += recovered
  s.regen_ticks -= 1
  events.append({"type":"heal","side":active,"amount":recovered,"hp_after":s.hp})
 if s.started:
  s.energy = mini(int(s.cap),int(s.energy)+ENERGY_GAIN)
  draw(active)
 else:
  s.started = true
 events.append({"type":"turn","side":active,"round":round_number,"energy_after":s.energy})
 if winner==-1 and active==1:
  activate_enemy_power()
 return true

# A IA recebe somente a mao propria e informacoes publicas do adversario.
func view_for(side: int) -> Dictionary:
 var own: Dictionary = sides[side]
 var opponent: Dictionary = sides[1-side]
 return {"active":active,"winner":winner,"round":round_number,"own":{"bonuses":own.bonuses.duplicate(),"hp":own.hp,"max_hp":own.max_hp,"energy":own.energy,"cap":own.cap,"hand":own.hand.duplicate(),"field":own.field.duplicate(true),"attacked":own.attacked,"action_used":own.action_used,"focus":own.focus,"statuses":own.statuses.duplicate(true),"regen_ticks":own.regen_ticks,"draw_count":own.draw.size(),"discard_count":own.discard.size()},"opponent":{"attack_history":opponent.attack_history.duplicate(),"hp":opponent.hp,"max_hp":opponent.max_hp,"energy":opponent.energy,"hand_count":opponent.hand.size(),"statuses":opponent.statuses.duplicate(true),"field_count":opponent.field.size(),"regen_ticks":opponent.regen_ticks,"draw_count":opponent.draw.size(),"discard_count":opponent.discard.size()}}

# A mesma formula serve para o texto da carta e a resolucao real.
func effective_card(side: int,id: String) -> Dictionary:
 return apply_bonuses(side,Catalog.DATA[id].duplicate(true))

func apply_bonuses(side: int,card: Dictionary) -> Dictionary:
 return adjust_card(card,sides[side].bonuses,int(sides[side].focus))

# Mesma transformacao usada no duelo e na simulacao de atributos.
# O chamador fornece uma copia quando o catalogo precisa permanecer imutavel.
static func adjust_card(card: Dictionary,bonus: Dictionary,focus: int = 0) -> Dictionary:
 if card.has("fusion_effects"):
  for item in card.fusion_effects:
   if item.effect in ["shield","counter","heal"]:
    item.value += int(bonus.get(item.effect,0))
  card.value = card.fusion_effects[0].value
  return card
 if card.type=="reaction":
  match card.effect:
   "shield": card.value += int(bonus.shield)
   "counter": card.value += int(bonus.counter)
   "heal": card.value += int(bonus.heal)
   "cancel": card.duration += int(bonus.dodge_duration)
 elif card.type=="action":
  if card.effect=="heal":
   card.value += int(bonus.heal)
 else:
  card.hits[0] += int(bonus.magic if card.school=="magic" else bonus.physical)+focus
  if card.type=="combo":
   card.hits[0] += int(bonus.combo)
 return card

func tick_statuses(side: int) -> void:
 var state: Dictionary = sides[side]
 for id in state.statuses.keys():
  if winner!=-1:
   break
  var effect: Dictionary = state.statuses[id]
  var dealt: int = damage(side,int(effect.damage))
  sides[int(effect.source)].damage_dealt += dealt
  effect.remaining -= 1
  events.append({"type":"status_tick","side":side,"status":id,"amount":dealt,"hp_after":state.hp,"remaining":effect.remaining})
  if effect.remaining<=0:
   state.statuses.erase(id)

# O chefe nao recebe uma jogada extra: o poder modifica apenas recursos publicos.
func activate_enemy_power() -> void:
 if enemy_power_used or enemy_power.is_empty() or winner!=-1 or active!=1:
  return
 var state: Dictionary = sides[1]
 if int(state.hp)*2>int(state.max_hp):
  return
 var value: int = int(enemy_power.value)
 # Purificacao espera um efeito real, sem consumir a ativacao em vao.
 if enemy_power.effect=="cleanse" and state.statuses.is_empty():
  return
 enemy_power_used = true
 events.append({"type":"boss_power","side":1,"name":enemy_power.name,"effect":enemy_power.effect,"value":value})
 match enemy_power.effect:
  "focus":
   state.focus = maxi(int(state.focus),value)
  "energy":
   change_energy(1,value)
  "heal":
   var recovered: int = mini(value,int(state.max_hp)-int(state.hp))
   state.hp += recovered
   events.append({"type":"heal","side":1,"amount":recovered,"hp_after":state.hp})
  "cleanse":
   var removed: Array = Catalog.cleanse_order(state.statuses,value)
   for effect in removed:
    state.statuses.erase(effect)
   events.append({"type":"cleanse","side":1,"removed":removed})
