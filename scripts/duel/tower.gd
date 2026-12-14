extends RefCounted
# Quatro encontros por torre: tres adversarios distintos e um chefe.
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
const Catalog = preload("res://scripts/duel/cards.gd")
const Champions = preload("res://scripts/duel/champions.gd")

static func route(tower: int, seed_value: int) -> Array:
 if tower<1 or tower>COUNT:
  return []
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var pool: Array = MONSTERS.keys()
 var result: Array = []
 for i in range(3):
  var index: int = rng.randi_range(0,pool.size()-1)
  result.append(pool.pop_at(index))
 result.append("boss")
 return result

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
 var deck: Array = Catalog.DECKS[template.deck].duplicate()
 # Chefes ganham cartas caracteristicas, sem mudar regras ou conhecer a mao rival.
 if id=="boss":
  var exclusive: String = "warrior_bastion" if tower==1 else ("arcane_barrage" if tower==2 else "blood_oath")
  for i in range(2):
   deck[i] = exclusive
 # Novas cartas aparecem gradualmente, sem modificar os baralhos iniciais dos jogadores.
 var options: Dictionary = {"warrior":["warrior_crush","warrior_parry"],"mage":["mage_surge","mage_seal"],"renegade":["renegade_fangs","renegade_hunger"],"hunter":["hunter_arrow","hunter_disarm"],"samurai":["samurai_edge","samurai_patience"]}
 if tower>=2 or level_value>=5:
  var extra: Array = options[template.deck]
  var used: int = 0
  for id_new in extra:
   var card: Dictionary = Catalog.DATA[id_new]
   for i in range(deck.size()-1,-1,-1):
    if deck[i] in extra:
     continue
    if (Catalog.DATA[deck[i]].type=="reaction")==(card.type=="reaction"):
     deck[i] = id_new
     used += 1
     break
   if tower==1 and used>=1:
    break
 return {"name":template.name,"hp":int(template.hp)+4*(tower-1)+floor_index,"deck":deck,"attributes":attrs}
