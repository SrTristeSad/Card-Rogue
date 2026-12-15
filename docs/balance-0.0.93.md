# 0.0.93 — Decisões de balanceamento

Fonte: [CI da 0.0.92](https://github.com/SrTristeSad/Card-Rogue/actions/runs/49567475266).

## Amostra confirmada

400 partidas de referência + 384 variantes. 7.512 verificações sem falhas. 400/400 referências concluídas, 240 vitórias do primeiro lado e 160 do segundo; média de 9,9925 rodadas. 1.028 fusões (981 ataque, 36 suporte e 11 reação). Entre classes distintas: Guerreiro 80/128, Mago 30/128, Caçadora 59/128, Samurai 70/128, Renegado 81/128. A amostra inicial de 100 partidas não foi estável entre sementes; não se aplica ajuste universal de HP ou dano.

| Variante | Vitórias antes | Depois | Melhoraram | Pioraram |
|---|---:|---:|---:|---:|
| Guerreiro: Guarda rápida → Emboscada | 80 | 78 | 15 | 17 |
| Mago: Barreira mágica → Reserva de mana | 30 | 30 | 10 | 10 |
| Mago: Barreira mágica → Chama persistente | 30 | 53 | 29 | 6 |

A terceira variante foi promovida ao baralho inicial do Mago quando a coleção permite. Ganhou 4 vitórias contra Caçadora, 11 contra Renegado, 5 contra Samurai e 3 contra Guerreiro, na mesma amostra pareada. A segunda cópia de Chama persistente é fornecida a novos perfis; perfis antigos continuam válidos com uma cópia. Não há concessão retroativa ou alteração automática de deck salvo. O editor oferece uma troca opcional no rascunho. A variante é uma melhoria observada na composição inicial, não uma garantia de taxa humana nem prova independente de equilíbrio global.

## Reações fundidas

407 decisões com opção legal, 11 fusões preparadas (2,70% das decisões com opção), 3 reveladas, 7 expiradas, 1 ainda no campo ao final. Apenas uma oportunidade com último espaço livre, não selecionada. As oportunidades não são independentes. A IA anterior assumia ativação certa para qualquer ataque, mesmo se o rival passasse frequentemente, e aplicava penalidade de último espaço separadamente a cada efeito. Agora a heurística estima cadência de ataques por turnos públicos, chance condicional do gatilho e duração; a fusão recebe apenas uma penalidade de espaço. A estimativa não altera o motor, nem obriga a IA a usar fusões pouco úteis.

O CI repete as 784 partidas com a nova política e referência histórica para comparar o comportamento; a variante inicial do Mago permanece testada separadamente. Testes de compatibilidade de saves, cópia livre, prévia sem compra, cadência e sigilo acrescentados. Resultados novos e avaliação em dispositivos pendentes na publicação.
