extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const Champions = preload("res://scripts/duel/champions.gd")
const Campaign = preload("res://scripts/duel/campaign.gd")
const PAGE_SIZE = 6
const TYPES = ["all","attack","combo","action","reaction"]
const TYPE_NAMES = ["Todos os tipos","Ataques","Combos obrigatórios","Ações","Armadilhas"]
const RARITIES = ["all","common","uncommon","rare","epic","legendary"]
const RARITY_NAMES = ["Todas as raridades","Comum","Incomum","Rara","Épica","Lendária"]
const OWNERSHIP = ["all","owned","missing"]
const OWNERSHIP_NAMES = ["Coleção completa","Possuídas / materiais disponíveis","Faltam cartas / materiais"]
const CLASSES = ["all","warrior","mage","hunter","samurai","renegade"]
const CLASS_NAMES = ["Todos os campeões","Guerreiro","Mago","Caçadora","Samurai","Renegado"]

static func normalized(value: String) -> String:
 var result: String = value.to_lower().strip_edges()
 for group in ["aáàâãä","eéèêë","iíìîï","oóòôõö","uúùûü","cç"]:
  for i in range(1,group.length()):
   result = result.replace(group.substr(i,1),group.substr(0,1))
 return result

static func text_matches(value: String,query: String) -> bool:
 var term: String = normalized(query)
 # String.contains("") no Godot retorna false. Sem busca, aceite o filtro.
 return term.is_empty() or normalized(value).contains(term)

static func card_matches(id: String,filters: Dictionary,collection: Dictionary) -> bool:
 if not Catalog.DATA.has(id):
  return false
 var card: Dictionary = Catalog.DATA[id]
 var kind: String = str(filters.get("type","all"))
 if kind!="all" and (not Catalog.is_offensive(card) if kind=="attack" else card.type!=kind):
  return false
 var rarity: String = str(filters.get("rarity","all"))
 if rarity!="all" and Catalog.RARITY[id]!=rarity:
  return false
 var hero: String = str(filters.get("hero","all"))
 if hero!="all" and not Catalog.allowed(id,hero):
  return false
 var count: int = int(collection.get(id,0))
 var owned: String = str(filters.get("ownership","all"))
 if (owned=="owned" and count<=0) or (owned=="missing" and count>0):
  return false
 return text_matches(str(card.name)+" "+id,str(filters.get("query","")))

static func cards(filters: Dictionary,collection: Dictionary) -> Array[String]:
 var result: Array[String] = []
 for id in Catalog.DATA:
  if card_matches(id,filters,collection):
   result.append(str(id))
 return result

static func compatible_classes(recipe: Dictionary) -> Array[String]:
 var result: Array[String] = []
 for hero in Catalog.DECKS:
  if Catalog.allowed(str(recipe.first),str(hero)) and Catalog.allowed(str(recipe.second),str(hero)):
   result.append(str(hero))
 return result

static func materials_owned(recipe: Dictionary,collection: Dictionary) -> bool:
 return int(collection.get(recipe.first,0))>0 and int(collection.get(recipe.second,0))>0 and (not Catalog.requires_fusion_seal(str(recipe.first),str(recipe.second)) or int(collection.get(Catalog.fusion_activator_id(str(recipe.first),str(recipe.second)),0))>0)

static func recipe_matches(recipe: Dictionary,filters: Dictionary,collection: Dictionary) -> bool:
 var kind: String = str(filters.get("type","all"))
 var card: Dictionary = recipe.card
 if kind!="all" and (not Catalog.is_offensive(card) if kind=="attack" else card.type!=kind):
  return false
 var hero: String = str(filters.get("hero","all"))
 if hero!="all" and hero not in compatible_classes(recipe):
  return false
 var owned: String = str(filters.get("ownership","all"))
 var available: bool = materials_owned(recipe,collection)
 if (owned=="owned" and not available) or (owned=="missing" and available):
  return false
 return text_matches("%s %s %s %s %s" % [Catalog.DATA[recipe.first].name,Catalog.DATA[recipe.second].name,card.name,recipe.first,recipe.second],str(filters.get("query","")))

static func all_recipes() -> Array:
 return Catalog.deck_fusions(Catalog.DATA.keys())

static func recipes(all: Array,filters: Dictionary,collection: Dictionary) -> Array:
 var result: Array = []
 for recipe in all:
  if recipe_matches(recipe,filters,collection):
   result.append(recipe)
 return result

static func related(id: String,all: Array) -> Array:
 var result: Array = []
 for recipe in all:
  if recipe.first==id or recipe.second==id or id==Catalog.fusion_activator_id(str(recipe.first),str(recipe.second)):
   result.append(recipe)
 return result

# A loja vende todas as cartas, inclusive recompensas e exclusivas.
# O desbloqueio de classe restringe o uso no baralho, nao a compra.
static func sources(id: String,profile: Dictionary) -> Array[String]:
 var result: Array[String] = []
 if not Catalog.DATA.has(id):
  return result
 result.append("Loja de cartas: %d ouro por cópia (compra direta)." % Catalog.price(id))
 var starters: Dictionary = Catalog.new_account_collection()
 if starters.has(id):
  result.append("Coleção inicial compartilhada: %d cópia(s) no início de uma conta." % int(starters[id]))
 for tower in Champions.TOWER_REWARDS:
  if Champions.TOWER_REWARDS[tower]!=id:
   continue
  for step in range(Campaign.TOTAL):
   if Campaign.reward_tower(step)==int(tower) and Campaign.reward_floor(step)==3:
    result.append("Recompensa da torre %d: vitória no confronto %d da campanha.%s" % [tower,step+1," Já concedida." if tower in profile.get("tower_rewards",[]) else ""])
    break
 for step in Campaign.CHAPTER_CARD_REWARDS:
  if Campaign.CHAPTER_CARD_REWARDS[step]==id:
   result.append("Campanha: conclua o capítulo %d (%s), confronto %d." % [Campaign.chapter(step),Campaign.CHAPTERS[Campaign.chapter(step)-1],int(step)+1])
 for tower in Champions.CHALLENGE_REWARDS:
  if Champions.CHALLENGE_REWARDS[tower]==id:
   result.append("Desafio extra %d (após a história): %s%s" % [tower,Champions.CHALLENGE_RULES[tower]," Já concluído." if tower in profile.get("challenges",[]) else ""])
 return result

static func collection_count(collection: Dictionary) -> int:
 var count: int = 0
 for id in Catalog.DATA:
  if int(collection.get(id,0))>0:
   count += 1
 return count
