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
 "combo": {"name":"Contra-ataque", "cost":1,"kind":"combo","value":5,"desc":"5 de dano e 5 de bloqueio.","frame":"green","icon":"/warrior/special.png"}
}
const START = ["strike","strike","strike","strike","guard","guard","guard","guard","heavy","heal"]
const REWARDS = ["heavy","heal","draw","poison","fortify","quick","combo"]
