extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const LESSONS = [
 ["inspect","Inspecionar","Toque ou clique em uma carta para conferir custo, efeito e condições. Fechar a prévia não gasta recursos."],
 ["attack","Atacar","Um ataque ou fusão ofensiva por turno. O custo em energia e o dano aparecem antes da confirmação."],
 ["action","Usar ação","Uma ação de suporte por turno, além do ataque. Cura, compra, foco e recarga têm condições próprias."],
 ["trap","Preparar armadilha","Até três espaços. A armadilha fica oculta e reage ao gatilho indicado; o prazo conta turnos do adversário."],
 ["fusion","Ativar fusão","Use uma abertura de combo e seu material. Para receitas extras, ative a carta de fusão específica e escolha seus dois materiais da mão. Confirme o resultado e pague a soma dos custos. Uma fusão ofensiva gasta o ataque; a de suporte gasta a ação; a de armadilha ocupa um espaço."],
 ["turn","Encerrar turno","Quando terminar suas jogadas, encerre o turno. O adversário joga; no próximo turno você compra e recupera energia."]
]

static func completed(progress: Dictionary) -> int:
 var total: int = 0
 for lesson in LESSONS:
  if bool(progress.get(lesson[0],false)):
   total += 1
 return total

static func record_play(progress: Dictionary,card: Dictionary,partner: int) -> void:
 if card.is_empty():
  return
 if Catalog.is_offensive(card):
  progress["attack"] = true
 elif card.type=="action":
  progress["action"] = true
 elif card.type=="reaction":
  progress["trap"] = true
 if partner>=0:
  progress["fusion"] = true

static func auto_active(enabled: bool,step: int,challenge: bool,replay: bool,progress: Dictionary) -> bool:
 return enabled and step>=0 and step<10 and not challenge and not replay and completed(progress)<LESSONS.size()

# Evita sugerir desperdício evidente de cura, foco após o ataque ou sacrifício.
# Não tenta escolher a estratégia ideal; mostra um exemplo permitido.
static func useful_action(card: Dictionary,own: Dictionary) -> bool:
 var useful: bool = false
 for item in Catalog.effect_list(card):
  match str(item.effect):
   "sacrifice":
    return false
   "heal","regen":
    useful = useful or int(own.hp)<int(own.max_hp)
   "focus":
    useful = useful or not bool(own.attacked)
   "energy":
    useful = useful or (int(item.value)>int(card.cost) and int(own.energy)<int(own.cap))
   "draw":
    useful = useful or int(own.draw_count)>0
   _:
    useful = true
 return useful

static func candidate(hand: Array,index: int,partner: int,card: Dictionary) -> Dictionary:
 return {"index":index,"partner":partner,"card":card,"id":str(hand[index]),"material":str(hand[partner]) if partner>=0 else ""}

static func next_hint(game,progress: Dictionary) -> Dictionary:
 var fallback: Dictionary = {"lesson":"turn","short":"Encerrar turno","text":"Quando terminar suas jogadas, encerre o turno. Se ainda quiser usar outra carta válida, você pode fazê-lo antes.","index":-1,"partner":-1}
 if game.sides.size()!=2 or game.winner!=-1 or game.active!=0:
  return {"lesson":"review","short":"Revisar regras","text":"Consulte as regras. As sugestões aparecem quando for seu turno.","index":-1,"partner":-1}
 if completed(progress)>=LESSONS.size():
  return {"lesson":"review","short":"Revisar regras","text":"Você já praticou as seis mecânicas. Continue escolhendo sua estratégia; consulte as regras sempre que precisar.","index":-1,"partner":-1}
 var own: Dictionary = game.view_for(0).own
 var hand: Array = own.hand
 var choices: Dictionary = {}
 # Somente a mão do jogador e as validações públicas do motor.
 # Nunca consulta a identidade das cartas ou armadilhas do inimigo.
 for index in range(hand.size()):
  var card: Dictionary = game.effective_card(0,str(hand[index]))
  if card.type!="combo" and game.invalid_reason(0,index).is_empty():
   var key: String = "attack" if Catalog.is_offensive(card) else ("trap" if card.type=="reaction" else "action")
   if (key!="action" or useful_action(card,own)) and (not choices.has(key) or int(choices[key].partner)>=0):
    choices[key] = candidate(hand,index,-1,card)
  for partner in game.fusion_partners(0,index):
   var result: Dictionary = game.fusion_card(0,index,int(partner))
   if result.is_empty() or (result.type=="action" and not useful_action(result,own)):
    continue
   var item: Dictionary = candidate(hand,index,int(partner),result)
   if not choices.has("fusion"):
    choices["fusion"] = item
   var kind: String = "attack" if Catalog.is_offensive(result) else ("trap" if result.type=="reaction" else "action")
   # Prefere cartas individuais na introdução, quando disponíveis.
   if not choices.has(kind):
    choices[kind] = item
   elif int(choices[kind].partner)>=0 and kind=="attack" and int(result.cost)<int(choices[kind].card.cost):
    choices[kind] = item
 if not bool(progress.get("inspect",false)):
  for key in ["attack","action","trap","fusion"]:
   if choices.has(key):
    return explain("inspect",choices[key])
 for key in ["attack","action","trap","fusion"]:
  if not bool(progress.get(key,false)) and choices.has(key):
   return explain(key,choices[key])
 if not bool(progress.get("turn",false)):
  return fallback
 if choices.is_empty():
  fallback.text = "Não há exemplo útil disponível agora. Encerre o turno quando estiver pronto para recuperar energia e comprar cartas."
 else:
  fallback.text = "Continue o duelo com as cartas que desejar. As lições restantes aparecem quando houver uma carta ou combinação adequada."
  fallback.short = "Continue jogando"
 return fallback

static func explain(lesson: String,item: Dictionary) -> Dictionary:
 var card: Dictionary = item.card
 var result: Dictionary = item.duplicate()
 result.lesson = lesson
 var name: String = str(card.name)
 var cost: int = int(card.cost)
 var detail: String = ""
 if int(item.partner)>=0:
  detail = (str(Catalog.DATA[card.activation].name)+" + " if not str(card.get("activation","")).is_empty() else "")+"%s + %s = %s. Custo total: %d EN. %s %s" % [Catalog.DATA[item.id].name,Catalog.DATA[item.material].name,name,cost,Catalog.describe(card),Catalog.fusion_rule(card)]
 else:
  detail = "%s: %d EN. %s" % [name,cost,Catalog.describe(card)]
 match lesson:
  "inspect":
   result.short = "Inspecione a carta"
   result.text = "Abra a carta destacada e confira seus efeitos antes de confirmar. "+detail
  "attack":
   result.short = "Experimente atacar"
   result.text = "Você pode usar um ataque neste turno. "+detail
  "action":
   result.short = "Use uma ação"
   result.text = "O suporte não consome o seu ataque. "+detail
  "trap":
   result.short = "Prepare uma armadilha"
   result.text = "A armadilha fica oculta até o gatilho. "+detail
  "fusion":
   result.short = "Ative a fusão"
   result.text = "Escolha o material, confira o resultado e confirme se desejar. "+detail
 return result
