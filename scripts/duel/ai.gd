extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")

# Retorna indice na mao propria; -1 encerra o turno.
# Nao recebe estado interno do motor, RNG ou identidades de cartas ocultas.
static func choose(view: Dictionary) -> int:
 if int(view.winner)!=-1:
  return -1
 var own: Dictionary = view.own
 var opponent: Dictionary = view.opponent
 var best_index: int = -1
 var best_score: float = 0.0
 for i in range(own.hand.size()):
  var card: Dictionary = Catalog.DATA[own.hand[i]]
  if int(card.cost)>int(own.energy):
   continue
  var score: float = 0.0
  var bonus: Dictionary = own.get("bonuses",{})
  if card.type=="reaction":
   if own.field.size()>=3:
    continue
   var duplicate: bool = false
   for entry in own.field:
    if entry.id==own.hand[i]:
     duplicate = true
   if duplicate:
    continue
   if card.trigger=="low_hp" and int(own.hp)*3>int(own.max_hp):
    continue
   var value: int = int(card.value)
   match card.effect:
    "shield": value += int(bonus.get("shield",0))
    "counter": value += int(bonus.get("counter",0))
    "heal":
     value = mini(value+int(bonus.get("heal",0)),int(own.max_hp)-int(own.hp))
     if value<=0:
      continue
   score = 2.5 + float(value)*0.16 - float(card.cost)*0.7
   if int(own.hp)*2<=int(own.max_hp):
    score += 3.0
   if card.effect=="cancel":
    score += 2.0
   if card.trigger=="combo" or card.trigger=="magic":
    score -= 1.0
   # Evita gastar a ultima energia preparando reacoes quando ainda pode atacar.
   if not own.attacked and int(own.energy)-int(card.cost)<1:
    score -= 4.0
  else:
   if own.attacked:
    continue
   var total: int = 0
   for hit in card.hits:
    total += int(hit)
   total += int(bonus.get("magic" if card.school=="magic" else "physical",0))
   if card.type=="combo":
    total += int(bonus.get("combo",0))
   score = float(total)*0.7-float(card.cost)*0.8
   if total>=int(opponent.hp):
    score += 12.0
   # Armadilhas ocultas tornam um ataque caro mais arriscado.
   score -= float(opponent.field_count)*float(card.cost)*0.75
  if score>best_score:
   best_score = score
   best_index = i
 return best_index
