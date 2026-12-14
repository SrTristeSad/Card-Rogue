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
 "vengeance":{"name":"Vinganca","type":"reaction","level":3,"cost":4,"duration":0,"trigger":"low_hp","effect":"counter","value":22}
}

const DECKS = {
 "warrior":["strike","strike","strike","heavy","heavy","double_cut","guard","renewal","riposte","dodge","vengeance","ambush"],
 "mage":["arcane","arcane","arcane","fire","fire","arcane_combo","renewal","ward","ward","riposte","ambush","dodge"],
 "renegade":["strike","strike","heavy","arcane","fire","double_cut","renewal","riposte","riposte","ambush","vengeance","dodge"],
 "hunter":["strike","strike","strike","heavy","double_cut","arcane","renewal","ambush","ambush","riposte","dodge","vengeance"],
 "samurai":["strike","strike","heavy","heavy","double_cut","double_cut","renewal","riposte","riposte","dodge","dodge","vengeance"]
}
