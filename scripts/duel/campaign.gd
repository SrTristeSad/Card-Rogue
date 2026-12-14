extends RefCounted
# A ordem e os textos pertencem a campanha, nao ao motor de combate.
const CHAPTERS = ["O sino da cripta","A forja do abismo","O pacto de sangue"]
const ROUTES = [
 ["goblin","skeleton","sentinel","boss"],
 ["mushroom","eye","acolyte","boss"],
 ["hunter","demon","blood","boss"]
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
 {"title":"Senhor do Sangue","intro":"O senhor oferece um pacto: entregue as chamas e torne-se seu aliado. O sino, a forja e a cidade dependem deste ultimo duelo.","after":"O pacto e desfeito. As chamas retornam aos seus pedestais, e o sino anuncia uma nova manha."}
]
const TOTAL = 12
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
