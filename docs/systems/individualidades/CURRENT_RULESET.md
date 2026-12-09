# Individualidades — regras atuais e proveniência

Scope: SYSTEM/INDIVIDUALIDADES. Fonte atual: [Individualidades V1.0](../../../references/individualidades/v1.0/Individualidades-V1.0.pdf), 142 páginas. SHA-256 `8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43`. O [RQ-028](../../rq/RQ-028-book-v10-refresh.md) registra as mudanças. O [RQ-027](../../rq/RQ-027-book-v09-refresh.md) e a [captura de 2026-10-28](../../sources/book-edition-2026-10-28.json) documentam as edições anteriores.

## Criação, atributos e recursos

V1.0 §§2.1–2.4, pp. 6–10: sete atributos iniciam em 1; apenas protagonistas distribuem 18 pontos. A Variante Pessoal é escolhida pelo jogador. O pacote inicial contém 25 PT. Resistências são duas perícias distintas escolhidas entre Fortitude, Reflexo, Vontade e Atletismo, além das `5 + Inteligência` perícias treinadas; as opções restantes dessa lista também podem ser escolhidas entre as perícias iniciais. No nível 1, escolha dois Talentos. Personagens sem Individualidade mantêm o atributo Poder e as regras de PV, PE e treinamento.

PV iniciais: `[(FOR ÷ 2) + CON + 1] × 2 + 10`. Ganho por nível posterior: `CON + (FOR ÷ 2)`. PE máximo no nível 1: `(CON ÷ 2) + POD + 1`; nos níveis seguintes: `NVL + (CON ÷ 2) + POD`, arredondado para baixo. Permanecem válidas as decisões aprovadas para arredondamento final e preservação do dano/gasto atual quando um máximo permanente muda.

PI Máximo é PI Base + bônus do Saldo (até +5) + Expansões/modificadores permitidos; Reserva 2 fornece 8 PI Base. Velocidade negativa vale 0 para movimento. O bônus contínuo de movimento respeita o teto de +9 m; movimento concedido segue limites de uma fonte por turno e uma interceptação com movimento por rodada. Alcances usam a fórmula registrada em cada habilidade; distâncias fracionárias são mantidas.

## Progressão e especializações

V1.0 §§3.1–3.4, pp. 15–25: os limiares de XP e proficiência permanecem os registrados abaixo; nível é derivado de XP acumulado. Habilidades básicas são recebidas nos níveis 1, 3, 5, 7, 9 e 12; uma habilidade escolhida é adquirida por nível de 2 a 12. O enfoque é escolhido no nível 1 e recebe estágios cumulativos nos níveis 1, 6 e 12.

| XP mínimo | Nível | Proficiência |
| ---: | ---: | ---: |
| 0 | 1 | 2 |
| 300 | 2 | 2 |
| 1.200 | 3 | 3 |
| 3.750 | 4 | 3 |
| 8.400 | 5 | 3 |
| 18.300 | 6 | 3 |
| 38.400 | 7 | 4 |
| 80.000 | 8 | 4 |
| 162.500 | 9 | 5 |
| 325.500 | 10 | 5 |
| 660.000 | 11 | 6 |
| 1.350.000 | 12 | 6 |

Cada especialização tem seis habilidades básicas, 27 escolhas e três enfoques. Em cada nível de escolha (2, 6 e 10), há três opções comuns e duas exclusivas de cada enfoque. A Tática usa **Atirador, Flanqueador e Controlador**. O armazenamento mantém o identificador legado `escaramucador` para fichas existentes; a UI apresenta o nome atual Flanqueador. Os 81 cards escolhidos, 18 básicos e 27 estágios de enfoque mantêm o texto conferido para a V1.0. Descrições são texto de regra e não executam efeitos por si mesmas.

## Perícias, Treinamentos e conteúdo oficial

V1.0 §6.1, pp. 91–92, mantém as 23 perícias e seus atributos de referência. A lista completa e o vínculo de atributo estão tipados em `packages/domain/src/systems/individualidades/skills.ts`. Treinamento em uma perícia soma Proficiência uma vez; recebê-lo novamente não acumula outra Proficiência.

V1.0 §§5.2–5.6, pp. 84–90. Aprender Técnica mantém os custos G1–G5 de 10/15/20/30/40 PT. Técnicas de Treinamento usam PE quando houver custo e exigem uma semana de prática. Melhorar Atributo custa 20 PT e permite uma compra por nível. Expansão de Reserva acrescenta +2 PI Máximo por compra. Vitalidade Exponencial concede 3 PV por nível. Reserva de Fôlego concede +2 PE máximos por compra, até +8 PE. Os níveis mínimos das quatro compras são 1, 4, 7 e 10. Seus custos são 10, 15, 20 e 25 PT, totalizando 70 PT.

São 325 definições oficiais: 6 Variantes, 17 Personalidades, 75 Talentos, 81 habilidades escolhidas, 44 Equipamentos, 36 Condições, 24 Treinamentos, 18 habilidades básicas e 24 Modificações. Os vínculos oficiais resolvem a definição atual. Snapshots personalizados, PT pagos, quantidades, valores atuais de recursos e hashes de fichas já gravadas são preservados. A soma de bônus de recursos segue os vínculos oficiais.

## Dor, Ferimentos Brutais e combate

Em §7.15 (p. 120), um ataque que cause pelo menos um terço dos PV máximos após as proteções provoca Dor. Em §7.8 (p. 114), uma execução que cause mais da metade dos PV máximos após as proteções provoca um teste de Ferimento Brutal. A CD inicial de Fortitude para ambos é `15 − Proficiência`. Ferimentos Brutais acrescentam +5 à CD a cada novo teste provocado na mesma Cena, com reinício ao final da Cena. Com 24 PV máximos e Proficiência +2, os limiares são 8 e 13 PV e a CD inicial é 13. A resolução continua manual na ficha.

Em §7.19–7.20 (p. 123), igualar a CD permite executar o ataque com o cenário. Analisar Ameaça usa Ação Bônus e Tática (Inteligência), com CD do Mestre e no máximo uma tentativa por turno. O teste informa a diferença perceptível e pode ampliar a margem de crítico quando o jogador reconhece a superioridade do alvo. A resolução da mesa também cobre Pontos de Sucesso concedidos para a Cena (§7.7, p. 113) e o exemplo de Disparo Concentrado Potencializado com bônus +10 (p. 74).

## Equipamento

Os valores de dano, compra e munição atualizados estão no [RQ-028](../../rq/RQ-028-book-v10-refresh.md). Em §8.5 (pp. 130–131), Uniforme Básico e Mochila acompanham o pacote inicial. Escolha arma ou ferramentas de até $ 1.000 e receba $ 500 para outras compras. Arma à distância inclui um pacote compatível de munição comum. A Agência pode emprestar itens com devolução registrada. O pacote permanece de escolha manual, conforme DECISION-051.
