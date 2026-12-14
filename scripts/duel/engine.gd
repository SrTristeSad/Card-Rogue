extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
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

func setup(first_deck: Array, second_deck: Array, seed_value: int, first_hp: int = 72, second_hp: int = 72) -> bool:
 if first_hp<=0 or second_hp<=0:
  return false
 for deck in [first_deck,second_deck]:
  if deck.size()<INITIAL_HAND:
   return false
  for id in deck:
   if not Catalog.DATA.has(id):
    return false
 rng.seed = seed_value
 sides.clear()
 events.clear()
 active = 0
 round_number = 1
 winner = -1
 sides.append(make_side(first_deck,first_hp))
 sides.append(make_side(second_deck,second_hp))
 for i in range(2):
  for j in range(INITIAL_HAND):
   draw(i)
 sides[0].started = true
 return true

func make_side(deck: Array, life: int) -> Dictionary:
 var pile: Array = deck.duplicate()
 for i in range(pile.size()-1,0,-1):
  var j: int = rng.randi_range(0,i)
  var temp = pile[i]
  pile[i] = pile[j]
  pile[j] = temp
 return {"hp":life,"max_hp":life,"energy":ENERGY_GAIN,"cap":ENERGY_LIMIT,"attacked":false,"started":false,"hand":[],"draw":pile,"discard":[],"field":[],"fatigue":0}

func draw(side: int) -> void:
 var s: Dictionary = sides[side]
 if s.hand.size()>=HAND_LIMIT:
  return
 if s.draw.is_empty():
  s.fatigue += 1
  damage(side,2*int(s.fatigue))
  events.append({"type":"fatigue","side":side,"amount":2*int(s.fatigue)})
 else:
  s.hand.append(s.draw.pop_back())

func damage(side: int, amount: int) -> int:
 var s: Dictionary = sides[side]
 var actual: int = mini(int(s.hp),maxi(0,amount))
 s.hp -= actual
 if s.hp<=0:
  winner = 1-side
 return actual

func invalid_reason(side: int, index: int) -> String:
 if sides.size()!=2 or winner!=-1:
  return "Duelo encerrado ou nao iniciado"
 if side!=active:
  return "Aguarde seu turno"
 var s: Dictionary = sides[side]
 if index<0 or index>=s.hand.size():
  return "Carta inexistente"
 var card: Dictionary = Catalog.DATA[s.hand[index]]
 if int(card.cost)>int(s.energy):
  return "Energia insuficiente"
 if card.type=="reaction" and s.field.size()>=REACTION_LIMIT:
  return "Tres espacos de reacao ocupados"
 if card.type!="reaction" and s.attacked:
  return "Ataque deste turno ja utilizado"
 return ""

func play(side: int,index: int) -> bool:
 if not invalid_reason(side,index).is_empty():
  return false
 var s: Dictionary = sides[side]
 var id: String = s.hand[index]
 var card: Dictionary = Catalog.DATA[id]
 s.energy -= int(card.cost)
 s.hand.remove_at(index)
 if card.type=="reaction":
  s.field.append({"id":id,"remaining":int(card.duration)})
  events.append({"type":"prepared","side":side})
 else:
  s.attacked = true
  s.discard.append(id)
  events.append({"type":"attack","side":side,"id":id,"cost":int(card.cost)})
  resolve_attack(side,card)
 return true

func matches_reaction(reaction: Dictionary, attack: Dictionary, defender: int) -> bool:
 match reaction.trigger:
  "attack": return true
  "heavy": return int(attack.level)>=2
  "magic": return attack.school=="magic"
  "combo": return attack.type=="combo"
  "low_hp": return int(sides[defender].hp)*3<=int(sides[defender].max_hp)
 return false

func resolve_attack(attacker: int, card: Dictionary) -> void:
 var defender: int = 1-attacker
 var target: Dictionary = sides[defender]
 var protection: int = 0
 var cancelled: bool = false
 # Ordem previsivel: primeira carta preparada, primeira a reagir.
 var index: int = 0
 while index<target.field.size() and winner==-1 and not cancelled:
  var entry: Dictionary = target.field[index]
  var reaction: Dictionary = Catalog.DATA[entry.id]
  if not matches_reaction(reaction,card,defender):
   index += 1
   continue
  target.field.remove_at(index)
  target.discard.append(entry.id)
  events.append({"type":"reaction","side":defender,"id":entry.id})
  match reaction.effect:
   "shield": protection += int(reaction.value)
   "counter":
    var dealt: int = damage(attacker,int(reaction.value))
    events.append({"type":"damage","side":attacker,"amount":dealt})
   "cancel": cancelled = true
 if winner!=-1 or cancelled:
  return
 for hit in card.hits:
  var blocked: int = mini(protection,int(hit))
  protection -= blocked
  var dealt: int = damage(defender,int(hit)-blocked)
  events.append({"type":"damage","side":defender,"amount":dealt,"blocked":blocked})
  if winner!=-1:
   break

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
   other.discard.append(entry.id)
   other.field.remove_at(i)
   events.append({"type":"expired","side":1-side,"id":entry.id})
 active = 1-side
 if active==0:
  round_number += 1
 var s: Dictionary = sides[active]
 s.attacked = false
 if s.started:
  s.energy = mini(int(s.cap),int(s.energy)+ENERGY_GAIN)
  draw(active)
 else:
  s.started = true
 events.append({"type":"turn","side":active,"round":round_number})
 return true

# A IA recebe somente a mao propria e informacoes publicas do adversario.
func view_for(side: int) -> Dictionary:
 var own: Dictionary = sides[side]
 var opponent: Dictionary = sides[1-side]
 return {"active":active,"winner":winner,"round":round_number,"own":{"hp":own.hp,"max_hp":own.max_hp,"energy":own.energy,"cap":own.cap,"hand":own.hand.duplicate(),"field":own.field.duplicate(true),"attacked":own.attacked,"draw_count":own.draw.size()},"opponent":{"hp":opponent.hp,"max_hp":opponent.max_hp,"energy":opponent.energy,"hand_count":opponent.hand.size(),"field_count":opponent.field.size(),"draw_count":opponent.draw.size()}}
