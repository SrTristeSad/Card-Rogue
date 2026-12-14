# Card Rogue — 0.0.4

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
