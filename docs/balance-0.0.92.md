# Balanceamento 0.0.92 — evidência antes de alterar cartas

## Resultado confirmado da 0.0.91

[Execução automatizada](https://github.com/SrTristeSad/Card-Rogue/actions/runs/49566751700): 7.464 verificações sem falhas e 100 duelos completos, sem erros ou partidas inconclusivas. Média de 10,52 rodadas, 2.544 jogadas. Primeiro jogador 52 vitórias, segundo 48. Dos 267 usos de fusão, 252 foram de ataque, 15 de suporte e zero de reação.

| Classe | Vitórias contra outras classes | Taxa |
|---|---:|---:|
| Caçadora | 20/32 | 62,50% |
| Samurai | 19/32 | 59,38% |
| Renegado | 17/32 | 53,13% |
| Guerreiro | 12/32 | 37,50% |
| Mago | 12/32 | 37,50% |

O melhor acesso inicial às fusões não garantiu mais vitórias: o Guerreiro tem a maior chance de uma fusão de até 3 EN na abertura, mas ficou empatado na menor taxa. A amostra é exploratória, com quatro sementes, baralhos iniciais e a mesma IA equilibrada. Não permite atribuir causalidade a uma carta nem extrapolar para jogadores humanos.

## Nova experiência

- 400 duelos base, 25 pares ordenados × 16 sementes novas; 320 entre classes diferentes e 80 espelhos. Cada classe disputa 128 partidas contra as demais, metade em cada posição.
- 384 duelos experimentais: três variantes isoladas, 128 por variante. Cada comparação mantém semente, posição, adversário, HP, atributos e IA. Substitui exatamente uma cópia na mesma posição do baralho, antes do embaralhamento. O baralho do oponente não muda.
- Guerreiro: Guarda rápida → Emboscada. Testa uma composição mais próxima à do Samurai, com mais resposta a fusões, mas maior custo e gatilho mais restrito.
- Mago: Barreira mágica → Reserva de mana. Testa acesso a energia e suporte com um espaço defensivo a menos.
- Mago: Barreira mágica → Chama persistente. Testa mais pressão ofensiva e queimadura, com um espaço defensivo a menos.
- A/B pareado: vitórias que melhoraram, pioraram, ficaram iguais ou foram inconclusivas; resultados por posição e adversário. Nenhuma variante é promovida automaticamente ao jogo.
- Telemetria de fusão defensiva: decisões com receita legal, oportunidades com somente um espaço de reação livre, seleção e destino (ativação, expiração, desarme ou ainda preparada ao fim). A contagem de oportunidades é por decisão, não por mão independente.

Executar `godot --headless --path . --script res://tests/balance_benchmark.gd -- balance-report.json`. O CI exporta o JSON completo. O resultado da amostra nova deve ser lido nessa execução. A auditoria verifica legalidade e conservação de cartas; não mede desempenho gráfico. Não foi alterada a coleção inicial, nenhum baralho salvo, dano, energia, atributo ou IA. Caso uma variante mostre ganho consistente, avaliar a preservação de identidade da classe, outras estratégias, campanha e progressão antes de uma mudança definitiva.
