extends RefCounted
# A ordem e os textos pertencem a campanha, nao ao motor de combate.
const CHAPTERS = ["O sino da cripta","A forja do abismo","O pacto de sangue","A muralha sem rei","A coroa vazia","A cidade dos espelhos","O mosteiro das cinzas","O coracao da montanha","O limiar do vazio","A primeira coroa"]
const ROUTES = [["goblin","skeleton","sentinel","eye","goblin","boss"],["mushroom","eye","acolyte","sentinel","demon","boss"],["hunter","demon","blood","acolyte","hunter","boss"],["hunter","sentinel","acolyte","hunter","sentinel","hunter","acolyte","demon","demon","boss"],["eye","mushroom","demon","eye","acolyte","demon","hunter","eye","blood","boss"],["sentinel","goblin","eye","acolyte","goblin","sentinel","mushroom","sentinel","sentinel","boss"],["hunter","hunter","mushroom","mushroom","demon","acolyte","sentinel","eye","sentinel","boss"],["sentinel","eye","sentinel","eye","demon","hunter","eye","demon","demon","boss"],["hunter","acolyte","eye","acolyte","blood","sentinel","demon","blood","hunter","boss"],["sentinel","demon","eye","mushroom","acolyte","blood","acolyte","hunter","blood","boss"]]
const SCENES = [
 {"title":"O sino que nao tocou","intro":"O sino da cidade parou. Um goblin carrega a chave da cripta, arrancada do vigia. Recupere a chave antes que ele desapareca.","after":"Entre as moedas do goblin, a chave traz o selo de um antigo guardiao."},
 {"title":"Os mortos de guarda","intro":"A chave abre a cripta, mas os ossos dos vigias se erguem. Um esqueleto bloqueia a passagem para o sino.","after":"O esqueleto cai. Atraves da pedra, o sino pulsa como um coracao."},
 {"title":"A ordem esquecida","intro":"Uma sentinela ainda obedece a ultima ordem recebida: impedir que alguem alcance a cripta interna.","after":"A sentinela cede. A inscricao em seu escudo indica que o sino protege a cidade, nao os mortos."},
 {"title":"O corredor das inscrições","intro":"A inscrição do escudo aponta para um corredor sob o sino. Um olho arcano oculta a passagem com imagens dos antigos vigias.","after":"As imagens se desfazem e revelam o caminho até o pedestal.","profile":"eye","name":"Vigia das inscrições","hint":"Magia e recarga","actor":"eye","base_tower":1,"base_floor":2,"specialties":["action_mana"],"style":"control"},
 {"title":"A corda rompida","intro":"A corda do sino foi cortada. Um goblin tenta levar o último elo de bronze que permite restaurar o mecanismo.","after":"O elo é recuperado. O sino poderá voltar a tocar quando sua chama for devolvida.","profile":"goblin","name":"Ladrão do elo","hint":"Armadilhas e ataque preciso","actor":"goblin","base_tower":1,"base_floor":2,"specialties":["hunter_arrow"],"style":"trickster"},
 {"title":"Guardiao da cripta","intro":"O guardiao absorveu a energia do sino. Quebre sua defesa e devolva a primeira chama ao pedestal.","after":"O sino toca novamente, mas uma fissura revela a forja que alimentava a corrupcao."},
 {"title":"Raizes de cinza","intro":"A forja subterranea esta coberta por fungos luminosos. Uma criatura protege a passagem, alimentando-se do calor roubado.","after":"As raizes se retraem. O ar volta a circular pelos tuneis."},
 {"title":"O olho da forja","intro":"Um olho arcano vigia as runas da forja. Cada pulso da criatura envia energia para uma torre distante.","after":"A luz das runas revela a direcao da energia: o santuario do sangue."},
 {"title":"O ultimo discipulo","intro":"Um acólito tenta manter a transferencia. Ele prefere esgotar sua energia a permitir que a forja se apague.","after":"Sem o acólito, o ritual perde estabilidade. O mestre precisa agir pessoalmente."},
 {"title":"O canal de resfriamento","intro":"A transferência enfraqueceu, mas o calor da forja ameaça fechar o túnel. Um sentinela guarda a comporta que permite resfriá-lo.","after":"A comporta se abre. O túnel fica seguro para alcançar o feiticeiro.","profile":"sentinel","name":"Vigia da comporta","hint":"Defesa e contra-ataque","actor":"samurai","base_tower":2,"base_floor":2,"specialties":["samurai_patience"],"style":"defensive"},
 {"title":"O cadinho rachado","intro":"Um demônio tenta alimentar o cadinho com a energia restante. O campeão precisa impedir que o calor volte a sustentar a transferência.","after":"O cadinho esfria. Resta enfrentar o mestre da forja.","profile":"demon","name":"Guardião do cadinho","hint":"Golpes pesados e penetração","actor":"demon","base_tower":2,"base_floor":2,"specialties":["warrior_crush"],"style":"aggressive"},
 {"title":"Feiticeiro abissal","intro":"O feiticeiro oferece passagem em troca da chama recuperada. Sua magia pretende alimentar o santuario. Enfrente-o.","after":"A forja se apaga. Uma passagem para o santuario se abre."},
 {"title":"O cacador do selo","intro":"Um cacador errante foi contratado para recuperar as chamas. Ele prepara armadilhas antes de atacar.","after":"O contrato do cacador revela o nome de quem iniciou o ritual: o Senhor do Sangue."},
 {"title":"A porta do santuario","intro":"Um demonio guarda a ultima porta. Ele nao negocia; o ritual so precisa de mais uma chama.","after":"A porta se parte. O ritual ja comecou."},
 {"title":"O preco do ritual","intro":"Uma massa de sangue toma forma e tenta absorver sua vida. Ela e a ultima defesa antes do altar.","after":"O altar enfraquece. O senhor precisa sustentar o pacto sozinho."},
 {"title":"As velas do pacto","intro":"O altar enfraquecido ainda é sustentado por velas rituais. Um acólito tenta reacendê-las para estabilizar a última defesa.","after":"As velas se apagam. O pacto perde sua fonte auxiliar.","profile":"acolyte","name":"Acólito das velas","hint":"Magia e recarga","actor":"wizard","base_tower":3,"base_floor":2,"specialties":["mage_surge"],"style":"control"},
 {"title":"A última testemunha","intro":"Um caçador guarda a passagem para o altar e protege os registros do pacto. Os registros podem revelar a origem do ritual.","after":"Os registros sobrevivem. O senhor terá de defender o altar sozinho.","profile":"hunter","name":"Vigia dos registros","hint":"Ataques precisos e armadilhas","actor":"hunter","base_tower":3,"base_floor":2,"specialties":["hunter_arrow"],"style":"trickster"},
 {"title":"Senhor do Sangue","intro":"O senhor oferece um pacto: entregue as chamas e torne-se seu aliado. O sino, a forja e a cidade dependem deste ultimo duelo.","after":"O pacto e desfeito. As chamas retornam aos seus pedestais, e o sino anuncia uma nova manha."},
 {"title":"O mensageiro da muralha","intro":"O sino voltou a tocar, mas o mensageiro da capital chega com um selo partido. Um mercenário tenta tomar a carta antes que ela seja lida.","after":"A carta descreve um cerco à capital. O pacto de sangue era apenas uma distração.","profile":"hunter","name":"Capitão mercenário","hint":"Emboscadas e drenagem de energia","actor":"hunter","base_tower":3,"base_floor":0},
 {"title":"A ponte interditada","intro":"O capitão deixou homens na ponte. A sentinela de bronze impede a travessia enquanto os refugiados esperam do outro lado.","after":"A ponte é liberada. Os refugiados contam que a guarda real recebeu ordens de uma voz desconhecida.","profile":"sentinel","name":"Sentinela de bronze","hint":"Bloqueio físico e contra-ataque","actor":"warrior","base_tower":3,"base_floor":1},
 {"title":"As lanternas apagadas","intro":"Na estrada real, lanternas acendem sozinhas. Um acólito rouba a luz delas para esconder a entrada dos túneis da cidade.","after":"As lanternas revelam os túneis. Alguém está usando a própria defesa da capital contra seus moradores.","profile":"acolyte","name":"Arauto da noite","hint":"Controle de energia e magia persistente","actor":"wizard","base_tower":3,"base_floor":2},
 {"title":"O túnel dos refugiados","intro":"As lanternas revelam um túnel, mas um caçador contratado vigia a saída. Os refugiados precisam atravessar antes que a guarda feche a passagem.","after":"Os refugiados alcançam o pátio da muralha. Uma família entrega a chave do portão lateral.","profile":"hunter","name":"Vigia do túnel","hint":"Veneno e desarme","actor":"hunter","base_tower":3,"base_floor":1,"specialties":["hunter_venom","hunter_discover"],"style":"trickster"},
 {"title":"O portão lateral","intro":"A chave abre o portão lateral, onde um guarda de bronze tenta confiscar a carta do mensageiro. O campeão precisa preservar a prova do cerco.","after":"A carta permanece intacta. A guarda abre passagem até o comandante da muralha.","profile":"sentinel","name":"Guarda do portão","hint":"Combos e redução de dano","actor":"samurai","base_tower":3,"base_floor":2,"specialties":["samurai_tri_cut","samurai_flow"],"style":"defensive"},
 {"title":"O depósito da guarnição","intro":"A passagem aberta pelo guarda conduz a um depósito de mantimentos. Um mercenário tomou as reservas destinadas aos refugiados e exige a carta como pagamento.","after":"Os mantimentos são devolvidos aos civis. O caminho para os sinos de emergência fica livre.","profile":"hunter","name":"Saqueador da guarnição","hint":"Ataques precisos e veneno","actor":"hunter","base_tower":3,"base_floor":2,"specialties":["hunter_venom_ambush","hunter_bitter_trap"],"style":"trickster"},
 {"title":"O pátio dos sinos","intro":"O caminho até o comandante atravessa um pátio onde os sinos de emergência foram silenciados. Um acólito tenta impedir que o aviso alcance a população.","after":"O sinal é restabelecido. Os civis se afastam da muralha antes da batalha.","profile":"acolyte","name":"Sabotador dos sinos","hint":"Magia e controle de energia","actor":"wizard","base_tower":3,"base_floor":1,"specialties":["mage_emberstorm","mage_unbind"],"style":"control"},
 {"title":"A bandeira falsa","intro":"Um oficial ergue a bandeira falsificada e ordena que os últimos guardas ataquem. Sua derrota pode evitar que a guarnição inteira seja arrastada para o combate.","after":"A bandeira cai. Os guardas recuam e deixam o campeão chegar ao comandante.","profile":"demon","name":"Porta-estandarte usurpador","hint":"Penetração e defesa física","actor":"warrior","base_tower":3,"base_floor":2,"specialties":["warrior_breaker","warrior_wall"],"style":"defensive"},
 {"title":"O posto da ordem real","intro":"A bandeira falsa caiu. Um oficial ainda protege o registro de ordens que permite ao comandante mobilizar os guardas contra os habitantes.","after":"O registro é apreendido. A guarnição reconhece que nenhuma nova ordem pode ser emitida até que a fraude seja esclarecida.","profile":"demon","name":"Oficial do registro","hint":"Penetração e defesa","actor":"warrior","base_tower":3,"base_floor":2,"specialties":["warrior_iron_march","warrior_hold_line"],"style":"defensive"},
 {"title":"A muralha sem rei","intro":"O comandante da muralha recebeu uma ordem falsa para deter o campeão. Seu escudo carrega o mesmo símbolo do pacto.","after":"Ao cair, o comandante entrega a ordem original. O selo real foi falsificado por alguém dentro do conselho.","profile":"boss","name":"Comandante de bronze","hint":"Defesa pesada e penetração","actor":"warrior","base_tower":1,"base_floor":3},
 {"title":"O conselho vazio","intro":"O salão do conselho está abandonado. Um olho arcano repete as vozes dos conselheiros para manter a ilusão de que ainda governam.","after":"A ilusão se desfaz. Os conselheiros foram levados para uma câmara abaixo do palácio.","profile":"eye","name":"Vigia de cristal","hint":"Magia ofensiva e recarga","actor":"eye","base_tower":3,"base_floor":0},
 {"title":"A prisão de raízes","intro":"Os prisioneiros estão presos por raízes que drenam seu vigor. Um fungo guarda o mecanismo que mantém as celas fechadas.","after":"As celas se abrem. Uma conselheira revela que o ritual servia para fabricar uma coroa sem dono.","profile":"mushroom","name":"Carcereiro das raízes","hint":"Cura e veneno","actor":"mushroom","base_tower":3,"base_floor":1},
 {"title":"O herdeiro de cinzas","intro":"Um demônio criado pelo ritual toma a forma de um falso herdeiro. Ele tenta destruir os documentos que provam a fraude.","after":"Os documentos sobrevivem. A coroa está na câmara do trono e o verdadeiro mentor aguarda o campeão.","profile":"demon","name":"Herdeiro de cinzas","hint":"Pressão ofensiva e sangramento","actor":"demon","base_tower":3,"base_floor":2},
 {"title":"A prensa dos decretos","intro":"Os documentos recuperados revelam uma oficina onde decretos falsos são copiados. Um olho de cristal tenta destruir a matriz do selo real.","after":"A matriz sobrevive e pode ser comparada às ordens falsificadas. Os documentos seguem para os conselheiros.","profile":"eye","name":"Vigia da prensa","hint":"Combos mágicos e remoção de reações","actor":"eye","base_tower":3,"base_floor":2,"specialties":["mage_shattered_prism","mage_restoring_seal"],"style":"control"},
 {"title":"A escadaria dos arquivos","intro":"Os documentos da fraude precisam chegar aos conselheiros. Um acólito intercepta a escadaria e tenta queimar os registros do palácio.","after":"Os documentos são preservados. A escadaria dá acesso à galeria que protege a câmara do trono.","profile":"acolyte","name":"Incendiário dos arquivos","hint":"Queimadura e purificação","actor":"wizard","base_tower":3,"base_floor":1,"specialties":["mage_emberstorm","mage_purify"],"style":"control"},
 {"title":"A galeria das insígnias","intro":"Um capitão corrompido guarda as insígnias reais. Sem elas, os conselheiros não conseguem provar que o regente usurpou o poder.","after":"As insígnias retornam aos conselheiros. O último corredor para o trono fica livre.","profile":"demon","name":"Capitão das insígnias","hint":"Penetração e defesa física","actor":"warrior","base_tower":3,"base_floor":2,"specialties":["warrior_breaker","warrior_wall"],"style":"defensive"},
 {"title":"O corredor dos escribas","intro":"Os conselheiros enviam escribas para registrar a fraude. Um caçador tenta apreender as insígnias antes que a prova seja tornada pública.","after":"As provas são copiadas e protegidas. O caminho para o trono permanece aberto.","profile":"hunter","name":"Caçador de testemunhas","hint":"Veneno e armadilhas","actor":"hunter","base_tower":3,"base_floor":1,"specialties":["hunter_venom","hunter_tripwire"],"style":"trickster"},
 {"title":"O selo da antecâmara","intro":"O usurpador encerra a antecâmara com um selo arcano. Um olho de cristal sustenta a barreira enquanto o regente prepara a coroa.","after":"O selo se rompe. A câmara do trono fica exposta.","profile":"eye","name":"Olho da antecâmara","hint":"Magia e purificação","actor":"eye","base_tower":3,"base_floor":2,"specialties":["mage_emberstorm","mage_purify"],"style":"control"},
 {"title":"O relicário do regente","intro":"Atrás do selo rompido, um relicário acumula fragmentos de energia para a coroa inacabada. Uma criatura de sangue tenta absorver essa reserva antes da chegada ao trono.","after":"O relicário é esvaziado. O regente não poderá reforçar a coroa usando a energia armazenada.","profile":"blood","name":"Custódio do relicário","hint":"Roubo de vida e recuperação","actor":"blood","base_tower":3,"base_floor":2,"specialties":["renegade_void_reap","renegade_last_blood"],"style":"sustain"},
 {"title":"A coroa partida","intro":"O regente usurpador ergue a coroa inacabada. Seu poder depende das chamas recuperadas; ele tenta arrancá-las do campeão.","after":"A coroa se parte. A capital é libertada, mas um fragmento desaparece pelo espelho do trono.","profile":"boss","name":"Regente da coroa vazia","hint":"Combos mágicos e controle de energia","actor":"wizard","base_tower":2,"base_floor":3},
 {"title":"O outro lado do espelho","intro":"O fragmento da coroa atravessou o espelho. Do outro lado, um samurai sem reflexo guarda a única saída. Ele reconhece a coroa como a chave de sua prisão.","after":"O guardião recupera o reflexo e indica a cidade invertida, onde a coroa foi levada.","profile":"sentinel","name":"Guardião sem reflexo","hint":"Combo e concentração","actor":"samurai","base_tower":3,"base_floor":0,"specialties":["samurai_tri_cut","samurai_meditation"]},
 {"title":"A rua das máscaras","intro":"Nas ruas invertidas, um goblin negocia máscaras roubadas dos moradores. Uma delas pertence ao conselheiro que falsificou o selo.","after":"O campeão encontra o rosto do conselheiro gravado na máscara. Ele entrou no palácio dos espelhos antes do regente.","profile":"goblin","name":"Mercador de máscaras","hint":"Armadilhas e veneno","actor":"goblin","base_tower":3,"base_floor":1,"specialties":["hunter_venom","hunter_antidote"]},
 {"title":"O arquivo dos reflexos","intro":"Uma vigia arcana protege os registros de todas as coroas criadas. O fragmento desaparecido corresponde à primeira delas.","after":"Os registros revelam que o pacto, a forja e a fraude foram tentativas de libertar a mesma entidade.","profile":"eye","name":"Arquivista de cristal","hint":"Brasas e recarga","actor":"eye","base_tower":3,"base_floor":2,"specialties":["mage_emberstorm","action_mana"]},
 {"title":"A praça dos nomes perdidos","intro":"Os registros descrevem moradores que perderam o nome ao atravessar o espelho. Um acólito guarda as inscrições que permitem identificar os reflexos.","after":"As inscrições são recuperadas. Os reflexos libertados poderão reencontrar seus donos.","profile":"acolyte","name":"Guardião dos nomes","hint":"Magia e recuperação de energia","actor":"wizard","base_tower":3,"base_floor":2,"specialties":["mage_arcane_harvest","mage_ward_cleanse"],"style":"control"},
 {"title":"O corredor dos rostos","intro":"Os registros apontam para um espelho que liga as coroas. Um goblin coleciona os reflexos das pessoas que tentam alcançar o corredor.","after":"Os reflexos são libertados. Eles indicam a chave que mantém o espelho protegido.","profile":"goblin","name":"Colecionador de reflexos","hint":"Armadilhas e desgaste","actor":"goblin","base_tower":3,"base_floor":1,"specialties":["hunter_venom","hunter_tripwire"],"style":"trickster"},
 {"title":"A chave invertida","intro":"Um sentinela sem rosto protege a chave do espelho. Ele tenta impedir que os reflexos libertados alcancem a saída.","after":"A chave abre a sala do carcereiro. Os reflexos poderão voltar quando o espelho for destruído.","profile":"sentinel","name":"Sentinela da chave","hint":"Contra-ataques e combos","actor":"samurai","base_tower":3,"base_floor":2,"specialties":["samurai_tri_cut","samurai_return"],"style":"counter"},
 {"title":"A sala dos reflexos presos","intro":"A chave abre uma sala de espelhos menores. Um fungo corrompido mantém os reflexos dos moradores presos em suas raízes.","after":"As raízes cedem, libertando os reflexos para que possam voltar quando o espelho central for destruído.","profile":"mushroom","name":"Raiz dos reflexos","hint":"Roubo de vida e recuperação","actor":"mushroom","base_tower":3,"base_floor":1,"specialties":["renegade_reap","renegade_ritual"],"style":"sustain"},
 {"title":"A última fechadura","intro":"Um guardião de lâminas protege a última fechadura do carcereiro. Ele reconhece a chave, mas ainda responde ao comando da entidade.","after":"A última fechadura se abre. Nada mais separa o campeão do espelho central.","profile":"sentinel","name":"Vigia da fechadura","hint":"Combos e contra-ataque","actor":"samurai","base_tower":3,"base_floor":1,"specialties":["samurai_tri_cut","samurai_return"],"style":"counter"},
 {"title":"O pedestal das imagens","intro":"A última fechadura se abriu, mas um guardião de lâminas protege o pedestal que mantém o espelho central suspenso.","after":"O pedestal fica acessível. A ligação entre as coroas poderá ser rompida quando o carcereiro cair.","profile":"sentinel","name":"Guardião do pedestal","hint":"Combos e concentração","actor":"samurai","base_tower":3,"base_floor":2,"specialties":["samurai_echo_blade","samurai_steel_discipline"],"style":"counter"},
 {"title":"O espelho partido","intro":"A entidade usa um feiticeiro como carcereiro. Ao destruir o espelho, o campeão poderá impedir a passagem das demais coroas.","after":"O espelho se quebra. Um mapa gravado no verso mostra o local onde a primeira coroa foi forjada: o mosteiro das cinzas.","profile":"boss","name":"Carcereiro do espelho","hint":"Purificação e magia ofensiva","actor":"wizard","base_tower":2,"base_floor":3,"specialties":["mage_emberstorm","mage_purify"]},
 {"title":"O portão das cinzas","intro":"O mosteiro está cercado por um capitão que protege a ordem responsável pelas coroas. Ele tenta queimar o mapa antes que os portões sejam abertos.","after":"O mapa sobrevive. O capitão deixa cair uma ordem de evacuação: os monges foram abandonados.","profile":"hunter","name":"Capitão das cinzas","hint":"Penetração e antídoto","actor":"hunter","base_tower":3,"base_floor":0,"specialties":["hunter_venom","hunter_antidote"]},
 {"title":"O sino dos ausentes","intro":"A ordem de evacuação indica o campanário como ponto de reunião. Um caçador vigia o sino para impedir que os monges dispersos sejam avisados.","after":"O sinal de retirada ecoa pelo mosteiro. Os monges escondidos podem alcançar a saída.","profile":"hunter","name":"Vigia do campanário","hint":"Veneno e armadilhas","actor":"hunter","base_tower":3,"base_floor":1,"specialties":["hunter_venom","hunter_tripwire"],"style":"trickster"},
 {"title":"O claustro envenenado","intro":"Os monges deixaram plantas medicinais no claustro. Um fungo corrompido transformou o jardim em uma prisão de veneno.","after":"Com as raízes cortadas, o caminho para a oficina é liberado. As anotações dos monges explicam como selar a primeira coroa.","profile":"mushroom","name":"Jardineiro corrompido","hint":"Roubo de vida e cura","actor":"mushroom","base_tower":3,"base_floor":1,"specialties":["renegade_reap","renegade_ritual"]},
 {"title":"O armário dos antídotos","intro":"As plantas do claustro foram recuperadas, mas um fungo ocupa a despensa dos remédios. As reservas são necessárias para atender os monges intoxicados.","after":"Os antídotos são recuperados e entregues aos monges. A passagem para a oficina permanece livre.","profile":"mushroom","name":"Fungo da despensa","hint":"Regeneração e roubo de vida","actor":"mushroom","base_tower":3,"base_floor":2,"specialties":["renegade_blood_return","field_salve"],"style":"sustain"},
 {"title":"O carrasco da ordem","intro":"O carrasco guarda a oficina. Ele recebeu a missão de destruir a fórmula do selo, mesmo que isso condene os últimos monges.","after":"A fórmula é recuperada. Para funcionar, ela precisa da chama que o prior mantém em seu altar.","profile":"demon","name":"Carrasco das cinzas","hint":"Ruptura de armadura e foco","actor":"demon","base_tower":3,"base_floor":2,"specialties":["warrior_breaker","warrior_rally"]},
 {"title":"A enfermaria fechada","intro":"O carrasco deixou monges feridos na enfermaria. Um acólito vigia a saída e tenta destruir a fórmula recuperada.","after":"Os monges escapam e revelam a entrada do altar.","profile":"acolyte","name":"Vigia da enfermaria","hint":"Queimadura e purificação","actor":"wizard","base_tower":3,"base_floor":1,"specialties":["mage_emberstorm","mage_purify"],"style":"control"},
 {"title":"O incensário do prior","intro":"Um sentinela protege o incensário que alimenta a chama do altar. Interrompa sua vigília antes que o prior consuma a chama.","after":"O incensário se apaga e o altar fica acessível.","profile":"sentinel","name":"Guardião do incensário","hint":"Combos e contra-ataque","actor":"samurai","base_tower":3,"base_floor":2,"specialties":["samurai_tri_cut","samurai_return"],"style":"counter"},
 {"title":"As velas do altar","intro":"O incensário está apagado, mas um olho arcano protege o círculo de velas que conduz a energia ao prior. É preciso atravessar o círculo sem perder a fórmula.","after":"O círculo se desfaz. A chama do altar já não pode alimentar novas velas.","profile":"eye","name":"Custódio das velas","hint":"Magia e anulação","actor":"eye","base_tower":3,"base_floor":1,"specialties":["mage_emberstorm","mage_nullify"],"style":"control"},
 {"title":"O pedestal da chama","intro":"O círculo de velas se apagou, mas um sentinela protege o pedestal pelo qual o prior recebe a chama restante.","after":"O pedestal fica isolado. A fórmula poderá ser aplicada sem que a chama seja desviada.","profile":"sentinel","name":"Vigia do pedestal","hint":"Combos e concentração","actor":"samurai","base_tower":3,"base_floor":2,"specialties":["samurai_echo_blade","samurai_steel_discipline"],"style":"counter"},
 {"title":"O prior sem rosto","intro":"O prior deseja usar a coroa para restaurar sua ordem. O campeão precisa impedir que ele consuma a última chama.","after":"O selo é restaurado e o prior perde o poder. A primeira coroa, porém, já foi enviada ao coração da montanha.","profile":"boss","name":"Prior das cinzas","hint":"Ceifa rubra e recuperação","actor":"demon","base_tower":3,"base_floor":3,"specialties":["renegade_reap","renegade_ritual"]},
 {"title":"A passagem soterrada","intro":"A fórmula dos monges indica uma passagem sob a montanha. Um vigia de pedra guarda a entrada e tenta destruir o selo antes que o campeão alcance a coroa.","after":"O vigia cai e a passagem revela um túnel de mineração abandonado.","profile":"sentinel","name":"Vigia da passagem","hint":"Redução de dano e combos","actor":"samurai","base_tower":3,"base_floor":0,"specialties":["samurai_tri_cut","samurai_flow"],"style":"defensive"},
 {"title":"O veio de cristal","intro":"Cristais espalhados pelo túnel alimentam um olho arcano. A criatura bloqueia a ponte que leva à câmara das máquinas.","after":"A ponte permanece intacta. As máquinas convertem a energia da coroa em pulsações que atravessam a montanha.","profile":"eye","name":"Olho da montanha","hint":"Magia, recarga e anulação","actor":"eye","base_tower":3,"base_floor":1,"specialties":["mage_emberstorm","mage_nullify"],"style":"control"},
 {"title":"O elevador dos mineiros","intro":"As pulsações da montanha mantêm um elevador suspenso. Um sentinela impede que os mineiros sejam alcançados pela plataforma.","after":"O elevador desce até o nível da máquina. Uma rota de evacuação fica disponível.","profile":"sentinel","name":"Guardião do elevador","hint":"Combos e defesa","actor":"samurai","base_tower":3,"base_floor":1,"specialties":["samurai_tri_cut","samurai_flow"],"style":"defensive"},
 {"title":"O reservatório das máquinas","intro":"A plataforma está disponível, mas um olho de cristal mantém o reservatório carregado para impedir a evacuação dos mineiros.","after":"A reserva é isolada sem destruir a estrutura. O campeão pode alcançar a máquina de selos.","profile":"eye","name":"Olho do reservatório","hint":"Combos mágicos e cura","actor":"eye","base_tower":3,"base_floor":2,"specialties":["mage_shattered_prism","mage_restoring_seal"],"style":"control"},
 {"title":"A máquina de selos","intro":"Um demônio mantém as engrenagens em movimento. Destruir a máquina sem recuperar a coroa condenaria os mineiros presos abaixo.","after":"Com o mecanismo parado, os mineiros escapam e entregam a chave da câmara central.","profile":"demon","name":"Guardião das engrenagens","hint":"Penetração e bloqueio físico","actor":"demon","base_tower":3,"base_floor":2,"specialties":["warrior_breaker","warrior_wall"],"style":"defensive"},
 {"title":"Os trilhos partidos","intro":"Os mineiros apontam um desvio nos trilhos. Um caçador contratado guarda a alavanca que abre o caminho para a câmara central.","after":"A alavanca libera o desvio e os mineiros alcançam a saída.","profile":"hunter","name":"Vigia dos trilhos","hint":"Veneno e desarme","actor":"hunter","base_tower":3,"base_floor":1,"specialties":["hunter_venom","hunter_discover"],"style":"trickster"},
 {"title":"A câmara de pressão","intro":"Um olho arcano mantém a pressão das máquinas mesmo após sua parada. A chave dos mineiros permite alcançar a válvula.","after":"A pressão cai e a armadura do mestre perde sua fonte auxiliar.","profile":"eye","name":"Regulador de cristal","hint":"Magia e anulação","actor":"eye","base_tower":3,"base_floor":2,"specialties":["mage_emberstorm","mage_nullify"],"style":"control"},
 {"title":"A válvula de retorno","intro":"Com a pressão reduzida, um demônio tenta reabrir a válvula e restaurar a alimentação da armadura.","after":"A válvula permanece fechada. O mestre das máquinas terá de sustentar a armadura com a coroa.","profile":"demon","name":"Operador corrompido","hint":"Ruptura e defesa física","actor":"demon","base_tower":3,"base_floor":1,"specialties":["warrior_breaker","warrior_wall"],"style":"defensive"},
 {"title":"O contrapeso da armadura","intro":"Com a válvula fechada, um operador protege o contrapeso que liga a armadura à máquina. Ele tenta acionar o mecanismo de emergência.","after":"O contrapeso é imobilizado. A armadura não poderá voltar a receber energia externa.","profile":"demon","name":"Vigia do contrapeso","hint":"Penetração e defesa física","actor":"warrior","base_tower":3,"base_floor":2,"specialties":["warrior_iron_march","warrior_hold_line"],"style":"defensive"},
 {"title":"O coração da montanha","intro":"O mestre das máquinas encaixou a primeira coroa em uma armadura. O campeão precisa recuperar o artefato antes que a energia rompa o selo.","after":"A armadura se desfaz. A coroa é recuperada, mas a energia acumulada abre uma passagem para o lugar onde a entidade está aprisionada.","profile":"boss","name":"Colosso da montanha","hint":"Defesa pesada e ruptura","actor":"warrior","base_tower":1,"base_floor":3,"specialties":["warrior_breaker","warrior_deflect"],"style":"defensive"},
 {"title":"O limiar do vazio","intro":"Além da passagem, um caçador guarda o caminho de volta. Ele acredita que libertar a entidade é a única maneira de restaurar sua terra perdida.","after":"O caçador perde o contrato que o prendia. Ele revela que a entidade precisa de um portador para atravessar o selo.","profile":"hunter","name":"Caçador do limiar","hint":"Veneno e desarme","actor":"hunter","base_tower":3,"base_floor":0,"specialties":["hunter_venom","hunter_discover"],"style":"trickster"},
 {"title":"A memória roubada","intro":"Um acólito repete as palavras dos antigos portadores. Ele tenta apagar da coroa a fórmula recuperada no mosteiro.","after":"A fórmula resiste. O campeão descobre que os portadores anteriores foram consumidos pelo mesmo pacto.","profile":"acolyte","name":"Arauto das memórias","hint":"Controle mágico e desarme","actor":"wizard","base_tower":3,"base_floor":1,"specialties":["mage_emberstorm","mage_unbind"],"style":"control"},
 {"title":"A biblioteca do pacto","intro":"A fórmula preservada revela uma biblioteca de contratos. Um olho arcano tenta apagar as páginas que descrevem o destino dos portadores.","after":"As páginas sobrevivem. O campeão reconhece os restos dos portadores antes de alcançar a prisão.","profile":"eye","name":"Arquivista do vazio","hint":"Magia e purificação","actor":"eye","base_tower":3,"base_floor":1,"specialties":["mage_emberstorm","mage_purify"],"style":"control"},
 {"title":"O arquivo das assinaturas","intro":"As páginas preservadas revelam um registro de contratos que ainda retém os nomes dos antigos portadores. Um acólito tenta apagar as assinaturas.","after":"Os nomes são preservados. O campeão pode distinguir os antigos portadores das ilusões da entidade.","profile":"acolyte","name":"Escriba dos contratos","hint":"Magia e purificação","actor":"wizard","base_tower":3,"base_floor":2,"specialties":["mage_arcane_harvest","mage_ward_cleanse"],"style":"control"},
 {"title":"O último portador","intro":"Uma criatura feita dos restos de antigos portadores protege a prisão. Sua força cresce ao absorver a vida de quem a enfrenta.","after":"A criatura se dissolve e deixa o selo exposto. Resta impedir a entidade de tomar a primeira coroa.","profile":"blood","name":"Eco dos portadores","hint":"Roubo de vida e recuperação","actor":"blood","base_tower":3,"base_floor":2,"specialties":["renegade_reap","renegade_resolve"],"style":"sustain"},
 {"title":"O caminho das vozes","intro":"Os ecos dos portadores apontam para a saída, mas um sentinela repete a ordem que os manteve presos.","after":"A ordem se desfaz e as vozes revelam o caminho até a porta.","profile":"sentinel","name":"Vigia dos ecos","hint":"Combos e redução de dano","actor":"samurai","base_tower":3,"base_floor":1,"specialties":["samurai_tri_cut","samurai_flow"],"style":"defensive"},
 {"title":"O contrato quebrado","intro":"Um demônio recolhe os restos dos contratos para reforçar a prisão. Ele tenta arrancar a fórmula da coroa.","after":"Os contratos se desfazem e a passagem para o carcereiro fica exposta.","profile":"demon","name":"Executor dos contratos","hint":"Ruptura e bloqueio","actor":"demon","base_tower":3,"base_floor":2,"specialties":["warrior_breaker","warrior_wall"],"style":"defensive"},
 {"title":"A corrente da porta","intro":"Os contratos foram destruídos, mas uma criatura de sangue mantém a corrente que sustenta a porta aberta.","after":"A corrente se rompe. O carcereiro perde o mecanismo que mantinha a passagem aberta.","profile":"blood","name":"Guardião da corrente","hint":"Roubo de vida e resistência","actor":"blood","base_tower":3,"base_floor":1,"specialties":["renegade_reap","renegade_resolve"],"style":"sustain"},
 {"title":"A âncora do limiar","intro":"A corrente foi rompida, mas um caçador mantém a âncora que impede a porta de se mover. Sua missão é proteger a última rota de fuga da entidade.","after":"A âncora é retirada. A porta poderá ser fechada quando o carcereiro for derrotado.","profile":"hunter","name":"Vigia da âncora","hint":"Veneno e drenagem","actor":"hunter","base_tower":3,"base_floor":2,"specialties":["hunter_venom_ambush","hunter_bitter_trap"],"style":"trickster"},
 {"title":"A porta sem luz","intro":"O carcereiro do vazio tenta abrir a prisão usando a energia restante. O campeão deve manter a coroa longe dele até conseguir fechar a passagem.","after":"A porta se fecha parcialmente. A entidade recua para o núcleo da prisão, onde a fórmula deverá ser aplicada pela última vez.","profile":"boss","name":"Carcereiro do vazio","hint":"Combos mágicos e purificação","actor":"wizard","base_tower":2,"base_floor":3,"specialties":["mage_emberstorm","mage_purify"],"style":"control"},
 {"title":"As quatro marcas","intro":"A fórmula exige que as marcas da prisão sejam alinhadas. Um sentinela protege a primeira inscrição e não permite que a coroa se aproxime.","after":"A primeira marca se acende. O sentinela baixa a lâmina e indica a inscrição seguinte.","profile":"sentinel","name":"Sentinela do selo","hint":"Combos, redução de dano e contra-ataque","actor":"samurai","base_tower":3,"base_floor":0,"specialties":["samurai_tri_cut","samurai_flow","samurai_return"],"style":"counter"},
 {"title":"O círculo de bronze","intro":"A primeira marca revela um círculo de bronze que conduz à segunda inscrição. Um demônio tenta quebrar o caminho para impedir a união das marcas.","after":"O círculo permanece intacto. A inscrição seguinte pode ser alcançada.","profile":"demon","name":"Guardião do círculo","hint":"Penetração e defesa física","actor":"warrior","base_tower":3,"base_floor":1,"specialties":["warrior_breaker","warrior_deflect"],"style":"defensive"},
 {"title":"O reflexo da promessa","intro":"A entidade projeta a imagem da cidade salva e oferece ao campeão uma coroa capaz de impedir novas guerras. Um olho arcano mantém a visão enquanto tenta apagar a segunda marca.","after":"A ilusão se desfaz. A segunda marca revela que a promessa teria transformado todos os habitantes em servos do pacto.","profile":"eye","name":"Oráculo da falsa promessa","hint":"Magia, purificação e controle","actor":"eye","base_tower":3,"base_floor":1,"specialties":["mage_emberstorm","mage_nullify","mage_purify"],"style":"control"},
 {"title":"A terceira inscrição","intro":"A segunda marca aponta para uma inscrição encoberta por raízes. Um fungo absorve a energia necessária para revelá-la.","after":"A terceira marca se acende, indicando a última chama.","profile":"mushroom","name":"Raiz do selo","hint":"Roubo de vida e cura","actor":"mushroom","base_tower":3,"base_floor":1,"specialties":["renegade_reap","renegade_ritual"],"style":"sustain"},
 {"title":"A chama encoberta","intro":"A terceira marca indica a última chama, mas um acólito cobre seu acesso com uma barreira. Ele tenta impedir que o campeão alcance o portador do pacto.","after":"A barreira se rompe. A chama permanece ao alcance do campeão.","profile":"acolyte","name":"Vigia da chama","hint":"Magia e remoção de reações","actor":"wizard","base_tower":3,"base_floor":2,"specialties":["mage_shattered_prism","mage_ward_cleanse"],"style":"control"},
 {"title":"A chama que resta","intro":"O selo precisa da última chama guardada pelo portador do pacto. Ele tenta absorver a energia da coroa antes que as inscrições se unam.","after":"O portador perde a chama. As marcas se unem e a entidade fica presa a uma única forma, incapaz de fugir para outro corpo.","profile":"blood","name":"Portador da última chama","hint":"Roubo de vida, contra-ataque e cura","actor":"blood","base_tower":3,"base_floor":2,"specialties":["renegade_reap","renegade_reflex","renegade_ritual"],"style":"sustain"},
 {"title":"A última resistência","intro":"As marcas unidas impedem a fuga da entidade. Um acólito tenta desfazer a fórmula antes que ela se complete.","after":"A fórmula permanece intacta. A entidade precisa enfrentar o campeão em sua forma definitiva.","profile":"acolyte","name":"Arauto da última coroa","hint":"Magia e purificação","actor":"wizard","base_tower":3,"base_floor":2,"specialties":["mage_emberstorm","mage_purify"],"style":"control"},
 {"title":"A sombra sem corpo","intro":"A fórmula está intacta, mas um caçador formado por uma última sombra tenta tomar a coroa. A entidade já não consegue fugir por outro corpo.","after":"A sombra desaparece. O campeão chega ao núcleo com a fórmula preservada.","profile":"hunter","name":"Sombra do pacto","hint":"Veneno e desarme","actor":"hunter","base_tower":3,"base_floor":1,"specialties":["hunter_venom","hunter_discover"],"style":"trickster"},
 {"title":"O último círculo","intro":"A sombra desapareceu, mas uma criatura formada pelo sangue dos contratos ainda protege a entrada do núcleo. Ela tenta recuperar a energia perdida pela entidade.","after":"O círculo fica livre. A entidade já não dispõe de intermediários para impedir a aplicação da fórmula.","profile":"blood","name":"Resíduo dos contratos","hint":"Roubo de vida e energia","actor":"blood","base_tower":3,"base_floor":2,"specialties":["renegade_void_reap","renegade_last_blood"],"style":"sustain"},
 {"title":"A primeira coroa","intro":"A entidade manifesta sua forma final diante do selo. Ela já não pode trocar de portador, mas tenta quebrar as marcas com a energia acumulada. O campeão deve vencer para concluir a fórmula.","after":"A primeira coroa se parte sobre o selo. A entidade retorna à prisão, as chamas recuperadas voltam aos seus pedestais e a cidade ouve novamente o sino. Desta vez, ninguém precisa carregar a coroa.","profile":"boss","name":"Entidade da primeira coroa","hint":"Sangramento, roubo de vida e resistência","actor":"demon","base_tower":3,"base_floor":3,"specialties":["renegade_reap","renegade_resolve","renegade_reflex"],"style":"sustain"}
]
const TOTAL = 88
const CHAPTER_STARTS = [0,6,12,18,28,38,48,58,68,78]
const LEGACY_INDEX = [0,1,2,-1,-1,3,4,5,6,-1,-1,7,8,9,10,-1,-1,11,12,13,14,-1,-1,-1,-1,-1,-1,15,16,17,18,-1,-1,-1,-1,-1,-1,19,20,21,22,-1,-1,-1,-1,-1,-1,23,24,-1,25,-1,26,-1,-1,-1,-1,27,28,29,-1,-1,30,-1,-1,-1,-1,31,32,33,-1,-1,34,-1,-1,-1,-1,35,36,-1,37,-1,-1,38,-1,-1,-1,39]
const LEGACY_NEXT = [0,1,2,3,6,7,8,9,12,13,14,15,18,19,20,21,28,29,30,31,38,39,40,41,48,49,51,53,58,59,60,63,68,69,70,73,78,79,81,84,88]
const V8_NEXT = [0,1,2,3,6,7,8,9,12,13,14,15,18,19,20,21,22,23,28,29,30,31,33,34,38,39,40,41,43,44,48,49,51,53,58,59,60,63,68,69,70,73,78,79,81,84,88]
const V9_NEXT = [0,1,2,3,6,7,8,9,12,13,14,15,18,19,20,21,22,23,28,29,30,31,33,34,38,39,40,41,43,44,48,49,51,53,54,55,58,59,60,63,64,65,68,69,70,73,74,75,78,79,81,82,84,85,88]
const V10_NEXT = [0,1,2,3,6,7,8,9,12,13,14,15,18,19,20,21,22,23,25,26,28,29,30,31,33,34,35,36,38,39,40,41,43,44,45,46,48,49,51,53,54,55,58,59,60,63,64,65,68,69,70,73,74,75,78,79,81,82,84,85,88]
const V11_NEXT = [0,1,2,3,6,7,8,9,12,13,14,15,18,19,20,21,22,23,25,26,28,29,30,31,33,34,35,36,38,39,40,41,43,44,45,46,48,49,50,51,53,54,55,56,58,59,60,61,63,64,65,66,68,69,70,71,73,74,75,76,78,79,80,81,82,84,85,86,88]
const V12_NEXT = [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,25,26,28,29,30,31,33,34,35,36,38,39,40,41,43,44,45,46,48,49,50,51,53,54,55,56,58,59,60,61,63,64,65,66,68,69,70,71,73,74,75,76,78,79,80,81,82,84,85,86,88]
const V13_NEXT = [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,53,54,55,56,58,59,60,61,63,64,65,66,68,69,70,71,73,74,75,76,78,79,80,81,82,84,85,86,88]
const PROLOGUE_TOTAL = 18
const ORIGINAL_PROLOGUE_TOTAL = 12
static func chapter(step: int) -> int:
 var index: int = clampi(step,0,TOTAL-1)
 for i in range(CHAPTER_STARTS.size()-1,-1,-1):
  if index>=CHAPTER_STARTS[i]:
   return i+1
 return 1
static func floor_index(step: int) -> int:
 return clampi(step,0,TOTAL-1)-chapter_start(chapter(step))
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
 var original: int = legacy_index(step)
 return floori(float(original)/4.0)+1 if original>=0 and original<ORIGINAL_PROLOGUE_TOTAL else 0

static func reward_floor(step: int) -> int:
 return legacy_index(step)%4 if reward_tower(step)>0 else -1

static func required_towers(completed: int) -> int:
 var count: int = 0
 for number in range(1,4):
  if completed>=chapter_start(number)+chapter_size(number):
   count += 1
 return count

static func arena(step: int) -> int:
 return chapter(step)-1

static func experience(step: int) -> int:
 return 65+step*9+(60 if is_chapter_end(step) else 0)

static func gold_bonus(step: int) -> int:
 return 20+step*4+(80 if is_chapter_end(step) else 0)

# Poder anunciado, ativado uma unica vez no inicio do turno do inimigo
# quando estiver com metade da vida ou menos. Sem ataque extra.
const POWERS = {
 5:{"name":"Ultima vigilia","effect":"focus","value":5},
 11:{"name":"Fonte abissal","effect":"energy","value":3},
 17:{"name":"Sangue ancestral","effect":"heal","value":10},
 22:{"name":"Última ordem do portão","effect":"focus","value":5},
 25:{"name":"Último estandarte","effect":"focus","value":6},
 27:{"name":"Ordem de avanco","effect":"focus","value":7},
 33:{"name":"Juramento do capitão","effect":"heal","value":9},
 35:{"name":"Reserva do selo","effect":"energy","value":3},
 37:{"name":"Fragmento da coroa","effect":"cleanse","value":2},
 38:{"name":"Reflexo desperto","effect":"focus","value":5},
 40:{"name":"Memoria arcana","effect":"energy","value":2},
 43:{"name":"Memória da lâmina","effect":"focus","value":6},
 47:{"name":"Espelho purificado","effect":"cleanse","value":3},
 48:{"name":"Ultima ordem","effect":"focus","value":5},
 52:{"name":"Furia das cinzas","effect":"focus","value":7},
 54:{"name":"Vigília das cinzas","effect":"focus","value":6},
 57:{"name":"Chama do prior","effect":"heal","value":12},
 58:{"name":"Vigilia mineral","effect":"focus","value":6},
 62:{"name":"Motor reserva","effect":"energy","value":4},
 64:{"name":"Reserva mineral","effect":"energy","value":3},
 67:{"name":"Nucleo de bronze","effect":"heal","value":12},
 68:{"name":"Instinto do cacador","effect":"focus","value":6},
 72:{"name":"Memoria dos portadores","effect":"heal","value":10},
 74:{"name":"Juramento rompido","effect":"focus","value":7},
 77:{"name":"Selo do vazio","effect":"cleanse","value":3},
 78:{"name":"Guarda do selo","effect":"focus","value":7},
 80:{"name":"Promessa desfeita","effect":"energy","value":4},
 83:{"name":"Ultima chama","effect":"heal","value":12},
 84:{"name":"Último ritual","effect":"cleanse","value":2},
 87:{"name":"Pacto final","effect":"heal","value":16}
}
static func rank(step: int) -> String:
 if is_chapter_end(step):
  return "CHEFE"
 return "MINICHEFE" if POWERS.has(step) else "CONFRONTO"

static func power(step: int) -> Dictionary:
 return POWERS.get(step,{}).duplicate(true)

static func power_description(spec: Dictionary) -> String:
 if spec.is_empty():
  return ""
 var effect: String = str(spec.effect)
 var labels: Dictionary = {"focus":"aumenta o proximo ataque em","energy":"recupera energia:","heal":"recupera HP:","cleanse":"remove efeitos negativos:"}
 var condition: String = " e com efeito negativo ativo" if effect=="cleanse" else ""
 return "%s: uma vez, no inicio do turno com HP <= 50%%%s, %s %d." % [spec.name,condition,labels[effect],spec.value]

const CHAPTER_CARD_REWARDS = {47:"action_cleanse",57:"action_mana",67:"combo_breaker",77:"action_disarm",87:"last_stand"}

# Cada capitulo possui sua identidade, compartilhada entre historia e combate.
const LOCATIONS = ["Cripta do sino","Forja subterranea","Santuario do sangue","Muralha de bronze","Sala do trono","Cidade invertida","Mosteiro das cinzas","Camara da montanha","Prisao do vazio","Nucleo do selo"]
const ACCENTS = ["9ebcba","d9a16d","bca0df","c3aa82","d1a1ba","91c6dc","c7aa93","b7c3c7","9ca7e1","d7bc83"]

static func location(step: int) -> String:
 return str(LOCATIONS[chapter(step)-1])

static func accent(step: int) -> Color:
 return Color(ACCENTS[chapter(step)-1])

static func recap(step: int) -> String:
 if step<=0 or step>TOTAL:
  return ""
 return str(SCENES[step-1].after)

const EPILOGUE = [
 "Na cripta, o sino volta a marcar as horas. Os vigias recuperam seu posto, e os moradores retornam as ruas.",
 "Na capital, os conselheiros libertados tornam publica a fraude do selo real. Os mineiros e os monges ajudam a restaurar os caminhos.",
 "A primeira coroa nao existe mais. O pacto termina aqui. Os campeoes preservam suas habilidades e podem enfrentar os desafios restantes."
]

static func chapter_start(number: int) -> int:
 return int(CHAPTER_STARTS[clampi(number,1,CHAPTER_STARTS.size())-1])

static func chapter_size(number: int) -> int:
 return ROUTES[clampi(number,1,ROUTES.size())-1].size()

static func is_chapter_end(step: int) -> bool:
 return floor_index(step)==chapter_size(chapter(step))-1

static func legacy_index(step: int) -> int:
 return int(LEGACY_INDEX[step]) if step>=0 and step<TOTAL else -1

static func migrate_checkpoint(completed: int) -> int:
 if completed<0 or completed>=LEGACY_NEXT.size():
  return -1
 return int(LEGACY_NEXT[completed])
