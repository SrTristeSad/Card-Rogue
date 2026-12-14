extends RefCounted
# Dados de cartas: custo, efeito e valor ficam separados da interface.
const DATA = {
 "strike": {"name":"Golpe", "cost":1,"kind":"attack","value":7,"desc":"Cause 7 de dano.","frame":"gold","icon":"/warrior/attack.png"},
 "guard": {"name":"Guarda", "cost":1,"kind":"block","value":6,"desc":"Ganhe 6 de bloqueio.","frame":"silver","icon":"/warrior/idle.png"},
 "heavy": {"name":"Investida", "cost":2,"kind":"attack","value":15,"desc":"Cause 15 de dano.","frame":"gold","icon":"/warrior/special.png"},
 "heal": {"name":"Folego", "cost":1,"kind":"heal","value":5,"desc":"Recupere 5 de vida.","frame":"green","icon":"/warrior/idle.png"},
 "draw": {"name":"Concentracao", "cost":0,"kind":"draw","value":2,"desc":"Compre 2 cartas.","frame":"purple","icon":"/wizard/idle.png"},
 "poison": {"name":"Ferida", "cost":1,"kind":"poison","value":4,"desc":"Aplique 4 de sangramento.","frame":"purple","icon":"/demon/attack.png"},
 "fortify": {"name":"Muralha", "cost":2,"kind":"block","value":15,"desc":"Ganhe 15 de bloqueio.","frame":"silver","icon":"/warrior/idle.png"},
 "quick": {"name":"Corte rapido", "cost":0,"kind":"attack","value":4,"desc":"Cause 4 de dano.","frame":"gold","icon":"/warrior/attack.png"},
 "combo": {"name":"Contra-ataque", "cost":1,"kind":"combo","value":5,"desc":"5 de dano e 5 de bloqueio.","frame":"green","icon":"/warrior/special.png"},
 "cleave": {"name":"Talho brutal","cost":2,"kind":"attack","value":19,"desc":"Cause 19 de dano.","frame":"gold","portrait":"heavy","hero":"warrior"},
 "shieldbash": {"name":"Golpe de escudo","cost":1,"kind":"combo","value":7,"desc":"7 de dano e 7 de bloqueio.","frame":"silver","portrait":"combo","hero":"warrior"},
 "sharpen": {"name":"Afiar","cost":1,"kind":"focus","value":6,"desc":"+6 de dano na proxima carta de dano direto.","frame":"gold","portrait":"strike","hero":"warrior"},
 "brace": {"name":"Postura firme","cost":1,"kind":"block_draw","value":5,"desc":"5 de bloqueio e compre 1 carta.","frame":"silver","portrait":"guard","hero":"warrior"},
 "arcane": {"name":"Raio arcano","cost":1,"kind":"pierce","value":7,"desc":"7 de dano ignorando escudo.","frame":"purple","portrait":"heavy","hero":"mage"},
 "hex": {"name":"Enfraquecer","cost":1,"kind":"weak","value":4,"desc":"Reduz em 4 cada golpe da proxima acao ofensiva.","frame":"purple","portrait":"poison","hero":"mage"},
 "bloodrite": {"name":"Rito de sangue","cost":2,"kind":"poison","value":8,"desc":"Aplique 8 de sangramento.","frame":"purple","portrait":"poison","hero":"mage"},
 "meditate": {"name":"Meditacao","cost":1,"kind":"focus","value":8,"desc":"+8 de dano na proxima carta de dano direto.","frame":"purple","portrait":"draw","hero":"mage"},
 "firstaid": {"name":"Primeiros socorros","cost":2,"kind":"heal","value":12,"desc":"Recupere 12 de vida.","frame":"green","portrait":"heal","hero":"neutral"},
 "feint": {"name":"Finta","cost":1,"kind":"attack_draw","value":5,"desc":"5 de dano e compre 1 carta.","frame":"gold","portrait":"quick","hero":"neutral"},
 "drain": {"name":"Drenagem","cost":1,"kind":"drain","value":6,"desc":"6 de dano. Cura metade do dano real.","frame":"green","portrait":"poison","hero":"renegade"},
 "rupture": {"name":"Ruptura","cost":1,"kind":"rupture","value":5,"desc":"5 dano. Consome ate 4 sangramentos: +2 dano por ponto.","frame":"gold","portrait":"heavy","hero":"renegade"},
 "bloodguard": {"name":"Guarda rubra","cost":1,"kind":"blood_guard","value":5,"desc":"5 bloqueio e 2 sangramentos.","frame":"silver","portrait":"guard","hero":"renegade"},
 "bloodclaw": {"name":"Garra rubra","cost":0,"kind":"poison","value":2,"desc":"Aplique 2 de sangramento.","frame":"purple","portrait":"quick","hero":"renegade"}
}
const START = ["strike","strike","strike","strike","guard","guard","guard","guard","heavy","heal"]
const REWARDS = ["heavy","heal","draw","poison","fortify","quick","combo"]

# Recompensas comuns continuam disponiveis aos dois herois.
const CLASS_REWARDS = {"warrior":["cleave","shieldbash","sharpen","brace"],"mage":["arcane","hex","bloodrite","meditate"],"renegade":["drain","rupture","bloodguard","bloodclaw"]}
const NEW_COMMON = ["firstaid","feint"]

static func rewards_for(hero: String) -> Array:
 var pool: Array = REWARDS.duplicate()
 pool.append_array(NEW_COMMON)
 pool.append_array(CLASS_REWARDS.get(hero,[]))
 return pool
