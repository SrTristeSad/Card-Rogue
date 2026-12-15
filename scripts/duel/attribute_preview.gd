extends RefCounted
const Champions = preload("res://scripts/duel/champions.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const DuelEngine = preload("res://scripts/duel/engine.gd")
const KEYS = {"strength":"physical","intelligence":"magic","resistance":"shield","vitality":"hp","recovery":"heal","energy":"capacity","precision":"critical","agility":"dodge_duration","cunning":"counter","technique":"combo"}
const NOTES = {
 "strength":"A cada 2 pontos, +1 no primeiro golpe de ataques físicos, inclusive fusões físicas.",
 "intelligence":"A cada 2 pontos, +1 no primeiro golpe de ataques mágicos, inclusive fusões mágicas.",
 "resistance":"Cada ponto aumenta em 1 o bloqueio de armadilhas, inclusive efeitos de escudo em fusões.",
 "vitality":"Cada ponto acrescenta 3 HP máximos e iniciais ao campeão.",
 "recovery":"Cada ponto acrescenta 1 à cura direta de ações e reações, inclusive fusões. Não altera regeneração nem roubo de vida.",
 "energy":"A cada 3 pontos, +1 na capacidade de energia. A energia inicial e a recuperação por turno não aumentam.",
 "precision":"Cada ponto acrescenta 2 pontos percentuais à chance de crítico. Um crítico acrescenta 50% ao primeiro golpe (arredondado para baixo), antes do bloqueio.",
 "agility":"A cada 3 pontos, +1 turno de duração das reações de esquiva/cancelamento. O bônus chega a +2 com 6 pontos; depois não aumenta.",
 "cunning":"Cada ponto acrescenta 1 ao dano de contra-ataque de reações, inclusive fusões.",
 "technique":"Cada ponto acrescenta 1 ao primeiro golpe das fusões ofensivas. Não aumenta ações nem armadilhas fundidas."
}

static func value(attrs: Dictionary,key: String) -> int:
 return int(Champions.bonuses(attrs).get(KEYS.get(key,""),0))

static func total(hero: String,attrs: Dictionary,key: String) -> int:
 var amount: int = value(attrs,key)
 if key=="vitality":
  amount += int(Champions.BASE_HP[hero])
 elif key=="energy":
  amount += DuelEngine.ENERGY_LIMIT
 return amount

static func formatted(hero: String,attrs: Dictionary,key: String) -> String:
 var amount: int = total(hero,attrs,key)
 match key:
  "vitality": return "%d HP máximos" % amount
  "energy": return "%d EN de capacidade" % amount
  "precision": return "%d%% de crítico" % amount
  "agility": return "+%d turno(s) de duração" % amount
  "resistance": return "+%d bloqueio" % amount
  "recovery": return "+%d cura direta" % amount
  "cunning": return "+%d contra-ataque" % amount
  "technique": return "+%d dano de fusão ofensiva" % amount
  "strength": return "+%d dano físico" % amount
  "intelligence": return "+%d dano mágico" % amount
 return str(amount)

static func info(entry: Dictionary,key: String) -> Dictionary:
 if not KEYS.has(key) or entry.is_empty():
  return {}
 var attrs: Dictionary = entry.attributes
 var hero: String = str(entry["class"])
 var current: int = int(attrs[key])
 var next_attrs: Dictionary = attrs.duplicate(true)
 next_attrs[key] = mini(Champions.ATTR_LIMIT,current+1)
 var current_value: int = value(attrs,key)
 var milestone: int = -1
 var target_attrs: Dictionary = attrs.duplicate(true)
 for i in range(current+1,Champions.ATTR_LIMIT+1):
  target_attrs[key] = i
  if value(target_attrs,key)>current_value:
   milestone = i
   break
 if milestone<0:
  target_attrs = attrs.duplicate(true)
 var points: int = Champions.available(entry)
 return {"key":key,"current":current,"next":int(next_attrs[key]),"value":current_value,"next_value":value(next_attrs,key),"milestone":milestone,"distance":milestone-current if milestone>=0 else 0,"points":points,"can_invest":points>0 and current<Champions.ATTR_LIMIT,"current_text":formatted(hero,attrs,key),"next_text":formatted(hero,next_attrs,key),"target_text":formatted(hero,target_attrs,key),"target_attrs":target_attrs}

static func next_note(spec: Dictionary) -> String:
 if int(spec.current)>=Champions.ATTR_LIMIT:
  return "Limite de pontos atingido."
 if int(spec.milestone)<0:
  return "Bônus máximo deste atributo já atingido. Investir mais não o aumenta."
 if int(spec.distance)==1:
  return "Próximo ponto: "+str(spec.next_text)
 return "Próximo ponto: sem ganho imediato. Benefício no atributo %d (faltam %d pontos): %s." % [spec.milestone,spec.distance,spec.target_text]

# Usa a mesma transformação de carta efetiva do motor. Apenas os dados
# relevantes para o atributo selecionado são exibidos; não inventa um alvo.
static func card_value(card: Dictionary,attrs: Dictionary,key: String) -> String:
 var bonus: Dictionary = Champions.bonuses(attrs)
 var adjusted: Dictionary = DuelEngine.adjust_card(card.duplicate(true),bonus)
 match key:
  "strength","intelligence","technique":
   if not Catalog.is_offensive(card):
    return ""
   if key=="strength" and card.school=="magic":
    return ""
   if key=="intelligence" and card.school!="magic":
    return ""
   if key=="technique" and card.type!="combo":
    return ""
   var hits: Array[String] = []
   for hit in adjusted.hits:
    hits.append(str(hit))
   return "Dano "+" + ".join(hits)
  "precision":
   return "%d%% de crítico" % int(bonus.critical) if Catalog.is_offensive(card) else ""
  "agility":
   if card.type=="reaction" and not card.has("fusion_effects") and card.effect=="cancel":
    return "%d turno(s)" % int(adjusted.duration) if int(adjusted.duration)>0 else "Até ativar"
  "resistance","recovery","cunning":
   if Catalog.is_offensive(card):
    return ""
   var effect: String = str(KEYS[key])
   var values: Array[String] = []
   for item in Catalog.effect_list(adjusted):
    if item.effect==effect:
     values.append("%s %d" % [{"shield":"Bloqueio","heal":"Cura","counter":"Contra-ataque"}[effect],item.value])
   return " + ".join(values)
 return ""

static func example(card: Dictionary,title: String,attrs: Dictionary,target: Dictionary,key: String,material: String = "") -> Dictionary:
 var current: String = card_value(card,attrs,key)
 if current.is_empty():
  return {}
 var base_attrs: Dictionary = attrs.duplicate(true)
 base_attrs[key] = 0
 return {"title":title,"material":material,"base":card_value(card,base_attrs,key),"current":current,"target":card_value(card,target,key)}

# Exemplos só de cartas jogáveis individualmente e fusões presentes no
# baralho salvo. Um combo obrigatório nunca é exibido como ataque isolado.
static func examples(entry: Dictionary,key: String,target: Dictionary) -> Array:
 var result: Array = []
 var seen: Dictionary = {}
 var deck: Array = entry.deck
 for id in deck:
  if seen.has(id) or not Catalog.allowed(str(id),str(entry["class"])):
   continue
  seen[id] = true
  var card: Dictionary = Catalog.DATA[id]
  if card.type=="combo":
   continue
  var sample: Dictionary = example(card,str(card.name),entry.attributes,target,key)
  if not sample.is_empty():
   result.append(sample)
 for recipe in Catalog.deck_fusions(deck):
  if not Catalog.allowed(recipe.first,str(entry["class"])) or not Catalog.allowed(recipe.second,str(entry["class"])):
   continue
  var sample: Dictionary = example(recipe.card,str(recipe.card.name),entry.attributes,target,key,"%s + %s" % [Catalog.DATA[recipe.first].name,Catalog.DATA[recipe.second].name])
  if not sample.is_empty():
   result.append(sample)
 return result

static func capacity_preview(entry: Dictionary,target: Dictionary) -> Dictionary:
 var current: int = total(str(entry["class"]),entry.attributes,"energy")
 var next_cap: int = total(str(entry["class"]),target,"energy")
 var result: Dictionary = {"current":0,"future":0,"total":0,"new":[]}
 for recipe in Catalog.deck_fusions(entry.deck):
  if not Catalog.allowed(recipe.first,str(entry["class"])) or not Catalog.allowed(recipe.second,str(entry["class"])):
   continue
  result.total += 1
  var cost: int = int(recipe.card.cost)
  if cost<=current:
   result.current += 1
  if cost<=next_cap:
   result.future += 1
   if cost>current:
    result.new.append({"name":str(recipe.card.name),"cost":cost,"materials":"%s + %s" % [Catalog.DATA[recipe.first].name,Catalog.DATA[recipe.second].name]})
 return result
