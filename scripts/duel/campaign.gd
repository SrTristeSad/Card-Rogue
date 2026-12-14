extends RefCounted
# A ordem e os textos pertencem a campanha, nao ao motor de combate.
const CHAPTERS = ["O sino da cripta","A forja do abismo","O pacto de sangue","A muralha sem rei","A coroa vazia"]
const ROUTES = [
 ["goblin","skeleton","sentinel","boss"],
 ["mushroom","eye","acolyte","boss"],
 ["hunter","demon","blood","boss"],
 ["hunter","sentinel","acolyte","boss"],
 ["eye","mushroom","demon","boss"]
]
const SCENES = [
 {"title":"O sino que nao tocou","intro":"O sino da cidade parou. Um goblin carrega a chave da cripta, arrancada do vigia. Recupere a chave antes que ele desapareca.","after":"Entre as moedas do goblin, a chave traz o selo de um antigo guardiao."},
 {"title":"Os mortos de guarda","intro":"A chave abre a cripta, mas os ossos dos vigias se erguem. Um esqueleto bloqueia a passagem para o sino.","after":"O esqueleto cai. Atraves da pedra, o sino pulsa como um coracao."},
 {"title":"A ordem esquecida","intro":"Uma sentinela ainda obedece a ultima ordem recebida: impedir que alguem alcance a cripta interna.","after":"A sentinela cede. A inscricao em seu escudo indica que o sino protege a cidade, nao os mortos."},
 {"title":"Guardiao da cripta","intro":"O guardiao absorveu a energia do sino. Quebre sua defesa e devolva a primeira chama ao pedestal.","after":"O sino toca novamente, mas uma fissura revela a forja que alimentava a corrupcao."},
 {"title":"Raizes de cinza","intro":"A forja subterranea esta coberta por fungos luminosos. Uma criatura protege a passagem, alimentando-se do calor roubado.","after":"As raizes se retraem. O ar volta a circular pelos tuneis."},
 {"title":"O olho da forja","intro":"Um olho arcano vigia as runas da forja. Cada pulso da criatura envia energia para uma torre distante.","after":"A luz das runas revela a direcao da energia: o santuario do sangue."},
 {"title":"O ultimo discipulo","intro":"Um acólito tenta manter a transferencia. Ele prefere esgotar sua energia a permitir que a forja se apague.","after":"Sem o acólito, o ritual perde estabilidade. O mestre precisa agir pessoalmente."},
 {"title":"Feiticeiro abissal","intro":"O feiticeiro oferece passagem em troca da chama recuperada. Sua magia pretende alimentar o santuario. Enfrente-o.","after":"A forja se apaga. Uma passagem para o santuario se abre."},
 {"title":"O cacador do selo","intro":"Um cacador errante foi contratado para recuperar as chamas. Ele prepara armadilhas antes de atacar.","after":"O contrato do cacador revela o nome de quem iniciou o ritual: o Senhor do Sangue."},
 {"title":"A porta do santuario","intro":"Um demonio guarda a ultima porta. Ele nao negocia; o ritual so precisa de mais uma chama.","after":"A porta se parte. O ritual ja comecou."},
 {"title":"O preco do ritual","intro":"Uma massa de sangue toma forma e tenta absorver sua vida. Ela e a ultima defesa antes do altar.","after":"O altar enfraquece. O senhor precisa sustentar o pacto sozinho."},
 {"title":"Senhor do Sangue","intro":"O senhor oferece um pacto: entregue as chamas e torne-se seu aliado. O sino, a forja e a cidade dependem deste ultimo duelo.","after":"O pacto e desfeito. As chamas retornam aos seus pedestais, e o sino anuncia uma nova manha."},
 {"title":"O mensageiro da muralha","intro":"O sino voltou a tocar, mas o mensageiro da capital chega com um selo partido. Um mercenário tenta tomar a carta antes que ela seja lida.","after":"A carta descreve um cerco à capital. O pacto de sangue era apenas uma distração.","profile":"hunter","name":"Capitão mercenário","hint":"Emboscadas e drenagem de energia","actor":"hunter","base_tower":3,"base_floor":0},
 {"title":"A ponte interditada","intro":"O capitão deixou homens na ponte. A sentinela de bronze impede a travessia enquanto os refugiados esperam do outro lado.","after":"A ponte é liberada. Os refugiados contam que a guarda real recebeu ordens de uma voz desconhecida.","profile":"sentinel","name":"Sentinela de bronze","hint":"Bloqueio físico e contra-ataque","actor":"warrior","base_tower":3,"base_floor":1},
 {"title":"As lanternas apagadas","intro":"Na estrada real, lanternas acendem sozinhas. Um acólito rouba a luz delas para esconder a entrada dos túneis da cidade.","after":"As lanternas revelam os túneis. Alguém está usando a própria defesa da capital contra seus moradores.","profile":"acolyte","name":"Arauto da noite","hint":"Controle de energia e magia persistente","actor":"wizard","base_tower":3,"base_floor":2},
 {"title":"A muralha sem rei","intro":"O comandante da muralha recebeu uma ordem falsa para deter o campeão. Seu escudo carrega o mesmo símbolo do pacto.","after":"Ao cair, o comandante entrega a ordem original. O selo real foi falsificado por alguém dentro do conselho.","profile":"boss","name":"Comandante de bronze","hint":"Defesa pesada e penetração","actor":"warrior","base_tower":1,"base_floor":3},
 {"title":"O conselho vazio","intro":"O salão do conselho está abandonado. Um olho arcano repete as vozes dos conselheiros para manter a ilusão de que ainda governam.","after":"A ilusão se desfaz. Os conselheiros foram levados para uma câmara abaixo do palácio.","profile":"eye","name":"Vigia de cristal","hint":"Magia ofensiva e recarga","actor":"eye","base_tower":3,"base_floor":0},
 {"title":"A prisão de raízes","intro":"Os prisioneiros estão presos por raízes que drenam seu vigor. Um fungo guarda o mecanismo que mantém as celas fechadas.","after":"As celas se abrem. Uma conselheira revela que o ritual servia para fabricar uma coroa sem dono.","profile":"mushroom","name":"Carcereiro das raízes","hint":"Cura e veneno","actor":"mushroom","base_tower":3,"base_floor":1},
 {"title":"O herdeiro de cinzas","intro":"Um demônio criado pelo ritual toma a forma de um falso herdeiro. Ele tenta destruir os documentos que provam a fraude.","after":"Os documentos sobrevivem. A coroa está na câmara do trono e o verdadeiro mentor aguarda o campeão.","profile":"demon","name":"Herdeiro de cinzas","hint":"Pressão ofensiva e sangramento","actor":"demon","base_tower":3,"base_floor":2},
 {"title":"A coroa partida","intro":"O regente usurpador ergue a coroa inacabada. Seu poder depende das chamas recuperadas; ele tenta arrancá-las do campeão.","after":"A coroa se parte. A capital é libertada, mas um fragmento desaparece pelo espelho do trono.","profile":"boss","name":"Regente da coroa vazia","hint":"Combos mágicos e controle de energia","actor":"wizard","base_tower":2,"base_floor":3}
]
const TOTAL = 20
const PROLOGUE_TOTAL = 12
static func chapter(step: int) -> int:
 return floori(float(clampi(step,0,TOTAL-1))/4.0)+1
static func floor_index(step: int) -> int:
 return clampi(step,0,TOTAL-1)%4
static func route(number: int) -> Array:
 if number<1 or number>ROUTES.size():
  return []
 return ROUTES[number-1].duplicate()
static func scene(step: int) -> Dictionary:
 if step<0 or step>=TOTAL:
  return {}
 return SCENES[step].duplicate()
static func next_challenge(done: Array) -> int:
 for number in range(1,4):
  if not done.has(number):
   return number
 return 0

# Recompensas originais das tres torres permanecem independentes da historia maior.
static func reward_tower(step: int) -> int:
 return chapter(step) if step<PROLOGUE_TOTAL else 0

static func reward_floor(step: int) -> int:
 return floor_index(step) if step<PROLOGUE_TOTAL else -1

static func arena(step: int) -> int:
 return [0,1,2,0,2][chapter(step)-1]

static func experience(step: int) -> int:
 return 65+step*9+(60 if floor_index(step)==3 else 0)

static func gold_bonus(step: int) -> int:
 return 20+step*4+(80 if floor_index(step)==3 else 0)
