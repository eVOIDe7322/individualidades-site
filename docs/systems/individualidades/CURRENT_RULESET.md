# Individualidades — regras atuais e proveniência

Scope: SYSTEM/INDIVIDUALIDADES. Fonte atual desde 2026-11-05: [Individualidades V0.9](../../../references/individualidades/2026-11-05/Individualidades-V0.9.pdf), 141 páginas, SHA-256 `2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57`. O catálogo e sua proveniência estão em [RQ-027](../../rq/RQ-027-book-v09-refresh.md). A captura de 2026-10-28 e sua cobertura limitada permanecem preservadas em [book-edition-2026-10-28.json](../../sources/book-edition-2026-10-28.json); os registros antigos não são fonte corrente.

## Criação, atributos e recursos

V0.9 §§2.1–2.3, pp. 6–10: sete atributos iniciam em 1; apenas protagonistas distribuem 18 pontos. A Variante Pessoal é escolhida pelo jogador. O pacote inicial contém 25 PT. Resistências são duas perícias distintas escolhidas entre Fortitude, Reflexo, Vontade e Atletismo, além das `5 + Inteligência` perícias treinadas; as opções restantes dessa lista também podem ser escolhidas entre as perícias iniciais.

PV iniciais: `[(FOR ÷ 2) + CON + 1] × 2 + 10`. Ganho por nível posterior: `CON + (FOR ÷ 2)`. PE máximo no nível 1: `(CON ÷ 2) + POD + 1`; nos níveis seguintes: `NVL + (CON ÷ 2) + POD`, arredondado para baixo. Permanecem válidas as decisões aprovadas para arredondamento final e preservação do dano/gasto atual quando um máximo permanente muda.

PI Máximo é PI Base + bônus do Saldo (até +5) + Expansões/modificadores permitidos; Reserva 2 fornece 8 PI Base. Velocidade negativa vale 0 para movimento. O bônus contínuo de movimento respeita o teto de +9 m; movimento concedido segue limites de uma fonte por turno e uma interceptação com movimento por rodada. Alcances usam a fórmula registrada em cada habilidade; distâncias fracionárias são mantidas.

## Progressão e especializações

V0.9 §§3.1–3.4, pp. 15–25: os limiares de XP e proficiência permanecem os registrados abaixo; nível é derivado de XP acumulado. Habilidades básicas são recebidas nos níveis 1, 3, 5, 7, 9 e 12; uma habilidade escolhida é adquirida por nível de 2 a 12. O enfoque é escolhido no nível 1 e recebe estágios cumulativos nos níveis 1, 6 e 12.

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

Cada especialização tem seis habilidades básicas, 27 escolhas e três enfoques. Em cada nível de escolha (2, 6 e 10), há três opções comuns e duas exclusivas de cada enfoque. A Tática usa **Atirador, Flanqueador e Controlador**. O armazenamento mantém o identificador legado `escaramucador` para fichas existentes; a UI apresenta o nome atual Flanqueador. Os 81 cards escolhidos, 18 básicos e 27 estágios de enfoque foram atualizados com o texto de V0.9. Descrições são texto de regra e não executam efeitos por si mesmas.

## Perícias, Treinamentos e conteúdo oficial

V0.9 §6.1, pp. 90–91, mantém as 23 perícias e seus atributos de referência. A lista completa e o vínculo de atributo estão tipados em `packages/domain/src/systems/individualidades/skills.ts`. Treinamento em uma perícia soma Proficiência uma vez; recebê-lo novamente não acumula outra Proficiência.

V0.9 §§5.2–5.6, pp. 84–89, revisa aquisições, custos e textos de treinamento. Melhorar Atributo custa 20 PT, aumenta um atributo em +1, permite no máximo uma compra por nível e respeita os limites de atributo. Expansão de Reserva acrescenta +2 PI Máximo por compra e segue a sequência própria; Melhorar Atributo, Casca Grossa e Vitalidade Exponencial mantêm os efeitos automáticos já tipados. Descrições não são executadas como código.

Os catálogos oficiais correntes preservam os IDs existentes e atualizam definições: 6 Variantes, 17 Personalidades, 75 Talentos, 81 habilidades escolhidas, 44 Equipamentos, 36 Condições, 18 Treinamentos, 18 habilidades básicas e 24 Modificações. As referências por item e o hash do PDF estão nos manifests RQ-027. Modificações e habilidades de Técnica seguem §§4.7–4.14, pp. 60–72; nenhuma fórmula ou propriedade é inferida do layout da ficha.

Conteúdo oficial ligado por referência acompanha a definição corrente; instâncias personalizadas e snapshots de usuário mantêm sua privacidade e não são reescritos por esta atualização editorial. Conteúdo oficial de V0.9 altera as definições por migração versionada, sem fabricar eventos de publicação administrativa ou revisões de fichas.

## Limites desta reconciliação

O PDF V0.9 substitui a edição de outubro como fonte corrente. O índice e extrações de `docs/book/` continuam sendo evidência histórica, salvo atualização explícita. Este RQ atualiza conteúdo oficial, os cards básicos/de enfoque e as referências; não implica recálculo retroativo de fichas, revalidação de templates existentes, aplicação a Supabase hospedado ou revisão visual do Penpot.
