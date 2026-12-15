extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const DuelEngine = preload("res://scripts/duel/engine.gd")
const STYLES = ["balanced","aggressive","defensive","control","trickster","sustain","counter"]
const STYLE_NAMES = ["Equilibrado","Agressivo","Defensivo","Controle de energia","Esquivas e truques","Recuperacao","Contra-ataque"]

# Apenas receitas com os materiais presentes e custo dentro da capacidade.
static func recipes(deck: Array,capacity: int) -> Array:
 var result: Array = []
 for entry in Catalog.deck_fusions(deck):
  if int(entry.card.cost)<=capacity:
   result.append(entry)
 return result

# Organiza uma mao de exercicio a partir de uma partida recem-criada.
# Retira exatamente as duas copias reais da ordem sorteada; nao cria cartas.
# O restante da pilha conserva a ordem relativa. O RNG e a IA continuam normais.
static func prepare(game,recipe: Dictionary) -> bool:
 if recipe.is_empty():
  return true
 if game.sides.size()!=2 or game.round_number!=1 or game.active!=0 or game.winner!=-1:
  return false
 var own: Dictionary = game.sides[0]
 if own.hand.size()!=DuelEngine.INITIAL_HAND or not own.field.is_empty() or not own.discard.is_empty() or own.attacked or own.action_used:
  return false
 var first: String = str(recipe.get("first",""))
 var second: String = str(recipe.get("second",""))
 if first==second or not Catalog.can_fuse(first,second):
  return false
 var combined: Dictionary = Catalog.fuse_cards(first,second)
 if int(combined.cost)>int(own.cap):
  return false
 var remaining: Array = own.hand.duplicate()
 var pile: Array = own.draw.duplicate()
 pile.reverse()
 remaining.append_array(pile)
 if not remaining.has(first) or not remaining.has(second):
  return false
 var requires_seal: bool = Catalog.requires_fusion_seal(first,second)
 if requires_seal and not remaining.has(Catalog.FUSION_SEAL):
  return false
 remaining.erase(first)
 remaining.erase(second)
 var new_hand: Array = [first,second]
 if requires_seal:
  remaining.erase(Catalog.FUSION_SEAL)
  new_hand.append(Catalog.FUSION_SEAL)
 while new_hand.size()<DuelEngine.INITIAL_HAND and not remaining.is_empty():
  new_hand.append(remaining.pop_front())
 remaining.reverse()
 own.hand = new_hand
 own.draw = remaining
 own.energy = maxi(int(own.energy),int(combined.cost))
 # Cura em exercicios de suporte pode ser vista sem esperar dano.
 # Nao muda o HP maximo, nem a regra de combate.
 if combined.type=="action":
  for item in Catalog.effect_list(combined):
   if str(item.effect) in ["heal","regen"]:
    own.hp = maxi(1,int(own.max_hp)-12)
    break
 return true
