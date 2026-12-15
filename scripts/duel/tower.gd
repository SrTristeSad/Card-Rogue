extends RefCounted
# Quatro encontros por torre: tres adversarios distintos e um chefe.
const Campaign = preload("res://scripts/duel/campaign.gd")
const COUNT = 3
const MONSTERS = {
 "blood":{"name":"Monstro de sangue","hp":59,"deck":"renegade","focus":["cunning","vitality","recovery"]},
 "demon":{"name":"Demonio","hp":64,"deck":"warrior","focus":["strength","technique","vitality"]},
 "sentinel":{"name":"Sentinela","hp":62,"deck":"samurai","focus":["resistance","strength","vitality"]},
 "acolyte":{"name":"Acolito","hp":55,"deck":"mage","focus":["intelligence","energy","recovery"]},
 "hunter":{"name":"Cacador errante","hp":58,"deck":"hunter","focus":["cunning","precision","agility"]},
 "eye":{"name":"Olho arcano","hp":54,"deck":"mage","focus":["intelligence","precision","energy"]},
 "goblin":{"name":"Goblin emboscador","hp":56,"deck":"hunter","focus":["cunning","agility","technique"]},
 "mushroom":{"name":"Fungo guardiao","hp":63,"deck":"renegade","focus":["recovery","resistance","vitality"]},
 "skeleton":{"name":"Esqueleto guardiao","hp":61,"deck":"samurai","focus":["resistance","cunning","strength"]}
}
const BOSSES = [
 {"name":"Guardiao da cripta","hp":75,"deck":"warrior","focus":["resistance","strength","vitality"]},
 {"name":"Feiticeiro abissal","hp":78,"deck":"mage","focus":["intelligence","energy","recovery"]},
 {"name":"Senhor do sangue","hp":84,"deck":"renegade","focus":["cunning","technique","vitality"]}
]
const PROFILES = {"blood":{"hero":"renegade","style":"sustain","hint":"Absorcao de vida","deck":["bleeding_cut","strike","strike","arcane","arcane","heavy","heavy","siphon","siphon","double_cut","action_heal","renewal","renewal","guard","guard","riposte","riposte","blood_oath","vengeance","ward"],"upgrades":[["heavy","renegade_fangs"],["double_cut","renegade_hunger"]]},"demon":{"hero":"warrior","style":"aggressive","hint":"Pressao e golpes pesados","deck":["bleeding_cut","strike","strike","heavy","heavy","heavy","precision_cut","precision_cut","precision_cut","double_cut","double_cut","fire","fire","guard","guard","action_focus","riposte","dodge","dodge","warrior_bastion"],"upgrades":[["heavy","warrior_crush"],["guard","warrior_parry"]]},"sentinel":{"hero":"samurai","style":"defensive","hint":"Defesa e resposta","deck":["bleeding_cut","strike","strike","heavy","heavy","heavy","precision_cut","precision_cut","double_cut","action_heal","guard","guard","iron_guard","iron_guard","physical_ward","physical_ward","riposte","riposte","ward","dodge"],"upgrades":[["double_cut","samurai_edge"],["riposte","samurai_patience"]]},"acolyte":{"hero":"mage","style":"control","hint":"Controle de energia","deck":["burning_bolt","arcane","arcane","fire","fire","fire","arcane_combo","arcane_combo","action_draw","guard","ward","ward","ward","mana_echo","mana_echo","mana_echo","renewal","renewal","light_trap","light_trap"],"upgrades":[["ward","mage_surge"],["light_trap","mage_seal"]]},"hunter":{"hero":"hunter","style":"trickster","hint":"Armadilhas e ataques precisos","deck":["venom_dart","strike","strike","precision_cut","precision_cut","precision_cut","heavy","heavy","hunter_arrow","hunter_arrow","guard","guard","hunter_snare","hunter_snare","dodge","dodge","dodge","action_focus","light_trap","ambush"],"upgrades":[["heavy","hunter_arrow"],["guard","hunter_disarm"]]},"eye":{"hero":"mage","style":"aggressive","hint":"Magia ofensiva","deck":["burning_bolt","arcane","arcane","fire","fire","fire","arcane_combo","arcane_combo","arcane_barrage","arcane_barrage","siphon","siphon","action_draw","guard","ward","ward","mana_echo","mana_echo","renewal","renewal"],"upgrades":[["mana_echo","mage_surge"],["ward","mage_seal"]]},"goblin":{"hero":"hunter","style":"trickster","hint":"Punicao de ataques leves e pesados","deck":["venom_dart","strike","strike","heavy","heavy","heavy","precision_cut","precision_cut","hunter_arrow","action_focus","light_trap","light_trap","ambush","ambush","hunter_snare","hunter_snare","dodge","dodge","riposte","riposte"],"upgrades":[["heavy","hunter_arrow"],["riposte","hunter_disarm"]]},"mushroom":{"hero":"renegade","style":"sustain","hint":"Cura e defesa prolongada","deck":["venom_dart","arcane","arcane","strike","strike","heavy","heavy","siphon","siphon","action_heal","renewal","renewal","guard","guard","guard","iron_guard","iron_guard","blood_oath","blood_oath","ward"],"upgrades":[["heavy","renegade_fangs"],["strike","renegade_fangs"]]},"skeleton":{"hero":"samurai","style":"counter","hint":"Contra-ataques e combos","deck":["bleeding_cut","strike","strike","heavy","heavy","double_cut","double_cut","precision_cut","precision_cut","action_focus","riposte","riposte","light_trap","light_trap","light_trap","ambush","ambush","dodge","dodge","guard"],"upgrades":[["double_cut","samurai_edge"],["light_trap","samurai_patience"]]},"boss_1":{"hero":"warrior","style":"defensive","hint":"Bastiao e quebra de guarda","deck":["bleeding_cut","strike","strike","heavy","heavy","heavy","warrior_crush","warrior_crush","shield_break","shield_break","action_focus","guard","guard","iron_guard","iron_guard","warrior_bastion","warrior_bastion","physical_ward","physical_ward","warrior_parry"],"upgrades":[]},"boss_2":{"hero":"mage","style":"control","hint":"Rajadas e drenagem de energia","deck":["burning_bolt","arcane","arcane","fire","fire","fire","arcane_combo","arcane_combo","arcane_barrage","arcane_barrage","action_draw","ward","mage_surge","mage_surge","mage_seal","mage_seal","mana_echo","mana_echo","renewal","renewal"],"upgrades":[]},"boss_3":{"hero":"renegade","style":"sustain","hint":"Roubo de vida e vinganca","deck":["bleeding_cut","strike","strike","heavy","heavy","siphon","siphon","renegade_fangs","renegade_fangs","renegade_hunger","renegade_hunger","blood_oath","blood_oath","action_heal","renewal","riposte","riposte","vengeance","last_stand","guard"],"upgrades":[]}}
const Catalog = preload("res://scripts/duel/cards.gd")
const Champions = preload("res://scripts/duel/champions.gd")

static func encounter(tower: int,id: String,floor_index: int,level_value: int) -> Dictionary:
 if tower<1 or tower>COUNT or floor_index<0 or floor_index>3:
  return {}
 if (id=="boss")!=(floor_index==3) or (id!="boss" and not MONSTERS.has(id)):
  return {}
 var template: Dictionary = BOSSES[tower-1] if id=="boss" else MONSTERS[id]
 var attrs: Dictionary = Champions.empty_attributes()
 var budget: int = mini(24,maxi(0,level_value-1)+2*(tower-1)+floor_index)
 for i in range(budget):
  var key: String = template.focus[i%template.focus.size()]
  attrs[key] += 1
 var profile_id: String = "boss_%d" % tower if id=="boss" else id
 var profile: Dictionary = PROFILES[profile_id]
 var deck: Array = profile.deck.duplicate()
 var upgrade_count: int = profile.upgrades.size() if tower>=2 else (1 if level_value>=5 else 0)
 for i in range(mini(upgrade_count,profile.upgrades.size())):
  var pair: Array = profile.upgrades[i]
  var index: int = deck.find(pair[0])
  if index>=0:
   deck[index] = pair[1]
 return {"name":template.name,"hp":int(template.hp)+4*(tower-1)+floor_index,"deck":deck,"attributes":attrs,"style":profile.style,"hint":profile.hint,"class":profile.hero}

# Novos capitulos reaproveitam a arte, mas possuem nomes e baralhos de combate proprios.
const TACTICAL_CARDS = {"warrior":["warrior_hammerfall","warrior_second_wind"],"mage":["mage_frost_seal","mage_astral_reading"],"hunter":["hunter_crippling_shot","hunter_reserve"],"samurai":["samurai_crosscut","samurai_stillness"],"renegade":["renegade_bloodbrand","renegade_dark_bargain"]}

# Ajustes localizados do prologo, indices internos (zero-based).
# Nao afetam torres avulsas, cartas, poderes ou recompensas.
const STORY_BALANCE = {
 6:{"hp_percent":85,"attr_percent":100},
 9:{"hp_percent":85,"attr_percent":100},
 10:{"hp_percent":85,"attr_percent":100},
 24:{"hp_percent":90,"attr_percent":75},
 26:{"hp_percent":90,"attr_percent":75},
 29:{"hp_percent":60,"attr_percent":75},
 # Confrontos 38/39: experimento pareado de 32 sementes por classe.
 37:{"hp_percent":60,"attr_percent":75},
 38:{"hp_percent":60,"attr_percent":75},
 39:{"hp_percent":60,"attr_percent":75},
 # Coroa Vazia: preservar atributos quando o ajuste de HP basta.
 42:{"hp_percent":60,"attr_percent":100},
 45:{"hp_percent":60,"attr_percent":50},
 48:{"hp_percent":60,"attr_percent":100},
 49:{"hp_percent":85,"attr_percent":100}
}

static func adjust_story_encounter(result: Dictionary,step: int,enabled: bool) -> Dictionary:
 if not enabled or not STORY_BALANCE.has(step):
  return result
 var spec: Dictionary = STORY_BALANCE[step]
 result.hp = maxi(1,roundi(float(result.hp)*float(spec.hp_percent)/100.0))
 for key in result.attributes:
  result.attributes[key] = roundi(float(result.attributes[key])*float(spec.attr_percent)/100.0)
 return result

# Public preparation information only: no access to hidden hands, draws or reactions.
const STORY_TIPS = {
 "aggressive":"Prepare proteção antes dos golpes fortes e preserve energia para reagir.",
 "defensive":"Use perfuração contra escudos e aproveite ataques persistentes quando causar dano.",
 "control":"Reserve energia e prefira cartas de custo baixo quando o adversário drenar sua reserva.",
 "trickster":"Observe as reações preparadas. Evite depender de um único combo caro.",
 "sustain":"Mantenha a pressão e prepare um golpe decisivo antes que o inimigo recupere vida.",
 "counter":"Evite atacar com pouca vida quando houver reações inimigas preparadas.",
 "balanced":"Equilibre ataques, ações e reações; combine cartas compatíveis."
}

static func public_preview(enemy: Dictionary) -> Dictionary:
 if enemy.is_empty():
  return {}
 var bonuses: Dictionary = Champions.bonuses(enemy.get("attributes",{}))
 return {"hp":int(enemy.hp)+int(bonuses.hp),"tip":str(STORY_TIPS.get(str(enemy.get("style","balanced")),STORY_TIPS.balanced))}

static func story_encounter(step: int,level_value: int,apply_balance: bool = true) -> Dictionary:
 var scene: Dictionary = Campaign.scene(step)
 if scene.is_empty():
  return {}
 var floor_value: int = Campaign.floor_index(step)
 var legacy: int = Campaign.legacy_index(step)
 if Campaign.reward_tower(step)>0:
  var chapter_value: int = Campaign.reward_tower(step)
  var original: Dictionary = encounter(chapter_value,Campaign.route(chapter_value)[floor_value],Campaign.reward_floor(step),level_value)
  original["power"] = Campaign.power(step)
  return adjust_story_encounter(original,step,apply_balance)
 var result: Dictionary = encounter(int(scene.base_tower),str(scene.profile),int(scene.base_floor),level_value)
 if result.is_empty():
  return {}
 result.name = scene.name
 result.hint = scene.hint
 if step>=Campaign.PROLOGUE_TOTAL:
  result.hp += mini(20,4+(step-Campaign.PROLOGUE_TOTAL)*2)
 result["power"] = Campaign.power(step)
 # Cada adversario novo recebe duas especialidades adequadas a sua classe.
 var additions: Array = [
  ["hunter_venom","hunter_antidote"],
  ["samurai_tri_cut","samurai_meditation"],
  ["mage_emberstorm","mage_purify"],
  ["warrior_breaker","warrior_rally"],
  ["mage_emberstorm","action_mana"],
  ["renegade_reap","renegade_ritual"],
  ["ember_cut","warrior_rally"],
  ["mage_emberstorm","mage_purify"]
 ]
 var specials: Array = scene.get("specialties",[])
 if legacy>=Campaign.ORIGINAL_PROLOGUE_TOTAL and legacy-Campaign.ORIGINAL_PROLOGUE_TOTAL<additions.size():
  specials = additions[legacy-Campaign.ORIGINAL_PROLOGUE_TOTAL]
 if legacy<0 or legacy>=28:
  result.style = str(scene.get("style",result.style))
  for id in specials:
   if Catalog.is_offensive(Catalog.DATA[id]):
    replace_specialty(result,str(id),specials)
   else:
    replace_defensive(result,str(id),specials)
 else:
  for id in specials:
   replace_specialty(result,str(id),specials)
 if legacy>=20 and legacy<28:
  var defensive: Array = ["samurai_flow","hunter_tripwire","mage_nullify","mage_unbind","hunter_discover","renegade_reflex","warrior_deflect","renegade_resolve"]
  replace_defensive(result,str(defensive[legacy-20]),specials)
 if step>=Campaign.PROLOGUE_TOTAL:
  add_tactical_cards(result,step,specials)
 return adjust_story_encounter(result,step,apply_balance)

# Expansao progressiva; preserva as especialidades e o tamanho do baralho.
const ADVANCED_CARDS = {"warrior":["warrior_execution","warrior_rend_guard"],"mage":["mage_channel","mage_affliction"],"hunter":["hunter_finish","hunter_opportunist"],"samurai":["samurai_breath","samurai_sever"],"renegade":["renegade_sacrifice","renegade_regeneration"]}

static func add_tactical_cards(result: Dictionary,step: int,specials: Array) -> void:
 var chapter: int = Campaign.chapter(step)
 var pool: Array = TACTICAL_CARDS[result["class"]]
 var chosen: Array = pool.duplicate() if chapter>=7 else [pool[step%2]]
 if chapter>=9:
  chosen.append("quick_study" if step%2==0 else "silent_guard")
 if chapter>=7:
  var advanced: Array = ADVANCED_CARDS[result["class"]]
  chosen.append(advanced[step%2])
  if chapter>=9:
   chosen.append(advanced[1-step%2])
   chosen.append("field_regeneration" if step%2==0 else "desperate_reserve")
 var protected_ids: Array = specials.duplicate()
 protected_ids.append_array(["hunter_venom","hunter_antidote","samurai_tri_cut","samurai_meditation","mage_emberstorm","mage_purify","warrior_breaker","warrior_rally","action_mana","renegade_reap","renegade_ritual","ember_cut","samurai_flow","hunter_tripwire","mage_nullify","mage_unbind","hunter_discover","renegade_reflex","warrior_deflect","renegade_resolve"])
 for id in chosen:
  if not Catalog.allowed(id,result["class"]) or result.deck.count(id)>=Catalog.copy_limit(id):
   continue
  var card: Dictionary = Catalog.DATA[id]
  var replaced: bool = false
  for i in range(result.deck.size()-1,-1,-1):
   var old_id: String = str(result.deck[i])
   var old_card: Dictionary = Catalog.DATA[old_id]
   if old_id==id or old_id in protected_ids:
    continue
   if old_card.type!=card.type and not (Catalog.is_offensive(old_card) and Catalog.is_offensive(card)):
    continue
   result.deck[i] = id
   replaced = true
   break
  if not replaced and card.type=="action":
   for i in range(result.deck.size()-1,-1,-1):
    if result.deck[i] not in protected_ids and Catalog.DATA[result.deck[i]].type=="reaction":
     result.deck[i] = id
     break
  protected_ids.append(id)

static func replace_specialty(result: Dictionary,new_id: String,protected_ids: Array = []) -> void:
 if not Catalog.allowed(new_id,result["class"]) or result.deck.count(new_id)>=Catalog.copy_limit(new_id):
  return
 var card: Dictionary = Catalog.DATA[new_id]
 for i in range(result.deck.size()-1,-1,-1):
  var old_id: String = str(result.deck[i])
  var old: Dictionary = Catalog.DATA[old_id]
  if old_id==new_id or old_id in protected_ids or Catalog.is_offensive(old)!=Catalog.is_offensive(card):
   continue
  # Nao substituir uma nova especialidade ja inserida.
  if old_id in ["hunter_venom","hunter_antidote","samurai_tri_cut","samurai_meditation","mage_emberstorm","mage_purify","warrior_breaker","warrior_rally","action_mana","renegade_reap","renegade_ritual","ember_cut"]:
   continue
  if card.type=="action" and old.type=="action":
   result.deck[i] = new_id
   return
  if card.type!="action":
   result.deck[i] = new_id
   return
 # Perfis sem acao disponivel podem substituir uma reacao.
 if card.type=="action":
  for i in range(result.deck.size()-1,-1,-1):
   if result.deck[i] not in protected_ids and Catalog.DATA[result.deck[i]].type=="reaction":
    result.deck[i] = new_id
    return

static func replace_defensive(result: Dictionary,new_id: String,protected_ids: Array) -> void:
 if not Catalog.allowed(new_id,result["class"]) or result.deck.count(new_id)>=Catalog.copy_limit(new_id):
  return
 for i in range(result.deck.size()-1,-1,-1):
  var old_id: String = str(result.deck[i])
  if old_id in protected_ids or old_id==new_id or Catalog.is_offensive(Catalog.DATA[old_id]):
   continue
  if Catalog.DATA[old_id].type==Catalog.DATA[new_id].type:
   result.deck[i] = new_id
   return
 # Uma acao de controle pode ocupar a vaga de uma reacao, preservando ataques.
 if Catalog.DATA[new_id].type=="action":
  for i in range(result.deck.size()-1,-1,-1):
   if result.deck[i] not in protected_ids and Catalog.DATA[result.deck[i]].type=="reaction":
    result.deck[i] = new_id
    return
