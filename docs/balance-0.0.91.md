# Auditoria de balanceamento — 0.0.91

## Escopo

Dados do catálogo e baralhos da 0.0.90, sem modificações de balanceamento. Enumeração independente das mãos físicas de cinco cartas dentre vinte, sem reposição. Energia inicial de 3 EN. Ataque acessível significa ataque simples ou fusão ofensiva dentro do custo inicial. Fusão acessível significa qualquer receita com ambos os materiais e custo de até 3 EN; condições adicionais de suporte não foram consideradas. Cada baralho tem 15.504 mãos equiprováveis.

| Campeão | Custo médio base | Ataque acessível | Par compatível | Fusão até 3 EN | Receitas distintas |
|---|---:|---:|---:|---:|---:|
| Guerreiro | 1,85 | 87,09% | 74,33% | 65,91% | 9 |
| Mago | 2,00 | 87,09% | 56,21% | 40,30% | 8 |
| Caçadora | 1,80 | 91,70% | 54,17% | 50,38% | 8 |
| Samurai | 1,95 | 87,09% | 67,73% | 58,29% | 9 |
| Renegado | 1,95 | 94,89% | 57,65% | 43,00% | 10 |

## Achados estáticos

- As 81 receitas têm pelo menos uma classe compatível e custo dentro da capacidade básica de 9 EN. Isso não garante que o jogador possua materiais ou energia.
- O Guerreiro tem 25,61 pontos percentuais de vantagem sobre o Mago na chance de uma fusão dentro do custo inicial. O Renegado tem 94,89% de mãos com ataque acessível, contra 87,09% de Guerreiro/Mago/Samurai. Essas diferenças descrevem a abertura, não a taxa de vitória.
- Golpe e Raio arcano têm 7 de dano nominal por EN; Corte preciso também (14/2). Investida cortante (Golpe + Investida) tem 22/3 = 7,33; Duas lâminas + Golpe e Colheita arcana + Raio arcano têm 21/3 = 7. Esses valores ignoram defesa, efeitos adicionais, a limitação de um ataque por turno e consumo de duas cartas. Não constituem prova de excesso de poder.
- Nenhuma alteração de números foi aplicada. Cartas que não aparecem nos baralhos iniciais só recebem análise estática nesta etapa.

## Benchmark automatizado

Executar com Godot 4.3:

```sh
godot --headless --path . --script res://tests/balance_benchmark.gd -- balance-report.json
```

25 pares ordenados, quatro sementes (17, 101, 503, 2027), total 100 partidas; 80 entre classes diferentes e 20 espelhos. Cada classe tem 32 partidas contra outras classes, 16 como primeiro e 16 como segundo. Atributos zero; HP original de cada classe; estilo equilibrado para ambos; baralhos iniciais. O motor e a IA são os mesmos do jogo, sem animação. Um limite de 60 rodadas impede execução infinita e não converte partidas inconclusivas em vitórias. Legalidade, conservação de cartas, energia, HP, mão e campo são verificadas durante as partidas.

O CI produz um JSON com estatísticas de abertura, cartas, receitas, partidas individuais, totais e uso de cartas/materiais. Resultados de partidas devem ser consultados no artefato da execução desta versão; não estavam disponíveis na publicação inicial. O benchmark não mede jogadores humanos, atributos avançados, chefes, todos os baralhos possíveis ou desempenho gráfico. Recomenda-se ampliar a amostra e testar baralhos especializados antes de alterar valores.
