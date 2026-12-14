extends RefCounted
# Catalogo experimental independente do combate legado.
# Valores sao provisórios ate testes de partidas.
const DATA = {
 "strike":{"name":"Golpe","type":"attack","level":1,"cost":1,"hits":[7],"school":"physical"},
 "heavy":{"name":"Investida","type":"attack","level":2,"cost":2,"hits":[13],"school":"physical"},
 "double_cut":{"name":"Corte combinado","type":"combo","level":3,"cost":4,"hits":[10,14],"school":"physical"},
 "arcane":{"name":"Raio arcano","type":"attack","level":1,"cost":1,"hits":[7],"school":"magic"},
 "fire":{"name":"Chama intensa","type":"attack","level":2,"cost":3,"hits":[18],"school":"magic"},
 "arcane_combo":{"name":"Explosao arcana","type":"combo","level":3,"cost":4,"hits":[9,15],"school":"magic"},
 "guard":{"name":"Guarda rapida","type":"reaction","level":1,"cost":1,"duration":1,"trigger":"attack","effect":"shield","value":8},
 "riposte":{"name":"Contra-ataque","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"attack","effect":"counter","value":9},
 "dodge":{"name":"Esquiva","type":"reaction","level":2,"cost":2,"duration":1,"trigger":"heavy","effect":"cancel","value":0},
 "ward":{"name":"Barreira magica","type":"reaction","level":2,"cost":3,"duration":3,"trigger":"magic","effect":"shield","value":16},
 "ambush":{"name":"Emboscada","type":"reaction","level":2,"cost":3,"duration":3,"trigger":"combo","effect":"counter","value":17},
 "renewal":{"name":"Folego de emergencia","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"attack","effect":"heal","value":8},
 "vengeance":{"name":"Vinganca","type":"reaction","level":3,"cost":4,"duration":0,"trigger":"low_hp","effect":"counter","value":22},
 "precision_cut":{"name":"Corte preciso","type":"attack","level":2,"cost":2,"hits":[14],"school":"physical"},
 "arcane_barrage":{"name":"Rajada arcana","type":"combo","level":3,"cost":5,"hits":[13,16],"school":"magic"},
 "iron_guard":{"name":"Guarda de ferro","type":"reaction","level":2,"cost":3,"duration":2,"trigger":"attack","effect":"shield","value":18},
 "hunter_snare":{"name":"Laco da cacadora","type":"reaction","level":2,"cost":3,"duration":3,"trigger":"heavy","effect":"counter","value":18},
 "blood_oath":{"name":"Pacto de sangue","type":"reaction","level":3,"cost":4,"duration":0,"trigger":"low_hp","effect":"heal","value":20},
 "samurai_flurry":{"name":"Duas laminas","type":"combo","level":3,"cost":4,"hits":[12,15],"school":"physical"},
 "warrior_bastion":{"name":"Bastiao","type":"reaction","level":3,"cost":4,"duration":2,"trigger":"attack","effect":"shield","value":24},
 "last_stand":{"name":"Ultima resistencia","type":"reaction","level":3,"cost":5,"duration":0,"trigger":"low_hp","effect":"shield","value":30},
 "shield_break":{"name":"Quebra-guarda","type":"attack","level":2,"cost":3,"hits":[12],"school":"physical","pierce":8},
 "mana_echo":{"name":"Eco de mana","type":"reaction","level":1,"cost":1,"duration":2,"trigger":"magic","effect":"energy","value":3},
 "light_trap":{"name":"Armadilha de abertura","type":"reaction","level":1,"cost":1,"duration":2,"trigger":"light","effect":"counter","value":8},
 "physical_ward":{"name":"Escudo fisico","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"physical","effect":"shield","value":14},
 "siphon":{"name":"Toque vampirico","type":"attack","level":2,"cost":3,"hits":[10],"school":"magic","lifesteal":50},
 "warrior_crush":{"name":"Martelo de guerra","type":"attack","level":2,"cost":3,"hits":[15],"school":"physical","pierce":10},
 "warrior_parry":{"name":"Aparar e preparar","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"physical","effect":"energy","value":4},
 "mage_surge":{"name":"Recarga arcana","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"magic","effect":"energy","value":5},
 "mage_seal":{"name":"Selo de silencio","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"magic","effect":"drain_energy","value":3},
 "renegade_fangs":{"name":"Presas da noite","type":"attack","level":2,"cost":3,"hits":[12],"school":"physical","lifesteal":50},
 "renegade_hunger":{"name":"Fome insaciavel","type":"combo","level":3,"cost":5,"hits":[10,14],"school":"physical","lifesteal":50},
 "hunter_arrow":{"name":"Flecha perfurante","type":"attack","level":1,"cost":2,"hits":[8],"school":"physical","pierce":9},
 "hunter_disarm":{"name":"Armadilha de exaustao","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"heavy","effect":"drain_energy","value":4},
 "samurai_edge":{"name":"Corte de abertura","type":"combo","level":2,"cost":3,"hits":[8,9],"school":"physical","pierce":5},
 "samurai_patience":{"name":"Postura de espera","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"light","effect":"counter","value":15}
}


const DECK_SIZE = 20
const RARITY = {"strike":"common","heavy":"common","arcane":"common","fire":"common","guard":"common","double_cut":"rare","arcane_combo":"rare","riposte":"uncommon","dodge":"uncommon","ward":"uncommon","ambush":"rare","renewal":"uncommon","vengeance":"legendary","precision_cut":"uncommon","arcane_barrage":"epic","iron_guard":"rare","hunter_snare":"rare","blood_oath":"epic","samurai_flurry":"epic","warrior_bastion":"epic","last_stand":"legendary","shield_break":"rare","mana_echo":"uncommon","light_trap":"uncommon","physical_ward":"uncommon","siphon":"rare","warrior_crush":"rare","warrior_parry":"rare","mage_surge":"rare","mage_seal":"rare","renegade_fangs":"rare","renegade_hunger":"epic","hunter_arrow":"uncommon","hunter_disarm":"rare","samurai_edge":"rare","samurai_patience":"rare"}
const EXCLUSIVE = {"arcane_barrage":"mage","hunter_snare":"hunter","blood_oath":"renegade","samurai_flurry":"samurai","warrior_bastion":"warrior","warrior_crush":"warrior","warrior_parry":"warrior","mage_surge":"mage","mage_seal":"mage","renegade_fangs":"renegade","renegade_hunger":"renegade","hunter_arrow":"hunter","hunter_disarm":"hunter","samurai_edge":"samurai","samurai_patience":"samurai"}
const PRICES = {"common":100,"uncommon":250,"rare":500,"epic":1000,"legendary":2500}
const COPY_LIMITS = {"common":3,"uncommon":3,"rare":2,"epic":2,"legendary":1}
const RARITY_NAMES = {"common":"Comum","uncommon":"Incomum","rare":"Rara","epic":"Epica","legendary":"Lendaria"}
const DECKS = {"warrior":["strike","strike","strike","heavy","heavy","heavy","double_cut","double_cut","guard","guard","guard","renewal","renewal","riposte","riposte","dodge","dodge","vengeance","ambush","ward"],"mage":["arcane","arcane","arcane","fire","fire","fire","arcane_combo","arcane_combo","guard","guard","renewal","renewal","ward","ward","riposte","riposte","ambush","ambush","dodge","dodge"],"renegade":["strike","strike","heavy","heavy","arcane","arcane","fire","fire","double_cut","double_cut","guard","guard","renewal","renewal","riposte","riposte","ambush","ambush","vengeance","dodge"],"hunter":["strike","strike","strike","heavy","heavy","double_cut","double_cut","arcane","arcane","guard","guard","renewal","renewal","ambush","ambush","riposte","riposte","dodge","dodge","vengeance"],"samurai":["strike","strike","strike","heavy","heavy","heavy","double_cut","double_cut","guard","guard","renewal","renewal","riposte","riposte","dodge","dodge","ambush","ambush","vengeance","ward"]}

static func copy_limit(id: String) -> int:
 return int(COPY_LIMITS[RARITY[id]])

static func price(id: String) -> int:
 return int(PRICES[RARITY[id]])

static func allowed(id: String, hero: String) -> bool:
 return DATA.has(id) and (not EXCLUSIVE.has(id) or EXCLUSIVE[id]==hero)

# Colecao inicial compartilhada: o maior numero de copias necessario
# em qualquer baralho inicial, nunca a soma de todos os baralhos.
static func starter_collection() -> Dictionary:
 var result: Dictionary = {}
 for deck in DECKS.values():
  for id in deck:
   result[id] = maxi(int(result.get(id,0)),deck.count(id))
 return result

static func valid_deck(deck: Variant, hero: String, collection: Dictionary) -> bool:
 if not deck is Array or deck.size()!=DECK_SIZE or not DECKS.has(hero):
  return false
 var attacks: int = 0
 for id in deck:
  if not id is String or not allowed(id,hero):
   return false
  if deck.count(id)>mini(copy_limit(id),int(collection.get(id,0))):
   return false
  if DATA[id].type!="reaction":
   attacks += 1
 return attacks>=6

# Descricao compartilhada por loja, mao e inspecao; usa carta efetiva quando fornecida.
static func effect_text(card: Dictionary) -> String:
 if card.type=="reaction":
  var labels: Dictionary = {"shield":"Bloqueio","counter":"Contra-ataque","heal":"Cura","cancel":"Esquiva","energy":"Recupera energia","drain_energy":"Retira energia inimiga"}
  return str(labels[card.effect])+(" "+str(card.value) if card.effect!="cancel" else "")
 var hits: Array[String] = []
 for hit in card.hits:
  hits.append(str(hit))
 return "Dano "+" + ".join(hits)

static func describe(card: Dictionary) -> String:
 var result: String = effect_text(card)
 if card.type=="reaction":
  var triggers: Dictionary = {"attack":"qualquer ataque","heavy":"ataque nivel 2+","light":"ataque nivel 1","physical":"ataque fisico","magic":"ataque magico","combo":"combo","low_hp":"ataque com HP <= 1/3"}
  var duration: String = "ate ativar" if int(card.duration)==0 else "%d turno(s)" % int(card.duration)
  return result+" | "+str(triggers[card.trigger])+" | "+duration
 result += " | "+("Magico" if card.school=="magic" else "Fisico")
 if int(card.get("pierce",0))>0:
  result += " | Ignora ate %d de bloqueio" % int(card.pierce)
 if int(card.get("lifesteal",0))>0:
  result += " | Cura %d%% do dano real" % int(card.lifesteal)
 return result
