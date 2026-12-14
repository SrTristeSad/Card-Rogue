# Card Rogue — 0.0.14

Protótipo offline de roguelike de cartas em Godot 4 / GDScript, renderizador Compatibility.

## Como testar
Clone o repositório privado, importe `project.godot` no Godot 4 e pressione F5. Os recursos gráficos usados pelo protótipo estão em `assets/`.

## Licenças e acesso
Mechanized Magic (Dumivid), Fantasy Warrior e Evil Wizard possuem licença CC0 nos pacotes originais. Demon_A e Blood Monster_A (Zerie) podem ser usados em jogos pessoais e comerciais, mas sua licença proíbe redistribuição dos recursos, inclusive modificados. Este repositório deve permanecer privado; não publique os sprites restritos como recursos nem abra o histórico do repositório ao público sem revisar as permissões.
Fonte: https://zerie.itch.io/tiny-rpg-character-asset-pack-02

## Estado
Combate por turnos, energia, bloqueio, sangramento, recompensas e expedições. Mapa procedural de quatro etapas com caminhos conectados, rotas visitadas e escolhas disponíveis destacadas. Descanso consome uma etapa. Cenário provisório. Execução gráfica ainda não validada em Godot.

## 0.0.3
Feedback de dano, cura, bloqueio, sangramento e compra de cartas; partículas de impacto e anéis de status desenhados pelo jogo; aproximação dos combatentes e atualização da interface no instante do golpe. Sem alterações nos valores das cartas ou nas rotas. Validação em execução do Godot pendente.

## 0.0.4
Seleção de herói antes de cada expedição, com prévia animada, atributos e baralho inicial. Guerreiro: 72 HP e baralho original. Mago: 62 HP, compra de cartas e sangramento, ataque sem aproximação corpo a corpo. Ambos iniciam com 10 cartas e 3 de energia. O mago reutiliza provisoriamente o sprite do mago inimigo com uma tonalidade azulada. Os valores das cartas e o mapa foram preservados. Conferência estática dos baralhos concluída; execução em Godot ainda pendente.

## 0.0.5
Mercador acessível pelo mapa após a primeira etapa e antes do chefe, sem consumir uma etapa. Três ofertas distintas por etapa (20 ouro por carta); remover uma carta custa 15 ouro, melhorar uma custa 20. Remoção e melhoria limitadas a uma de cada por etapa, mínimo de cinco cartas no baralho. O estoque e os serviços não são renovados ao sair e retornar na mesma etapa. Melhorias identificadas por `+`, sem mudar custo ou retrato: ataque e bloqueio +3, compra +1, cura, sangramento e contra-ataque +2. O contra-ataque recebe o bônus no dano e no bloqueio. Preços e bônus provisórios para balanceamento. Conferência estática realizada; execução em Godot pendente.

## 0.0.6
Relíquias únicas por expedição. Cada elite derrotada concede uma relíquia aleatória ainda não possuída, além do ouro e da recompensa de carta. Os efeitos novos passam a valer nos combates seguintes. Brasa arcana: +1 energia no primeiro turno; Escudo antigo: 8 de bloqueio inicial; Presa afiada: +4 de dano na primeira carta de dano direto; Coração de cristal: cura até 5 HP por vitória; Moeda encantada: +5 ouro por vitória; Tomo perdido: +1 carta na mão inicial. A interface exibe relíquias no mapa, combate e resultado final, com descrição por clique/toque. Nenhuma relíquia é mantida ao iniciar outra expedição. Valores experimentais. Conferência estática das integrações realizada; execução em Godot pendente.

## 0.0.7
Uma sala de evento substitui um descanso na segunda ou terceira etapa, preservando as conexões e os demais tipos de encontro. Quatro eventos possíveis: baú (-8 HP/+30 ouro), fonte (-15 ouro/cura de até 18 HP), altar (relíquia única e carta Maldição) e aposta (50% de +25 ouro, caso contrário -10 HP). Recusar também consome a etapa. Dano de evento pode encerrar a expedição. A maldição ocupa espaço na mão, não pode ser jogada nem melhorada, mas pode ser removida pelo mercador. Reutiliza temporariamente a arte de Ferida. Os números são provisórios. Conferência estática concluída; execução no Godot pendente.

## 0.0.8
Salvamento local em `user://expedition.save`, com versão de formato, gravação em arquivo temporário antes da substituição e validação dos dados. O menu permite continuar ou confirmar nova expedição. São preservados herói, vida, ouro, baralho, melhorias, maldições, relíquias, mapa, escolhas, mercador, eventos revelados, recompensas pendentes, estado do gerador aleatório e combate entre comandos completos (turno, inimigo, energia, bloqueio, sangramento, mão e pilhas). Fechar durante uma animação pode retornar ao último comando completo. Vitória final ou morte remove o salvamento; não há ressurgimento intencional. Conferência estática das integrações realizada, mas testes de leitura/gravação e execução no Godot ainda pendentes.

## 0.0.9
Inimigos com ciclos determinísticos de três ações anunciadas: Monstro de Sangue (ataques de 7 e 9, cura de até 6); Demônio (ataque de 10, escudo de 12, golpe de 18); Mago maligno fase 1 (ataque de 13, escudo de 10, golpe de 16), fase 2 (ataque de 15, dois golpes de 8, golpe de 21). A fase 2 começa no próximo turno após atingir metade da vida, preservando a ação já anunciada. Escudos absorvem dano direto e expiram antes da próxima ação inimiga; sangramento ignora escudos. Ataques duplos consomem bloqueio a cada golpe. O salvamento formato 2 guarda fase, escudo e ação; formato 1 é migrado mantendo o ataque anteriormente anunciado até o próximo turno. Valores provisórios. Revisão estática e simulação isolada das fórmulas de dano realizadas; execução, animação e migração no Godot ainda não testadas.

## 0.0.10
Dez cartas novas (quatro exclusivas de cada herói e duas comuns), totalizando 19 cartas jogáveis e a Maldição. Guerreiro: Talho brutal (2 energia/19 dano), Golpe de escudo (1/7 dano e 7 bloqueio), Afiar (1/+6 foco), Postura firme (1/5 bloqueio e compra 1). Mago: Raio arcano (1/7 dano que ignora escudo), Enfraquecer (1/-4 dano por golpe na próxima ação ofensiva), Rito de sangue (2/8 sangramento), Meditação (1/+8 foco). Comuns: Primeiros socorros (2/cura 12), Finta (1/5 dano e compra 1). Foco acumula até a próxima carta de dano direto; fraqueza acumula até a próxima ação ofensiva inimiga, inclusive ataques duplos. Ambos reiniciam a cada combate. Mercador e recompensas filtram o conjunto por herói, preservando as cartas comuns antigas. Todas as cartas novas podem ser melhoradas; retratos reutilizados provisoriamente. Baralhos iniciais preservados. Salvamento formato 3 mantém os efeitos pendentes, com migração dos formatos 1 e 2. Conferência estática e três simulações isoladas de fórmulas concluídas; execução no Godot pendente. Valores experimentais.

## 0.0.11
Novas expedições com sete etapas, 19 salas no mapa (seis colunas de três salas e um chefe), 239 sequências de caminhos possíveis por mapa. Duas salas de evento são distribuídas entre as etapas 2–3 e 4–5; as demais colunas mantêm descanso, combate e elite. A última etapa antes do chefe oferece descanso como opção, sujeito às conexões. Vida inimiga continua aumentando 3 HP por etapa; nas rotas longas, ataques recebem +1 a cada três etapas concluídas e vitórias rendem +2 ouro por etapa concluída antes do combate. Interface de mapa e faixa de relíquias ajustadas à quantidade de elementos. Salvamentos antigos permanecem com quatro etapas e o balanceamento anterior. Formato de salvamento 3 mantido. Conferência estática e enumeração independente das rotas concluídas; execução, legibilidade e balanceamento no Godot ainda pendentes.

## 0.0.12
Três arenas originais em SVG de baixa resolução (320×114), ampliadas com filtro nearest para aparência pixel art: Ruínas do Crepúsculo para combates comuns, Forja Abissal para elites e Santuário Arcano para o chefe. Atmosfera animada, sombras que acompanham os combatentes, tonalidade especial na segunda fase do chefe e separadores na área de cartas. Efeitos visuais não utilizam o RNG da expedição. Molduras das cartas mantêm filtro linear. Mecânicas e formato de salvamento preservados. Arquivos editáveis em `assets/arenas/`. Conferência estrutural dos SVGs e integração estática concluídas; importação, desempenho e aparência em execução do Godot ainda não verificados.

## 0.0.13
Raridades visuais: 5 comuns, 8 incomuns, 6 raras e a Maldição. As raridades são informativas por enquanto, sem alterar probabilidades ou preços. Consulta somente leitura do baralho no mapa, mercador, recompensa e combate; consulta também das pilhas de compra e descarte no combate. A tela agrupa cópias idênticas (incluindo melhorias separadas), permite filtrar por raridade e usa páginas de até dez tipos. A pilha de compra é exibida por ID, sem revelar a ordem de compra. Controles subjacentes ficam ocultos durante a consulta. Cartas recém-compradas na mão recebem entrada gradual, enquanto cartas descartadas no final do turno animam até a pilha. Ajuste de espaçamento da mão e apresentação de títulos/descrições. Formato de salvamento e regras preservados. Conferência estática e cálculo dos limites de posicionamento concluídos; execução e legibilidade real no Godot pendentes.

## 0.0.14
Bolsa de três consumíveis; novas expedições começam com uma poção de cura. Cura: até 12 HP; Energia: +2 energia (limite 6); Proteção: +12 bloqueio; Poder: +8 de foco para a próxima carta de dano direto. Uso sem custo de energia, somente durante o turno do jogador, com consumo imediato e checkpoint. Mercador oferece uma poção por etapa por 15 ouro, sem renovar ao sair. Vitória comum tem 40% de chance de conceder uma poção; elites concedem uma se houver espaço. Recompensas são adicionadas automaticamente, sem substituir cartas ou relíquias. Bolsa consultável no mapa, loja e combate. Formato 4 preserva bolsa e oferta, migrando formatos 1–3 com bolsa vazia. Valores e ícones provisórios; quatro simulações isoladas de limites de cura e energia passaram, além das conferências estáticas. Execução e apresentação no Godot ainda pendentes.
