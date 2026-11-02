# Notas formais do Penpot

Scope da fonte: SYSTEM/INDIVIDUALIDADES — RPG System Individualidades / Sheet UI Character Sheet. As 180 transcrições abaixo permanecem íntegras e formais nesse escopo. A página nova Core Platform / App Shell tem [comentários próprios](core/PENPOT_NOTES.md), preservados separadamente; não promover silenciosamente layout/UX do módulo ao Core.

Fonte: arquivo db879e1e-2a0e-810a-8008-d4337802dd47, página ebd0af5f-910d-80f4-8008-d45c69a7c160 (“04 — Experiments”). Captura: 2026-10-23. **180 conversas, textos e respostas preservados sem alteração no design.** [Evidência JSON](sources/penpot-comments-2026-10-23.json).

PENPOT-NNN identifica seqNumber N desta captura. A leitura é obrigatória antes do frame; cada original abaixo é fonte, e a interpretação é um índice resumido, sem substituir ressalvas do texto. RQ-xxx no original é design externo, não RQ deste repo. Status resolved não significa requisito dispensado ou produto aprovado.

Cobertura: 180 conversas associadas aos boards desta página. Consulta findCommentThreads em objetos das sete páginas devolveu 180 em cada; não contamos como 1.260 nem garantimos varredura independente das outras páginas (DECISION-032). Conteúdo e associação por board são a evidência efetiva.

## Aprovações visuais posteriores — 2026-10-27

As threads **PENPOT-200** e **PENPOT-201** foram adicionadas aos frames fonte Ficha Geral e Individualidade, respectivamente. O usuário aprovou visualmente os frames existentes em seus tamanhos documentados; os 43 e 21 comentários históricos foram preservados e continuam sendo fontes de comportamento/regra. Nenhuma mecânica ou requisito funcional foi aprovado por essa ação. Consulte a transcrição e escopo em [notas Core / PENPOT-200/201](core/PENPOT_NOTES.md).

Tipos por registro são triagem inicial. CALCULATION sinaliza intenção explícita, **não fórmula executável validada**. Campos de automação têm inventário em [CALCULATIONS](CALCULATIONS.md). Pendências globais: aprovação visual, responsividade, arquivos externos citados e conciliação mecânica em [OPEN_DECISIONS](OPEN_DECISIONS.md).

## Aprovação de redução de texto — 2026-10-28

O usuário aprovou a revisão visual de concisão apresentada nas cópias atuais de `Ficha Geral` (`ffbf9315-a4ea-806d-8008-dbfd1c61ed5e`), `Base da Individualidade` (`ffbf9315-a4ea-806d-8008-dbfd367f5806`), `Técnicas` (`ffbf9315-a4ea-806d-8008-dbfd5ac94211`), `Evolução e equipamento` (`ffbf9315-a4ea-806d-8008-dbfd4f9bbbc9`) e `Talentos e Habilidades` (`ffbf9315-a4ea-806d-8008-dbfa41bf08f2`, `ffbf9315-a4ea-806d-8008-dbfadd6b996f`, `ffbf9315-a4ea-806d-8008-dbfae55a695a`) da página `04 — Experiments`. Foram removidas instruções repetidas e avisos de amostra duplicados, e algumas orientações foram abreviadas. Fórmulas, campos, regras, estados, affordances de edição e comentários de comportamento foram preservados. Em particular, `Nível` continua derivado de `experiência acumulada` conforme PENPOT-252; não é entrada manual. O aceite cobre a concisão visual dessas cópias; não valida mecânicas, cálculos executáveis, acessibilidade, outros viewports ou implementação.

## PENPOT-001

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: RQ-045 / Sheet / Ficha geral / Review — 1078c1b9-eb75-8020-8008-d56a0759c8bb (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 1; resolved=false; posição (33332, 12). Datas das mensagens: 2026-10-23T17:43:41.110Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Esta ficha usa cinco abas com o mesmo personagem: Ficha Geral, Individualidade, Talentos e Habilidades, Técnicas e Evolução/Equipamento.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-001; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-01] Guia da implementação
> Esta ficha usa cinco abas com o mesmo personagem: Ficha Geral, Individualidade, Talentos e Habilidades, Técnicas e Evolução/Equipamento. Compartilhe os dados entre elas; as pranchas são estados de referência.
> Comentários DEV explicam entradas, cálculos e ações. Os valores de Akira são exemplos. O protótipo navega, mas não implementa busca, cadastro, persistência ou cálculos reais.

## PENPOT-002

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Identity / Title — 1078c1b9-eb75-8020-8008-d56a08634f20 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 2; resolved=false; posição (33372, 125). Datas das mensagens: 2026-10-23T17:50:33.562Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Nome do personagem e campanha são dados de identificação compartilhados entre as abas.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-001; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

- Decisão vinculada: DECISION-026.

Comentário original:

> [DEV RQ-043 | GERAL-02] Nome e campanha
> Nome do personagem e campanha são dados de identificação compartilhados entre as abas. São textos editáveis na implementação. A seção Identidade e o campo Objetivo foram removidos; não recriá-los a partir de versões antigas.

## PENPOT-003

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Identity / Level / Value — 1078c1b9-eb75-8020-8008-d56a097cbcb0 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 3; resolved=false; posição (34452, 124). Datas das mensagens: 2026-10-23T17:50:34.061Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Entrada numérica do nível atual.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-03] Nível do personagem
> Entrada numérica do nível atual. Alimenta a tabela de Proficiência, os máximos de recursos e a liberação de habilidades básicas/escolhíveis. Mudar o nível não escolhe o Grau de uma Técnica: esse Grau é informado pelo jogador conforme treinamentos.

## PENPOT-004

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Navigation / Tab / 0 — 478b36c0-ebbf-80ef-8008-d577b27ddb0d (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 4; resolved=false; posição (33372, 252). Datas das mensagens: 2026-10-23T17:50:34.552Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER.
- Interpretação: As cinco abas mudam a área exibida, mantendo o mesmo personagem e os dados já preenchidos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-001; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-04] Navegação compartilhada
> As cinco abas mudam a área exibida, mantendo o mesmo personagem e os dados já preenchidos. Na implementação, preserve a especialização escolhida; os destinos fixos Emissora do protótipo são exemplos. A aba ativa recebe o destaque escuro.

## PENPOT-005

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Resources / PONTOS DE VIDA — 1078c1b9-eb75-8020-8008-d56aa0879e60 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 5; resolved=false; posição (33372, 348). Datas das mensagens: 2026-10-23T17:50:35.055Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Atual: saldo editável de PV.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-05] PV atuais e máximos
> Atual: saldo editável de PV. Máximo: resultado calculado pela seção 2.3 e ajustes válidos. Base = [(FOR/2 + CON + 1) × 2 + 10] + (nível − 1) × (CON + FOR/2). Some o total manual de PV máximos e os automáticos aplicáveis. Aumentos permanentes são retroativos e elevam atual/máximo pela mesma diferença, preservando o dano sofrido. PV temporários ficam no terceiro campo deste card, como saldo separado, sem somar ao máximo.

## PENPOT-006

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Resources / ESTAMINA — 1078c1b9-eb75-8020-8008-d56aa0b5acbc (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 6; resolved=false; posição (33780, 348). Datas das mensagens: 2026-10-23T17:50:35.554Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Atual: PE disponíveis, editáveis durante o jogo.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-06] Estamina: PE atuais e máximos
> Atual: PE disponíveis, editáveis durante o jogo. No nível 1, base máxima = CON/2 + POD + 1; nos seguintes, piso(nível + CON/2 + POD), sem somar os totais anteriores. Some ajustes válidos de PE máximos. Aumento permanente eleva o saldo atual pela diferença do máximo, preservando o gasto já feito. PE temporários são saldo separado no terceiro campo; não somam ao máximo. Fonte: livro 2.3.

## PENPOT-007

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Resources / Individuality / EffectiveMaximum — 1078c1b9-eb75-8020-8008-d56aa0fea184 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 7; resolved=false; posição (34188, 348). Datas das mensagens: 2026-10-23T17:50:36.046Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: O máximo mostrado aqui é o disponível: PI máximo bruto, definido manualmente com o Mestre na Individualidade, menos PI reservado.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-07] PI disponível na Ficha Geral
> O máximo mostrado aqui é o disponível: PI máximo bruto, definido manualmente com o Mestre na Individualidade, menos PI reservado. PI atual é o saldo livre para gastar, compartilhado com Técnicas. PI temporários ficam no terceiro campo deste card e não aumentam o máximo bruto nem alteram a reserva. Não calcular o máximo bruto pelas Qualidades/Defeitos nem tratar reserva como gasto duplicado.

## PENPOT-008

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Section / ATRIBUTOS / Title — 1078c1b9-eb75-8020-8008-d56aa1993a9b (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 8; resolved=false; posição (33416, 525). Datas das mensagens: 2026-10-23T17:50:50.948Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: FOR, VEL, INT, CAR, CON, TEC e POD são valores editáveis, agora identificados pelo lápis em cada card.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-08] Sete atributos
> FOR, VEL, INT, CAR, CON, TEC e POD são valores editáveis, agora identificados pelo lápis em cada card. O próprio valor é o bônus usado nas fórmulas. Aumentos manuais devem ser incorporados ao atributo, sem duplicá-los em Outros ou no painel. Recalcule os resultados dependentes, incluindo bases e totais de Ataque/CD, quando um valor mudar.

## PENPOT-009

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Skills / Proficiency — 1078c1b9-eb75-8020-8008-d56aa332ff2d (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 9; resolved=false; posição (33732, 750). Datas das mensagens: 2026-10-23T17:50:51.471Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION, PLACEHOLDER.
- Interpretação: Resultado obtido pela tabela do nível do personagem.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-09] Proficiência
> Resultado obtido pela tabela do nível do personagem. O +2 é apenas o exemplo de nível 1. Somar Proficiência a uma perícia somente se ela estiver treinada; conservar as exceções explicitadas por uma habilidade.

## PENPOT-010

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Skills / Header / Attribute — 1078c1b9-eb75-8020-8008-d56aa392dede (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 10; resolved=false; posição (33628, 812). Datas das mensagens: 2026-10-23T17:50:51.987Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Cada linha aponta para o atributo indicado pelo livro; a sigla é uma referência ao valor atual daquele atributo.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-10] Atributo de cada perícia
> Cada linha aponta para o atributo indicado pelo livro; a sigla é uma referência ao valor atual daquele atributo. Não copiar o número como entrada independente. Resistências e Iniciativa também seguem esse padrão de perícia.

## PENPOT-011

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Skills / Header / Trained — 1078c1b9-eb75-8020-8008-d56aa3b98794 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 11; resolved=false; posição (33732, 812). Datas das mensagens: 2026-10-23T17:50:52.499Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Controle de treinamento por perícia.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-11] Coluna Treino
> Controle de treinamento por perícia. Marcar/desmarcar determina se a Proficiência entra no total daquela linha. O símbolo de marcação deve ser um controle real na implementação, com estado independente para cada uma das 23 perícias.

## PENPOT-012

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Skills / Header / Others — 478b36c0-ebbf-80ef-8008-d58447b87a60 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 12; resolved=false; posição (33824, 812). Datas das mensagens: 2026-10-23T17:50:53.037Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Entrada numérica assinada em cada uma das 23 linhas.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-12] Outros: bônus manual por perícia
> Entrada numérica assinada em cada uma das 23 linhas. Reúne o total manual aplicável de Talentos, habilidades escolhíveis, Variante e Personalidade. Somente o total é editável; não há campo de origem. Não repetir bônus já incluídos no atributo ou nos automáticos.

## PENPOT-013

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Skills / Header / Total — 1078c1b9-eb75-8020-8008-d56aa3db32e3 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 13; resolved=false; posição (33926, 812). Datas das mensagens: 2026-10-23T17:50:53.565Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Total = atributo atual + Proficiência se treinada + automáticos aplicáveis de básicas/Estilo + Outros digitado.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-13] Total da perícia
> Total = atributo atual + Proficiência se treinada + automáticos aplicáveis de básicas/Estilo + Outros digitado. É resultado de leitura. O total não inclui 1d20; o dado é rolado quando a ação pedir um teste. Recalcular sem aplicar automaticamente os efeitos das opções manuais.

## PENPOT-014

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Combat / PassiveDefense — 1078c1b9-eb75-8020-8008-d56abde8997c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 14; resolved=false; posição (34060, 804). Datas das mensagens: 2026-10-23T17:50:54.080Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Resultado = 6 + VEL + Proficiência se treinado em Esquiva + automáticos permanentes aplicáveis + bônus manual de Defesa passiva.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-14] Defesa passiva
> Resultado = 6 + VEL + Proficiência se treinado em Esquiva + automáticos permanentes aplicáveis + bônus manual de Defesa passiva. Não somar indiscriminadamente bônus condicionais da rolagem de Esquiva. O bônus do painel corresponde ao total permanente válido.

## PENPOT-015

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Combat / Movement — 1078c1b9-eb75-8020-8008-d56abe35f4e6 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 15; resolved=false; posição (34328, 804). Datas das mensagens: 2026-10-23T17:50:54.584Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Base do livro: 9 m + 1,5 × VEL, tratando VEL negativa como zero, com alterações válidas da modalidade e bônus manual do painel.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-15] Deslocamento normal
> Base do livro: 9 m + 1,5 × VEL, tratando VEL negativa como zero, com alterações válidas da modalidade e bônus manual do painel. Movimento extra de uma ativação amplia o turno, sem alterar esse deslocamento base. Não somar o mesmo bônus duas vezes.

## PENPOT-016

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Combat / Dodge — 1078c1b9-eb75-8020-8008-d56abe7ec421 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 16; resolved=false; posição (34060, 908). Datas das mensagens: 2026-10-23T17:50:55.083Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Mostrar o modificador do teste defensivo a partir da perícia Esquiva, automáticos e ajuste adicional válido do painel.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-16] Esquiva
> Mostrar o modificador do teste defensivo a partir da perícia Esquiva, automáticos e ajuste adicional válido do painel. O 1d20 pertence à rolagem. Não repetir aqui o bônus que já entrou em Outros de Esquiva.

## PENPOT-017

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Combat / Block — 1078c1b9-eb75-8020-8008-d56abecc216f (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 17; resolved=false; posição (34328, 908). Datas das mensagens: 2026-10-23T17:50:55.608Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Usa Técnica e treinamento em Luta, com Outros/automáticos aplicáveis e o bônus adicional de Bloqueio.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-17] Bloqueio
> Usa Técnica e treinamento em Luta, com Outros/automáticos aplicáveis e o bônus adicional de Bloqueio. Não duplicar o que já entrou em Luta. Na reação, a RD de Constituição segue a regra do livro; ela é condicional ao Bloqueio e não deve ser convertida em RD permanente na tabela abaixo de Condições.

## PENPOT-018

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Navigation / AbilitiesShortcut — 478b36c0-ebbf-80ef-8008-d58128275cfc (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 18; resolved=false; posição (34356, 740). Datas das mensagens: 2026-10-23T17:50:56.100Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Abre Talentos e Habilidades do mesmo personagem.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-001; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-18] Atalho Ver habilidades
> Abre Talentos e Habilidades do mesmo personagem. É um atalho de consulta durante o jogo. Preservar a especialização atual ao navegar, em vez de forçar o estado Emissora usado na demonstração.

## PENPOT-019

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: EXP / Sheet / ConditionRow / Default — 1078c1b9-eb75-8020-8008-d56ac079d6c5 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 19; resolved=false; posição (34060, 1116). Datas das mensagens: 2026-10-23T17:50:56.592Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Lista repetível de condições simultâneas.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; conteúdo e associação ao board revalidados no MCP em 2026-10-24 (thread aberta); node alvo, validação visual e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-19] Condições ativas
> Lista repetível de condições simultâneas. As duas linhas desenhadas são exemplos e não limitam a quantidade. Cada registro tem identificador próprio, nome, efeito, origem, duração e encerramento. + Condição abre o catálogo e acrescenta um registro, preservando os anteriores. Lápis edita somente o registro; × encerra/remove somente ele. Não interpretar automaticamente toda penalidade nem acumular aplicações da mesma condição sem respeitar sua regra.

## PENPOT-020

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Conditions / Explanation — 1078c1b9-eb75-8020-8008-d56ac104e2de (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 20; resolved=false; posição (34060, 1252). Datas das mensagens: 2026-10-23T17:51:17.170Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Origem e duração pertencem a cada condição, permitindo revisar ou encerrar registros separadamente.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; conteúdo e associação ao board revalidados no MCP em 2026-10-24 (thread aberta); node alvo, validação visual e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | GERAL-20] Efeitos temporários
> Origem e duração pertencem a cada condição, permitindo revisar ou encerrar registros separadamente. Com lista vazia, mostrar Nenhuma condição ativa e manter + Condição disponível. A lista cresce com o conteúdo; RD permanece abaixo dela. Efeitos não estruturados continuam descritos e aplicados conforme o texto aprovado.

## PENPOT-021

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses / PassiveDefense — 478b36c0-ebbf-80ef-8008-d5847ab4e45b (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 21; resolved=false; posição (33372, 1708). Datas das mensagens: 2026-10-23T17:51:17.658Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Total permanente manual que entra na Defesa passiva.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BONUS-01] Defesa passiva
> Total permanente manual que entra na Defesa passiva. Não usar bônus temporário de uma rolagem de Esquiva.
> Entrada: somente o total editável. Selecionar Talento, habilidade escolhível, Variante ou Personalidade não preenche este valor automaticamente.

## PENPOT-022

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses / Movement — 478b36c0-ebbf-80ef-8008-d5847af9e5d2 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 22; resolved=false; posição (33576, 1708). Datas das mensagens: 2026-10-23T17:51:18.152Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Ajuste manual do deslocamento normal em metros.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BONUS-02] Deslocamento
> Ajuste manual do deslocamento normal em metros. Não usar este campo para metros extras limitados ao turno.
> Entrada: somente o total editável. Selecionar Talento, habilidade escolhível, Variante ou Personalidade não preenche este valor automaticamente.

## PENPOT-023

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses / Dodge — 478b36c0-ebbf-80ef-8008-d5847b3f5f5d (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 23; resolved=false; posição (33780, 1708). Datas das mensagens: 2026-10-23T17:51:18.651Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Adicional manual da defesa por Esquiva.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BONUS-03] Esquiva
> Adicional manual da defesa por Esquiva. Não repetir bônus já incluídos na perícia.
> Entrada: somente o total editável. Selecionar Talento, habilidade escolhível, Variante ou Personalidade não preenche este valor automaticamente.

## PENPOT-024

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses / Block — 478b36c0-ebbf-80ef-8008-d5847b872cf9 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 24; resolved=false; posição (33984, 1708). Datas das mensagens: 2026-10-23T17:51:19.145Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Adicional manual do teste de Bloqueio.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BONUS-04] Bloqueio
> Adicional manual do teste de Bloqueio. Não repetir bônus já incluídos em Luta.
> Entrada: somente o total editável. Selecionar Talento, habilidade escolhível, Variante ou Personalidade não preenche este valor automaticamente.

## PENPOT-025

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses / LifeMaximum — 478b36c0-ebbf-80ef-8008-d5847bcbfed4 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 25; resolved=false; posição (34188, 1708). Datas das mensagens: 2026-10-23T17:51:19.677Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Total manual adicional ao máximo de PV; pode representar valores positivos ou negativos válidos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BONUS-05] PV máximos
> Total manual adicional ao máximo de PV; pode representar valores positivos ou negativos válidos. Não é PV temporário.
> Entrada: somente o total editável. Selecionar Talento, habilidade escolhível, Variante ou Personalidade não preenche este valor automaticamente.

## PENPOT-026

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses / StaminaMaximum — 478b36c0-ebbf-80ef-8008-d5847c11116b (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 26; resolved=false; posição (34392, 1708). Datas das mensagens: 2026-10-23T17:51:20.203Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Total manual adicional ao máximo de Estamina.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BONUS-06] PE máximos
> Total manual adicional ao máximo de Estamina. Não representa o gasto atual de PE.
> Entrada: somente o total editável. Selecionar Talento, habilidade escolhível, Variante ou Personalidade não preenche este valor automaticamente.

## PENPOT-027

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses/DamageReduction — 478b36c0-ebbf-80ef-8008-d5847c5d407e (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 27; resolved=true; posição (33984, 1772). Datas das mensagens: 2026-10-23T17:51:20.701Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Campo removido na RQ-044. Campo retirado: preservar como histórico, não implementar a versão antiga.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: HISTORICAL / SUPERSEDED conforme nota explícita.

Comentário original:

> [DEV RQ-043 | BONUS-07] RD escolhível — RETIRADO
> Campo removido na RQ-044. RD específica passa à tabela abaixo de Condições, com controles por tipo/contexto. Esta nota é histórica e foi resolvida; não implementar o campo antigo.

## PENPOT-028

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Resource / Temporary — f5beac06-6a21-802c-8008-d5c4a2de39b6 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 28; resolved=false; posição (33636, 416). Datas das mensagens: 2026-10-23T17:51:21.207Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Saldo manual no campo PV TEMP.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BONUS-08] PV temporários
> Saldo manual no campo PV TEMP. do card superior de Pontos de Vida; substitui o antigo campo inferior. Não soma aos PV atuais/máximos. Se a regra mandar conservar apenas o maior valor, não acumular concessões. Registrar e consumir conforme origem/duração do efeito, sem inferir bônus de textos de Talentos, habilidades, Variante ou Personalidade.

## PENPOT-029

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses/Attack — 478b36c0-ebbf-80ef-8008-d5847ceadf46 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 29; resolved=true; posição (33372, 1868). Datas das mensagens: 2026-10-23T17:51:21.700Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Campo removido na RQ-044. Campo retirado: preservar como histórico, não implementar a versão antiga.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: HISTORICAL / SUPERSEDED conforme nota explícita.

Comentário original:

> [DEV RQ-043 | BONUS-09] Ataques gerais — RETIRADO
> Campo removido na RQ-044. Este ajuste não pertence mais ao painel da Ficha Geral. Esta nota é histórica e foi resolvida; não implementar o campo antigo.

## PENPOT-030

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses/Damage — 478b36c0-ebbf-80ef-8008-d5847d2e1923 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 30; resolved=true; posição (33678, 1868). Datas das mensagens: 2026-10-23T17:51:22.234Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Campo removido na RQ-044. Campo retirado: preservar como histórico, não implementar a versão antiga.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: HISTORICAL / SUPERSEDED conforme nota explícita.

Comentário original:

> [DEV RQ-043 | BONUS-10] Dano geral — RETIRADO
> Campo removido na RQ-044. Este ajuste não pertence mais ao painel da Ficha Geral. Esta nota é histórica e foi resolvida; não implementar o campo antigo.

## PENPOT-031

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses/CriticalMargin — 478b36c0-ebbf-80ef-8008-d5847d7973ef (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 31; resolved=true; posição (33984, 1868). Datas das mensagens: 2026-10-23T17:51:22.740Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Campo removido na RQ-044. Campo retirado: preservar como histórico, não implementar a versão antiga.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: HISTORICAL / SUPERSEDED conforme nota explícita.

Comentário original:

> [DEV RQ-043 | BONUS-11] Margem crítica — RETIRADO
> Campo removido na RQ-044. Este ajuste não pertence mais ao painel da Ficha Geral. Esta nota é histórica e foi resolvida; não implementar o campo antigo.

## PENPOT-032

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses/CriticalMultiplier — 478b36c0-ebbf-80ef-8008-d5847dbf3e94 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 32; resolved=true; posição (34290, 1868). Datas das mensagens: 2026-10-23T17:51:23.234Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Campo removido na RQ-044. Campo retirado: preservar como histórico, não implementar a versão antiga.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: HISTORICAL / SUPERSEDED conforme nota explícita.

Comentário original:

> [DEV RQ-043 | BONUS-12] Multiplicador crítico — RETIRADO
> Campo removido na RQ-044. Este ajuste não pertence mais ao painel da Ficha Geral. Esta nota é histórica e foi resolvida; não implementar o campo antigo.

## PENPOT-033

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Identity / Title — 1078c1b9-eb75-8020-8008-d56a0d2ce8a3 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 33; resolved=false; posição (34772, 125). Datas das mensagens: 2026-10-23T17:53:26.636Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Esta aba guarda a Base do poder: conceito, limites, Fonte, Recuperação, Conversão, Qualidades e Defeitos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-001; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-01] Montagem da Individualidade
> Esta aba guarda a Base do poder: conceito, limites, Fonte, Recuperação, Conversão, Qualidades e Defeitos. Técnicas são aplicações cadastradas na aba própria. Especialização e Estilo vêm de Talentos e Habilidades; os dados devem ser compartilhados, sem cópias independentes.

## PENPOT-034

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / SpecializationLinked — 1078c1b9-eb75-8020-8008-d56af708b5ea (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 34; resolved=false; posição (34772, 348). Datas das mensagens: 2026-10-23T17:53:27.129Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Leitura da especialização escolhida em Talentos e Habilidades.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-001; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-02] Especialização vinculada
> Leitura da especialização escolhida em Talentos e Habilidades. Trocar essa escolha deve atualizar as básicas e esta referência. A Base não tem um segundo seletor independente de especialização.

## PENPOT-035

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / StyleLinked — 1078c1b9-eb75-8020-8008-d56af73d4c03 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 35; resolved=false; posição (35180, 348). Datas das mensagens: 2026-10-23T17:53:27.624Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Leitura do Estilo de Domínio escolhido.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-03] Estilo vinculado
> Leitura do Estilo de Domínio escolhido. Seus efeitos aplicáveis são automáticos entre as opções da ficha. Considerar nível, gatilho e alternativas internas da regra; não aplicar simultaneamente todos os efeitos de todos os Estilos.

## PENPOT-036

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / MaximumPI — 1078c1b9-eb75-8020-8008-d56d2ebdda93 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 36; resolved=false; posição (35588, 348). Datas das mensagens: 2026-10-23T17:53:28.121Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Entrada manual definida pelo jogador com o Mestre.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-04] PI máximo bruto editável
> Entrada manual definida pelo jogador com o Mestre. É a fonte do máximo bruto exibido em Técnicas. Na Ficha Geral, descontar o PI reservado deste valor. Não substituir a escolha por uma fórmula automática de Potencial, Qualidades ou Defeitos.

## PENPOT-037

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / Base / Description — 1078c1b9-eb75-8020-8008-d56af84f1280 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 37; resolved=false; posição (34796, 592). Datas das mensagens: 2026-10-23T17:53:28.623Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Texto livre que descreve o que a Individualidade faz naturalmente.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-05] Conceito da Base
> Texto livre que descreve o que a Individualidade faz naturalmente. É referência para julgar Técnicas e Modificações compatíveis, não um comando para gerar bônus numéricos automaticamente.

## PENPOT-038

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / Limits / Copy — 1078c1b9-eb75-8020-8008-d56d2f8565ca (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 38; resolved=false; posição (34796, 740). Datas das mensagens: 2026-10-23T17:53:29.107Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Texto que registra fronteiras estruturais do poder.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-06] Limites fundamentais
> Texto que registra fronteiras estruturais do poder. São distintos das Limitações específicas usadas no orçamento de uma Técnica. Não concedem Espaços adicionais por si só.

## PENPOT-039

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / Source — 1078c1b9-eb75-8020-8008-d56af903eb21 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 39; resolved=false; posição (35588, 540). Datas das mensagens: 2026-10-23T17:53:29.598Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Entrada descritiva da origem/combustível do poder.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-07] Fonte
> Entrada descritiva da origem/combustível do poder. Compartilhada com os registros de uso. Nomear uma Fonte não recarrega PI automaticamente; usar a regra de Recuperação aprovada.

## PENPOT-040

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / Recovery — 1078c1b9-eb75-8020-8008-d56af933136c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 40; resolved=false; posição (35588, 636). Datas das mensagens: 2026-10-23T17:53:30.086Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Registra condição, ação, intervalo e quantidade de recuperação de PI acordados.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-08] Recuperação
> Registra condição, ação, intervalo e quantidade de recuperação de PI acordados. Deve ser consultável durante o jogo. O design não executa recuperação nem assume que qualquer descanso restaura todo o PI.

## PENPOT-041

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / Conversion — 1078c1b9-eb75-8020-8008-d56d2fd9e062 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 41; resolved=false; posição (35588, 740). Datas das mensagens: 2026-10-23T17:53:30.577Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER.
- Interpretação: Taxa registrada de PE pagos para PI recebidos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-09] Conversão corporal
> Taxa registrada de PE pagos para PI recebidos. O exemplo é 1 PE → 1 PI. Converter exige pagamento real de PE e respeita a capacidade livre após a reserva; não cria uma conversão universal de PI para PE.

## PENPOT-042

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / BaseAttack — 478b36c0-ebbf-80ef-8008-d5b1e82a339e (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 42; resolved=false; posição (35060, 924). Datas das mensagens: 2026-10-23T17:53:31.111Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Referência antes do bônus da Individualidade: 1d20 + atributo de Ataque escolhido + Proficiência quando aplicável à perícia usada.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-10] Ataque base
> Referência antes do bônus da Individualidade: 1d20 + atributo de Ataque escolhido + Proficiência quando aplicável à perícia usada. Exemplo: Poder 4 e Proficiência +2 = 1d20 +6. O campo Bônus de Ataque, nesta mesma seção, alimenta o Ataque final; o antigo ajuste de ataques gerais da Ficha Geral foi retirado. Aplicar cada efeito uma vez.

## PENPOT-043

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / AttackAttribute — 478b36c0-ebbf-80ef-8008-d5b1e8762674 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 43; resolved=false; posição (34772, 924). Datas das mensagens: 2026-10-23T17:53:31.612Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Seleção independente do atributo usado pela CD.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-11] Atributo do Ataque base
> Seleção independente do atributo usado pela CD. Definido com o Mestre conforme a aplicação, sem trocar a cada uso pelo maior valor. Atualizar a base e o resultado final do Ataque quando o valor do atributo mudar. O popup atual demonstra as sete opções.

## PENPOT-044

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / BaseCD — 478b36c0-ebbf-80ef-8008-d5b1e8bdcb8e (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 44; resolved=false; posição (35060, 1020). Datas das mensagens: 2026-10-23T17:53:32.108Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION, CONTENT.
- Interpretação: Resultado antes do bônus da Individualidade: 10 + Proficiência + atributo de CD escolhido.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-12] CD base
> Resultado antes do bônus da Individualidade: 10 + Proficiência + atributo de CD escolhido. Exemplo: 10 +2 +4 = 16. Somar o campo Bônus de CD desta seção para obter CD final. É dificuldade de resistência do alvo; não uma rolagem de ataque. Exceções de uma aplicação seguem a descrição da Técnica.

## PENPOT-045

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / CDAttribute — 478b36c0-ebbf-80ef-8008-d5b1e9047a2d (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 45; resolved=false; posição (34772, 1020). Datas das mensagens: 2026-10-23T17:53:32.597Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Seleção do atributo que alimenta a CD, independente do atributo de Ataque.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-13] Atributo da CD base
> Seleção do atributo que alimenta a CD, independente do atributo de Ataque. A escolha é estável e coerente com o poder, aprovada pelo Mestre. O seletor é compartilhado visualmente, mas deve alterar somente o campo que o abriu e recalcular sua base e resultado final.

## PENPOT-046

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: EXP / Sheet / BaseTrait / Default — 1078c1b9-eb75-8020-8008-d56d313947b4 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 46; resolved=false; posição (34772, 1260). Datas das mensagens: 2026-10-23T17:53:33.114Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cada registro guarda nome, Grau Q1–Q5, vantagem natural e aplicações favorecidas.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-14] Qualidades modulares
> Cada registro guarda nome, Grau Q1–Q5, vantagem natural e aplicações favorecidas. Só uma Qualidade diretamente relacionada pode reduzir o custo de uma Modificação conforme 4.4. Não preencher PI máximo nem bônus da ficha automaticamente ao cadastrar o texto.

## PENPOT-047

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Base / Defect / Overheat — 1078c1b9-eb75-8020-8008-d56d32fb0260 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 47; resolved=false; posição (35384, 1260). Datas das mensagens: 2026-10-23T17:53:33.833Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cada registro guarda nome, Grau D1–D5, gatilho e consequência.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-15] Defeitos modulares
> Cada registro guarda nome, Grau D1–D5, gatilho e consequência. O jogador consulta e aplica o prejuízo quando a condição ocorrer. Defeitos da Base não geram novamente Espaços na Técnica.

## PENPOT-048

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: ModalTrigger / Quality — 1078c1b9-eb75-8020-8008-d571b0544610 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 48; resolved=false; posição (35172, 1196). Datas das mensagens: 2026-10-23T17:53:34.330Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Abre diretamente a criação de Qualidade.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-16] Criar Qualidade
> Abre diretamente a criação de Qualidade. Nome, Grau e vantagem natural são campos obrigatórios; aplicações favorecidas descrevem onde a Qualidade pode ser relevante. Confirmar cria mais um módulo, preservando os existentes.

## PENPOT-049

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: ModalTrigger / Defect — 1078c1b9-eb75-8020-8008-d571b0af53b9 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 49; resolved=false; posição (35784, 1196). Datas das mensagens: 2026-10-23T17:54:01.436Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER.
- Interpretação: Abre diretamente a criação de Defeito, com nome, Grau, gatilho e consequência.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | BASE-17] Criar Defeito
> Abre diretamente a criação de Defeito, com nome, Grau, gatilho e consequência. Confirmar cria mais um módulo. Os cartões vazios são exemplos de expansão e não um limite de duas Qualidades ou dois Defeitos.

## PENPOT-050

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: Identity / Title — 478b36c0-ebbf-80ef-8008-d576f6b4641c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 50; resolved=false; posição (33372, 4325). Datas das mensagens: 2026-10-23T17:54:01.949Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Esta aba concentra especialização, Estilo, Variante, Personalidade, habilidades e Talentos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-01] Escolhas do personagem
> Esta aba concentra especialização, Estilo, Variante, Personalidade, habilidades e Talentos. Básicas e Estilo têm efeitos automáticos aplicáveis. Talentos, escolhíveis, Variante e Personalidade apenas registram as opções: seus ajustes são preenchidos manualmente na Ficha Geral.

## PENPOT-051

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: Specialization / Select — 478b36c0-ebbf-80ef-8008-d576f786bc64 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 51; resolved=false; posição (33372, 4548). Datas das mensagens: 2026-10-23T17:54:02.457Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Abre Emissora, Transformação e Mutante.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-02] Escolher especialização
> Abre Emissora, Transformação e Mutante. Confirmar seleciona a lista correspondente de básicas e vincula a Base. Na implementação, conservar esse estado entre abas. As três pranchas são variantes do mesmo componente de tela, não três personagens diferentes.

## PENPOT-052

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: Specialization / Style — 478b36c0-ebbf-80ef-8008-d576f7be74fe (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 52; resolved=false; posição (33780, 4548). Datas das mensagens: 2026-10-23T17:54:02.963Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Campo de seleção do Estilo.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

- Decisão vinculada: DECISION-029.

Comentário original:

> [DEV RQ-043 | TALENTOS-03] Escolher Estilo de Domínio
> Campo de seleção do Estilo. Sua aplicação automática deve respeitar nível, alternativas internas e condições do livro. O design representa o campo, mas não contém um catálogo completo e funcional de Estilos; essa seleção precisa receber dados reais no desenvolvimento.

## PENPOT-053

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: Specialization / Granted — 478b36c0-ebbf-80ef-8008-d576f7f5e1f3 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 53; resolved=false; posição (34188, 4548). Datas das mensagens: 2026-10-23T17:54:03.471Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Indicador calculado das básicas já liberadas pela especialização e nível.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-04] Contagem das básicas
> Indicador calculado das básicas já liberadas pela especialização e nível. Não conceder todas no nível 1. As seis faixas demonstradas são 1, 3, 5, 7, 9 e 12; mostrar recebida ou futura conforme o nível atual.

## PENPOT-054

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: EXP / Sheet / PersonalOption / Summary — 478b36c0-ebbf-80ef-8008-d58874285362 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 54; resolved=false; posição (33372, 4788). Datas das mensagens: 2026-10-23T17:54:03.983Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Cartão da Variante escolhida: nome e benefícios/alterações.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-05] Variante Pessoal
> Cartão da Variante escolhida: nome e benefícios/alterações. Abre seleção das seis opções do livro, com criação personalizada. Selecionar registra os dados; aplicar os ajustes manualmente no atributo, Outros ou painel adequado. Não conceder os mesmos benefícios outra vez ao trocar de aba.

## PENPOT-055

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: Personality / Passives — 478b36c0-ebbf-80ef-8008-d588757ec874 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 55; resolved=false; posição (33780, 4788). Datas das mensagens: 2026-10-23T17:54:04.472Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Mostra nome, traço, bônus e penalidades da Personalidade.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-06] Personalidade: passivos
> Mostra nome, traço, bônus e penalidades da Personalidade. A seleção deve atualizar este cartão e a habilidade vinculada juntos. Os efeitos permanecem manuais; quando um efeito substituir uma base, respeitar essa regra ao calcular o ajuste, em vez de somar duas bases.

## PENPOT-056

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: EXP / Sheet / Personality / Ability — 478b36c0-ebbf-80ef-8008-d58875ac9339 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 56; resolved=false; posição (34188, 4788). Datas das mensagens: 2026-10-23T17:54:04.957Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Separar ativação/gatilho, efeito, custos, usos e recuperação dos passivos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-07] Personalidade: habilidade vinculada
> Separar ativação/gatilho, efeito, custos, usos e recuperação dos passivos. Contador é manual quando houver usos limitados. Para habilidade passiva ou sem limite, mostrar Não se aplica; não inventar cargas, ação ou recarga.

## PENPOT-057

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: Personality / IndividualityConnection — 478b36c0-ebbf-80ef-8008-d588773cdf3c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 57; resolved=false; posição (33372, 5228). Datas das mensagens: 2026-10-23T17:54:05.450Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Texto editável que explica como a Personalidade se relaciona com o poder.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-08] Relação com a Individualidade
> Texto editável que explica como a Personalidade se relaciona com o poder. É registro narrativo exigido pela opção, sem bônus automático adicional.

## PENPOT-058

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: EXP / Sheet / SpecializationBasic / Default — 478b36c0-ebbf-80ef-8008-d57745b425ea (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 58; resolved=false; posição (33372, 5444). Datas das mensagens: 2026-10-23T17:54:05.945Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Cartões recebidos conforme especialização e nível.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-09] Básicas automáticas
> Cartões recebidos conforme especialização e nível. Receber automaticamente não elimina escolhas internas exigidas pela regra. Mostrar os efeitos futuros sem ativá-los; aplicar apenas os efeitos válidos da básica já liberada.

## PENPOT-059

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: Choices / OpenCatalog — 478b36c0-ebbf-80ef-8008-d57747ac348c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 59; resolved=false; posição (34316, 5988). Datas das mensagens: 2026-10-23T17:54:06.439Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Abre o catálogo da especialização atual.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-10] Habilidades escolhíveis
> Abre o catálogo da especialização atual. Conferir nível e requisitos antes de confirmar. O exemplo de nível 1 permite consulta, mas só libera a escolha a partir do nível 2. Selecionar registra a habilidade; não altera automaticamente resultados da ficha.

## PENPOT-060

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: Choices / Future / Locked — 478b36c0-ebbf-80ef-8008-d577488d5348 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 60; resolved=false; posição (34196, 6116). Datas das mensagens: 2026-10-23T17:54:06.932Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Estado informativo de uma escolha ainda indisponível pelo nível.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-11] Escolha futura bloqueada
> Estado informativo de uma escolha ainda indisponível pelo nível. Desativar a ação de adquirir, explicar o requisito e preservar a consulta ao catálogo. Criar personalizado não deve contornar o requisito.

## PENPOT-061

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: Talents / OpenSelector — 478b36c0-ebbf-80ef-8008-d57748ee4d43 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 61; resolved=false; posição (34316, 6268). Datas das mensagens: 2026-10-23T17:54:07.421Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Abre o seletor com busca, prévia e criação personalizada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-12] Selecionar Talentos
> Abre o seletor com busca, prévia e criação personalizada. O início demonstrado tem duas escolhas, mas a quantidade futura segue a progressão do livro. Registrar a opção e aplicar seus bônus manualmente; descrições condicionais não viram bônus permanentes.

## PENPOT-062

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Emissora / Review — `478b36c0-ebbf-80ef-8008-d576f5da5c6a`.
- Target/Node: EXP / Sheet / ChoiceRecord / Default — 478b36c0-ebbf-80ef-8008-d5774f59f838 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 62; resolved=false; posição (33372, 6332). Datas das mensagens: 2026-10-23T17:54:07.900Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cartão com nome, requisitos, efeito e condições da opção registrada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-13] Registro de Talento
> Cartão com nome, requisitos, efeito e condições da opção registrada. Um espaço vazio é ação de escolher, não um Talento sem nome. Usar dados compartilhados com o catálogo e preservar texto de custos/limites.

## PENPOT-063

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Transformação / Review — `478b36c0-ebbf-80ef-8008-d576fac1633a`.
- Target/Node: Identity / Title — 478b36c0-ebbf-80ef-8008-d576fb859548 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 63; resolved=false; posição (34772, 4325). Datas das mensagens: 2026-10-23T17:54:08.387Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Mesmo funcionamento da vista Emissora, com básicas e catálogo escolhível de Transformação.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-14] Variante de tela: Transformação
> Mesmo funcionamento da vista Emissora, com básicas e catálogo escolhível de Transformação. As notas TALENTOS explicam os campos comuns. Na implementação é o mesmo personagem/tela com especialização diferente; não duplicar saldos ou bônus ao navegar.

## PENPOT-064

- Frame/Node: RQ-037 / Sheet / Talentos e Especialização / Mutante / Review — `478b36c0-ebbf-80ef-8008-d576fff8ae98`.
- Target/Node: Identity / Title — 478b36c0-ebbf-80ef-8008-d57700cf46f4 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 64; resolved=false; posição (36172, 4325). Datas das mensagens: 2026-10-23T17:54:08.877Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Mesmo funcionamento da vista Emissora, com básicas e catálogo escolhível de Mutante.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002 / UX-006; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TALENTOS-15] Variante de tela: Mutante
> Mesmo funcionamento da vista Emissora, com básicas e catálogo escolhível de Mutante. As notas TALENTOS explicam os campos comuns. Atualizar as básicas da especialização escolhida, mantendo registros e saldos do personagem.

## PENPOT-065

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: Identity / Title — 1078c1b9-eb75-8020-8008-d56a12b2829c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 65; resolved=false; posição (37572, 125). Datas das mensagens: 2026-10-23T17:54:09.388Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Consulta de progressão, treinamentos, inventário e notas da campanha.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-001; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-01] Evolução e equipamento
> Consulta de progressão, treinamentos, inventário e notas da campanha. Usa o mesmo personagem das demais abas. O histórico de exemplo não é um catálogo de custos aprovados.

## PENPOT-066

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: Progress / TrainingPoints — 1078c1b9-eb75-8020-8008-d56b33f59134 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 66; resolved=false; posição (37572, 348). Datas das mensagens: 2026-10-23T17:54:09.875Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, CALCULATION, PLACEHOLDER, CONTENT.
- Interpretação: Recebidos é entrada manual acumulada.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-02] Saldo de PT
> Recebidos é entrada manual acumulada. Disponível = PT recebidos − soma dos PT efetivamente gastos no histórico. O exemplo 25 −8 =17 é ilustrativo. Registrar cada compra uma vez e separar compra confirmada de simples consulta ou seleção no catálogo.

## PENPOT-067

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: Progress / Experience — 1078c1b9-eb75-8020-8008-d56b3423f8f7 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 67; resolved=false; posição (37980, 348). Datas das mensagens: 2026-10-23T17:54:55.108Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Entrada manual para recompensas da campanha.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-03] Experiência
> Entrada manual para recompensas da campanha. A atualização do nível precisa seguir a progressão escolhida; o campo não autoriza inventar conversão automática entre XP, PT e Grau de Técnica.

## PENPOT-068

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: Equipment / Money — 1078c1b9-eb75-8020-8008-d56b34546392 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 68; resolved=false; posição (38388, 348). Datas das mensagens: 2026-10-23T17:54:55.609Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT, OPEN_DECISION.
- Interpretação: Saldo editável de recursos financeiros.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-04] Dinheiro
> Saldo editável de recursos financeiros. Preço de um item e registro no inventário são dados distintos do saldo. O desenho não define um fluxo de compra com débito automático; não deduzir dinheiro ao apenas consultar ou pré-selecionar um item.

## PENPOT-069

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: Training / History / Header / REGISTRO — 1078c1b9-eb75-8020-8008-d56b36923737 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 69; resolved=false; posição (37588, 616). Datas das mensagens: 2026-10-23T17:54:56.237Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Linhas com registro, categoria e PT gastos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-05] Histórico de treinamentos
> Linhas com registro, categoria e PT gastos. Devem identificar a compra confirmada e seu custo real. Os 4 PT das amostras de Técnicas não são regra de aprendizado; consultar o catálogo aprovado. Grau da Técnica continua selecionável pelo jogador conforme seus treinamentos.

## PENPOT-070

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: ModalTrigger / Training — 1078c1b9-eb75-8020-8008-d571aed5e65e (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 70; resolved=false; posição (38180, 540). Datas das mensagens: 2026-10-23T17:54:56.757Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Abre seleção de treinamento, com pré-requisitos, custo em PT e criação personalizada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-06] Adicionar treinamento
> Abre seleção de treinamento, com pré-requisitos, custo em PT e criação personalizada. Confirmar uma compra deve gerar um registro único no histórico e atualizar o disponível. A simples criação de uma opção personalizada não representa comprá-la.

## PENPOT-071

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: ChoicesSummary / Open — 478b36c0-ebbf-80ef-8008-d577bf61777b (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 71; resolved=false; posição (38412, 788). Datas das mensagens: 2026-10-23T17:54:57.384Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Navega para Talentos e Habilidades, onde são geridas as opções.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-001; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-07] Atalho para escolhas
> Navega para Talentos e Habilidades, onde são geridas as opções. Este painel não mantém uma segunda lista independente de Talentos.

## PENPOT-072

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: Equipment / Inventory / Header / ITEM — 1078c1b9-eb75-8020-8008-d56b3bc58fed (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 72; resolved=false; posição (37588, 1040). Datas das mensagens: 2026-10-23T17:54:57.916Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, OPEN_DECISION.
- Interpretação: Cada linha guarda item, quantidade, peso, estado e observação.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-08] Inventário
> Cada linha guarda item, quantidade, peso, estado e observação. Preservar propriedades, munição e condições de uso quando existirem. Peso desconhecido aparece como não informado, sem assumir zero. O design não define automaticamente todo o sistema de carga.

## PENPOT-073

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: ModalTrigger / Equipment — 1078c1b9-eb75-8020-8008-d571af6fea04 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 73; resolved=false; posição (38556, 964). Datas das mensagens: 2026-10-23T17:54:58.427Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Abre catálogo e criação personalizada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-09] Adicionar equipamento
> Abre catálogo e criação personalizada. A seleção adiciona o registro ao inventário na implementação; respeitar quantidade e informações próprias do item. Não pressupor equipar, disparar, consumir ou comprar ao apenas selecionar.

## PENPOT-074

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: Campaign / Notes / Copy — 1078c1b9-eb75-8020-8008-d56b441d3dd1 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 74; resolved=false; posição (37588, 1444). Datas das mensagens: 2026-10-23T17:54:58.974Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Área livre para pistas, contatos e lembretes do jogador.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-10] Anotações da campanha
> Área livre para pistas, contatos e lembretes do jogador. Texto persistente sem cálculo ou aplicação automática de regras.

## PENPOT-075

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: Campaign / Popularity — 1078c1b9-eb75-8020-8008-d56b447cba5d (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 75; resolved=false; posição (38388, 1396). Datas das mensagens: 2026-10-23T17:54:59.469Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Valor manual da campanha.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-11] Popularidade
> Valor manual da campanha. Não derivar de Carisma, personalidade ou inventário sem uma regra explícita da campanha.

## PENPOT-076

- Frame/Node: RQ-034 / Sheet / Evolução e equipamento / Review — `1078c1b9-eb75-8020-8008-d56a1153f622`.
- Target/Node: Campaign / SuccessPoints — 1078c1b9-eb75-8020-8008-d56b44c4158f (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 76; resolved=false; posição (38388, 1492). Datas das mensagens: 2026-10-23T17:54:59.953Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Saldo manual do recurso social/de campanha.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | EVOLUCAO-12] Pontos de Sucesso
> Saldo manual do recurso social/de campanha. Registrar concessões e gastos conforme a regra usada; não confundir com XP, PT, PE ou PI.

## PENPOT-077

- Frame/Node: RQ-040 / Sheet / Técnicas / Review — `1078c1b9-eb75-8020-8008-d56d29be0382`.
- Target/Node: Identity / Title — 1078c1b9-eb75-8020-8008-d56d2a57b535 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 77; resolved=false; posição (36172, 125). Datas das mensagens: 2026-10-23T17:55:00.711Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Área de consulta rápida das Técnicas registradas.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TECNICAS-01] Lista de Técnicas
> Área de consulta rápida das Técnicas registradas. Os cartões mostram o necessário para usar; clicar abre detalhes. Criação, orçamento de Espaços e seleção de Modificações ficam em modais. Quantidade disponível e Grau são decisões separadas.

## PENPOT-078

- Frame/Node: RQ-040 / Sheet / Técnicas / Review — `1078c1b9-eb75-8020-8008-d56d29be0382`.
- Target/Node: TechniqueEnergy / Current — 1078c1b9-eb75-8020-8008-d56d2cc0c054 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 78; resolved=false; posição (36172, 348). Datas das mensagens: 2026-10-23T17:55:01.258Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Saldo livre para gastar, igual ao PI atual da Ficha Geral.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TECNICAS-02] PI atual compartilhado
> Saldo livre para gastar, igual ao PI atual da Ficha Geral. Atualizar manualmente os gastos/recuperações na implementação prevista. Abrir detalhes ou cadastrar Técnica não gasta PI por si só.

## PENPOT-079

- Frame/Node: RQ-040 / Sheet / Técnicas / Review — `1078c1b9-eb75-8020-8008-d56d29be0382`.
- Target/Node: TechniqueEnergy / Reserved — 1078c1b9-eb75-8020-8008-d56d2cf36149 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 79; resolved=false; posição (36580, 348). Datas das mensagens: 2026-10-23T17:55:01.789Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Quantidade comprometida com efeitos mantidos/reservados.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TECNICAS-03] PI reservado
> Quantidade comprometida com efeitos mantidos/reservados. Está indisponível para outros gastos enquanto o compromisso existir. O máximo disponível da Ficha Geral é máximo bruto − reservado; não descontar a reserva outra vez do saldo que já representa energia livre.

## PENPOT-080

- Frame/Node: RQ-040 / Sheet / Técnicas / Review — `1078c1b9-eb75-8020-8008-d56d29be0382`.
- Target/Node: TechniqueEnergy / Maximum — 1078c1b9-eb75-8020-8008-d56d2d25ca8f (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 80; resolved=false; posição (36988, 348). Datas das mensagens: 2026-10-23T17:55:02.297Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Reflete o valor manual definido na aba Individualidade.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TECNICAS-04] PI máximo bruto
> Reflete o valor manual definido na aba Individualidade. Este campo e o da Base devem representar o mesmo dado. Na Ficha Geral o rótulo máximo mostra o valor após descontar a reserva, por decisão do usuário.

## PENPOT-081

- Frame/Node: RQ-040 / Sheet / Técnicas / Review — `1078c1b9-eb75-8020-8008-d56d29be0382`.
- Target/Node: Techniques / AvailableCreations — 478b36c0-ebbf-80ef-8008-d58ef65ed54f (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 81; resolved=false; posição (36172, 444). Datas das mensagens: 2026-10-23T17:55:02.789Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Metadado manual sobre quantas Técnicas o personagem ainda pode criar.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TECNICAS-05] Quantidade disponível para criar
> Metadado manual sobre quantas Técnicas o personagem ainda pode criar. Não derivar essa quantidade do Grau de uma Técnica. O formulário de criação não deve restaurar os campos removidos de treinamento, PT ou quantidade.

## PENPOT-082

- Frame/Node: RQ-040 / Sheet / Técnicas / Review — `1078c1b9-eb75-8020-8008-d56d29be0382`.
- Target/Node: ModalTrigger / Technique — 1078c1b9-eb75-8020-8008-d571b1641cc9 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 82; resolved=false; posição (37156, 492). Datas das mensagens: 2026-10-23T17:55:03.336Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Abre diretamente a criação em quatro etapas: Identificação, Parâmetros, Descrição, Espaços e revisão.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TECNICAS-06] Nova Técnica
> Abre diretamente a criação em quatro etapas: Identificação, Parâmetros, Descrição, Espaços e revisão. Na implementação, manter um rascunho único ao avançar/voltar. Cadastrar uma Técnica não corresponde a executar seu efeito nem pagar seu PI de uso.

## PENPOT-083

- Frame/Node: RQ-040 / Sheet / Técnicas / Review — `1078c1b9-eb75-8020-8008-d56d29be0382`.
- Target/Node: EXP / Sheet / Technique / Summary — 1078c1b9-eb75-8020-8008-d56af9fd771e (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 83; resolved=false; posição (36172, 556). Datas das mensagens: 2026-10-23T17:55:03.824Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Nome, conceito curto e Grau identificam o registro.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TECNICAS-07] Cartão resumido
> Nome, conceito curto e Grau identificam o registro. Ação = ativação; alcance = distância de aplicação; consumo = custo de uso; duração = permanência; resistência = teste do alvo; Recarga = intervalo de reutilização. Ler esses dados do registro da Técnica.

## PENPOT-084

- Frame/Node: RQ-040 / Sheet / Técnicas / Review — `1078c1b9-eb75-8020-8008-d56d29be0382`.
- Target/Node: Techniques / Eco de proteção — 1078c1b9-eb75-8020-8008-d56afe630f44 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 84; resolved=false; posição (36784, 556). Datas das mensagens: 2026-10-23T17:55:04.343Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER.
- Interpretação: O cartão inteiro e Ver detalhes abrem o modal da Técnica clicada, sem trocar de personagem.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | TECNICAS-08] Detalhes por registro
> O cartão inteiro e Ver detalhes abrem o modal da Técnica clicada, sem trocar de personagem. Grau e Ver construção têm ações próprias. As duas Técnicas mostradas são exemplos, sem limite de quantidade de cartões.

## PENPOT-085

- Frame/Node: RQ-033 / Modal / Criar condição / Review — `1078c1b9-eb75-8020-8008-d570e24eac48`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d570e2cb8ac5 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 85; resolved=false; posição (43852, 1079). Datas das mensagens: 2026-10-23T17:57:03.828Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Cadastro de condição personalizada: nome, tipo, severidade, resistência, duração, efeito/penalidades, gatilho/agravamento/encerramento e referência.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-01] Criar condição
> Cadastro de condição personalizada: nome, tipo, severidade, resistência, duração, efeito/penalidades, gatilho/agravamento/encerramento e referência. Nome/efeito são obrigatórios. Criar e voltar retorna ao seletor; aplicar à ficha é uma escolha posterior. Guardar regras em texto sem presumir automação universal.

## PENPOT-086

- Frame/Node: RQ-040 / Modal / Detalhes da Técnica / PULSO SONORO / Review — `478b36c0-ebbf-80ef-8008-d5b19f9bc15e`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d5b1a01007d9 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 86; resolved=false; posição (48364, 55). Datas das mensagens: 2026-10-23T17:57:04.310Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Consulta do registro da Técnica clicada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-02] Detalhes da Técnica / PULSO SONORO
> Consulta do registro da Técnica clicada. Ação, alcance, consumo, duração, Recarga e resistência são leituras dos parâmetros; descrição e condições preservam o texto aprovado. Ver construção abre o orçamento da mesma Técnica. Fechar/× retornam ao cartão de origem; consultar não paga PI nem altera o registro.

## PENPOT-087

- Frame/Node: RQ-033 / Modal / Selecionar talento / Review — `1078c1b9-eb75-8020-8008-d57052dbefca`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d5705337e6d1 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 87; resolved=false; posição (39244, 55). Datas das mensagens: 2026-10-23T17:57:04.796Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Escolhe o Talento a ocupar um espaço disponível.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-03] Selecionar talento
> Escolhe o Talento a ocupar um espaço disponível. Busca e filtros limitam a lista, clicar em uma linha atualiza a prévia, e Selecionar confirma o registro. Criar personalizado abre o formulário e retorna à seleção. Os efeitos são manuais. O catálogo desenhado é uma amostra; não tratá-lo como a lista completa de produção.

## PENPOT-088

- Frame/Node: RQ-037 / Modal / Criar Variante Pessoal / Review — `478b36c0-ebbf-80ef-8008-d589317066a3`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d589317066a6 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 88; resolved=false; posição (41548, 5655). Datas das mensagens: 2026-10-23T17:57:05.306Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Cadastro de Variante Pessoal personalizada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-04] Criar Variante Pessoal
> Cadastro de Variante Pessoal personalizada. Nome identifica a opção; benefícios/alterações descrevem os efeitos; condições/escolhas/limites delimitam sua aplicação; referência é texto de origem. Validar obrigatórios, cadastrar e voltar ao seletor. Não aplicar os benefícios numéricos automaticamente.

## PENPOT-089

- Frame/Node: RQ-033 / Modal / Criar equipamento / Review — `1078c1b9-eb75-8020-8008-d570dbe1e41a`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d570dc6171f5 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 89; resolved=false; posição (42700, 1079). Datas das mensagens: 2026-10-23T17:57:05.801Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cadastro de item personalizado: nome, categoria, preço, peso, quantidade, função/propriedades, estado/uso/conservação e referência.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-05] Criar equipamento
> Cadastro de item personalizado: nome, categoria, preço, peso, quantidade, função/propriedades, estado/uso/conservação e referência. Validar obrigatórios e quantidades válidas, preservando dado não informado. Criar e voltar retorna ao catálogo; não dispara uma compra ou uso.

## PENPOT-090

- Frame/Node: RQ-042 / Modal / Construção / PULSO SONORO / Review — `478b36c0-ebbf-80ef-8008-d58f55a733b2`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d58f55a733b5 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 90; resolved=false; posição (45004, 5655). Datas das mensagens: 2026-10-23T17:57:06.294Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Orçamento de Espaços de uma Técnica já registrada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-06] Construção / PULSO SONORO
> Orçamento de Espaços de uma Técnica já registrada. Grau e custos pertencem a esse registro, sem alterar outras Técnicas. Adicionar Modificação abre o catálogo, com criação personalizada. Salvar construção deve validar capacidade e persistir as alterações antes de voltar aos detalhes; no protótipo apenas fecha o overlay.

## PENPOT-091

- Frame/Node: RQ-034 / Modal / Selecionar habilidade / Mutante / Review — `478b36c0-ebbf-80ef-8008-d577fb3d2609`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d577fb3d260c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 91; resolved=false; posição (40116, 4255). Datas das mensagens: 2026-10-23T17:57:06.786Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Catálogo de habilidades escolhíveis da especialização correspondente.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-07] Selecionar habilidade / Mutante
> Catálogo de habilidades escolhíveis da especialização correspondente. Filtrar por nível e pré-requisitos; no nível 1 a confirmação está bloqueada até o nível 2. A prévia mostra efeito, custo e condições. Selecionar registra a opção sem aplicar bônus automaticamente. As opções desenhadas são amostras, não o catálogo integral do livro.

## PENPOT-092

- Frame/Node: RQ-033 / Modal / Criar talento / Review — `1078c1b9-eb75-8020-8008-d570ca34ec3b`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d570caa6f9d1 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 92; resolved=false; posição (39244, 1079). Datas das mensagens: 2026-10-23T17:57:07.300Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cadastro de Talento personalizado.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-08] Criar talento
> Cadastro de Talento personalizado. Nome e efeito são obrigatórios. Ativação, pré-requisitos, custo/recurso, frequência/Recarga, alcance/duração e referência descrevem as condições. Criar e voltar retorna à seleção; o jogador ainda escolhe o registro. Seus bônus não são aplicados automaticamente.

## PENPOT-093

- Frame/Node: RQ-042 / Modal / Construção / ECO DE PROTEÇÃO / Review — `478b36c0-ebbf-80ef-8008-d58f576fa3f0`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d58f576fa3f3 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 93; resolved=false; posição (46156, 5655). Datas das mensagens: 2026-10-23T17:57:07.791Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Orçamento de Espaços de uma Técnica já registrada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-09] Construção / ECO DE PROTEÇÃO
> Orçamento de Espaços de uma Técnica já registrada. Grau e custos pertencem a esse registro, sem alterar outras Técnicas. Adicionar Modificação abre o catálogo, com criação personalizada. Salvar construção deve validar capacidade e persistir as alterações antes de voltar aos detalhes; no protótipo apenas fecha o overlay.

## PENPOT-094

- Frame/Node: RQ-037 / Modal / Selecionar Personalidade / Opções 1–6 / Review — `478b36c0-ebbf-80ef-8008-d589dd43b9a8`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d589dd43b9ab (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 94; resolved=false; posição (43852, 4455). Datas das mensagens: 2026-10-23T17:57:08.301Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Parte do mesmo catálogo de 17 Personalidades; as três pranchas são listas de consulta, não três campos distintos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-10] Selecionar Personalidade / Opções 1–6
> Parte do mesmo catálogo de 17 Personalidades; as três pranchas são listas de consulta, não três campos distintos. A prévia separa traço, passivos/penalidades e habilidade. Confirmar atualiza passivos e habilidade juntos, mantendo a relação com a Individualidade. Efeitos e contadores são manuais. Listas adicionais retornam à seleção atual.

## PENPOT-095

- Frame/Node: RQ-042 / Modal / Criar Técnica / Capacidade excedida / Review — `478b36c0-ebbf-80ef-8008-d58f5a06bede`.
- Target/Node: SpaceBudget / Status / Label — 478b36c0-ebbf-80ef-8008-d58f5a06bf03 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 95; resolved=false; posição (46172, 2956). Datas das mensagens: 2026-10-23T17:57:08.829Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Estado inválido: ocupados excedem capacidade, e livres fica negativo.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-11] Criar Técnica / Capacidade excedida
> Estado inválido: ocupados excedem capacidade, e livres fica negativo. Mostrar quanto excede e manter Criar desativado. Voltar permite revisar Modificações e fontes de capacidade sem perder o rascunho. O caso desenhado é 2 ocupados para capacidade 1, não uma exceção que autorize salvar.

## PENPOT-096

- Frame/Node: RQ-033 / Modal / Selecionar treinamento / Review — `1078c1b9-eb75-8020-8008-d5705fa75e50`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d5706016f8a9 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 96; resolved=false; posição (41548, 55). Datas das mensagens: 2026-10-23T17:57:09.326Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Consulta opções de treinamento com categoria, custo em PT e requisitos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-12] Selecionar treinamento
> Consulta opções de treinamento com categoria, custo em PT e requisitos. Na implementação, separar pré-seleção da compra confirmada, para gerar um único registro e gasto no histórico. Criar personalizado adiciona uma opção ao catálogo; não compra o treinamento ao apenas cadastrá-lo.

## PENPOT-097

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d58e1bb1d8f0 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 97; resolved=false; posição (45004, 2103). Datas das mensagens: 2026-10-23T17:57:09.826Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Etapa 04 do rascunho único da Técnica.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-13] Criar Técnica / Espaços e revisão
> Etapa 04 do rascunho único da Técnica. Confere capacidade, custos finais das Modificações e saldo; cria o registro somente após validação. Não usa PI como orçamento de Espaços. Os comentários FORM explicam entradas e totais; as linhas compactas incluem o efeito ao lado do nome.

## PENPOT-098

- Frame/Node: RQ-033 / Modal / Criar qualidade / Review — `1078c1b9-eb75-8020-8008-d570e938e639`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d570e9c53adc (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 98; resolved=false; posição (39244, 2103). Datas das mensagens: 2026-10-23T17:57:10.309Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Criação direta de Qualidade da Base: nome, Q1–Q5, vantagem natural e aplicações favorecidas.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-14] Criar qualidade
> Criação direta de Qualidade da Base: nome, Q1–Q5, vantagem natural e aplicações favorecidas. Nome/Grau/vantagem são obrigatórios. Confirmar adiciona um módulo na Base. O grau não preenche PI máximo automaticamente; eventual desconto de Modificação exige relação real com a Qualidade.

## PENPOT-099

- Frame/Node: RQ-033 / Modal / Criar habilidade / Review — `1078c1b9-eb75-8020-8008-d570cf74e4d3`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d570cfe30e67 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 99; resolved=false; posição (40396, 1079). Datas das mensagens: 2026-10-23T17:57:10.812Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cadastro de habilidade escolhível da especialização em contexto.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-15] Criar habilidade
> Cadastro de habilidade escolhível da especialização em contexto. Nome, especialização, nível mínimo e efeito são obrigatórios. Ativação, custo/frequência, requisitos, alcance/restrições e referência complementam o registro. Criar e voltar retorna à seleção sem liberar uma aquisição antes do requisito de nível.

## PENPOT-100

- Frame/Node: RQ-040 / Modal / Recarga da Técnica / Review — `478b36c0-ebbf-80ef-8008-d5b503556fed`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d5b503d81c92 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 100; resolved=false; posição (49516, 4255). Datas das mensagens: 2026-10-23T17:57:11.326Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Registra Sem recarga, 1, 2 ou 3 turnos, ou Uma vez por Cena.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-16] Recarga da Técnica
> Registra Sem recarga, 1, 2 ou 3 turnos, ou Uma vez por Cena. Recarga 2 usada no turno 1 bloqueia os próximos turnos 2 e 3 e retorna no início do 4. Fora de combate, 1/2/3 turnos exigem 12/18/24 segundos; fim do combate não zera a contagem. Escolher atualiza a Técnica de origem. Não conceder Espaços sem avaliação da Limitação real.

## PENPOT-101

- Frame/Node: RQ-033 / Modal / Selection Empty / Review — `1078c1b9-eb75-8020-8008-d570780a5a45`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d5707894809b (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 101; resolved=false; posição (39244, 3127). Datas das mensagens: 2026-10-23T17:57:11.805Z.
- Feature: shared/ui / character-sheet.
- Tipo: UX, BEHAVIOR, OPEN_DECISION.
- Interpretação: Estado de busca/filtro sem resultados.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-17] Selection Empty
> Estado de busca/filtro sem resultados. Preservar o termo digitado e os filtros para permitir revisão; Limpar busca restaura a consulta. Não confirmar uma seleção inexistente. Manter acesso à criação personalizada quando adequado. A busca real ainda precisa ser implementada.

## PENPOT-102

- Frame/Node: RQ-040 / Modal / Detalhes da Técnica / ECO DE PROTEÇÃO / Review — `478b36c0-ebbf-80ef-8008-d5b1a4ca7e05`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d5b1a53b3db8 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 102; resolved=false; posição (49516, 55). Datas das mensagens: 2026-10-23T17:57:12.300Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Consulta do registro da Técnica clicada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-18] Detalhes da Técnica / ECO DE PROTEÇÃO
> Consulta do registro da Técnica clicada. Ação, alcance, consumo, duração, Recarga e resistência são leituras dos parâmetros; descrição e condições preservam o texto aprovado. Ver construção abre o orçamento da mesma Técnica. Fechar/× retornam ao cartão de origem; consultar não paga PI nem altera o registro.

## PENPOT-103

- Frame/Node: RQ-034 / Modal / Criar habilidade / Transformação / Review — `478b36c0-ebbf-80ef-8008-d577fa9f8d3d`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d577fa9f8d40 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 103; resolved=false; posição (38964, 5175). Datas das mensagens: 2026-10-23T17:59:41.125Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cadastro de habilidade escolhível da especialização em contexto.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-19] Criar habilidade / Transformação
> Cadastro de habilidade escolhível da especialização em contexto. Nome, especialização, nível mínimo e efeito são obrigatórios. Ativação, custo/frequência, requisitos, alcance/restrições e referência complementam o registro. Criar e voltar retorna à seleção sem liberar uma aquisição antes do requisito de nível.

## PENPOT-104

- Frame/Node: RQ-033 / Modal / Criar treinamento / Review — `1078c1b9-eb75-8020-8008-d570d54f6db6`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d570d62f1771 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 104; resolved=false; posição (41548, 1079). Datas das mensagens: 2026-10-23T17:59:41.611Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cadastro de opção de treinamento: nome, categoria, custo em PT, pré-requisitos, repetição, benefício e condições de progressão.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-20] Criar treinamento
> Cadastro de opção de treinamento: nome, categoria, custo em PT, pré-requisitos, repetição, benefício e condições de progressão. Os campos marcados são obrigatórios. Referência guarda observações. Criar a opção não confirma uma compra nem gasta PT; voltar ao catálogo para a escolha.

## PENPOT-105

- Frame/Node: RQ-034 / Modal / Selecionar especialização / Review — `478b36c0-ebbf-80ef-8008-d5775102eead`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d577517268ac (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 105; resolved=false; posição (37564, 4255). Datas das mensagens: 2026-10-23T17:59:42.099Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT, OPEN_DECISION.
- Interpretação: Escolha Emissora, Transformação ou Mutante.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

- Decisão vinculada: DECISION-029.

Comentário original:

> [DEV RQ-043 | MODAL-21] Selecionar especialização
> Escolha Emissora, Transformação ou Mutante. A lista de básicas é derivada dessa escolha e do nível, e a Base mostra o valor vinculado. As opções escolhíveis pertencem ao catálogo da especialização. O design não define exclusão automática de registros ao trocar de especialização; revisar incompatibilidades com o Mestre.

## PENPOT-106

- Frame/Node: RQ-038 / Modal / Selecionar Grau / Review — `478b36c0-ebbf-80ef-8008-d58f7fb03c54`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d58f806cdb6f (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 106; resolved=false; posição (47308, 5660). Datas das mensagens: 2026-10-23T17:59:42.592Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Seleciona G1–G5 no contexto que abriu o popup: cartão, criação ou construção.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-22] Selecionar Grau
> Seleciona G1–G5 no contexto que abriu o popup: cartão, criação ou construção. O jogador define o Grau conforme seus treinamentos, com o Mestre. Não derivar do nível do personagem. O Grau fornece 1–5 Espaços-base e não aumenta dano, alcance ou duração automaticamente. A seleção deve atualizar o registro de origem.

## PENPOT-107

- Frame/Node: RQ-037 / Modal / Selecionar Variante Pessoal / Review — `478b36c0-ebbf-80ef-8008-d589ac0d7bce`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d589ac0d7bd1 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 107; resolved=false; posição (41548, 4455). Datas das mensagens: 2026-10-23T17:59:43.067Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Catálogo das seis Variantes Pessoais do livro, com busca e prévia.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-23] Selecionar Variante Pessoal
> Catálogo das seis Variantes Pessoais do livro, com busca e prévia. Confirmar registra nome e benefícios; o jogador aplica manualmente os ajustes nos campos adequados. Criar personalizada abre o formulário e volta à seleção. O seletor não recalcula atributos ou recursos pelo texto da descrição.

## PENPOT-108

- Frame/Node: RQ-040 / Modal / Create Technique Step 2 / Review — `1078c1b9-eb75-8020-8008-d57156a3b8cc`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d57157138a3c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 108; resolved=false; posição (42700, 2103). Datas das mensagens: 2026-10-23T17:59:43.548Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Etapa 02: parâmetros de uso.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

- Decisão vinculada: DECISION-027.

Comentário original:

> [DEV RQ-043 | MODAL-24] Create Technique Step 2
> Etapa 02: parâmetros de uso. Guardar duração, pagamento/custo, Recarga, gatilho, momento/frequência e resistência do alvo. Bases, bônus compartilhados e resultados de Ataque/CD ficam na Individualidade. Efeito-base e Modificações não são campos desta etapa; descrição fica na 03 e construção na 04.

## PENPOT-109

- Frame/Node: RQ-033 / Modal / Selecionar equipamento / Review — `1078c1b9-eb75-8020-8008-d57066ac192c`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d57067293b3b (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 109; resolved=false; posição (42700, 55). Datas das mensagens: 2026-10-23T17:59:44.033Z.
- Feature: equipment / character-sheet.
- Tipo: UX, BEHAVIOR, OPEN_DECISION.
- Interpretação: Consulta equipamentos do livro e personalizados, com prévia de propriedades.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-CONTENT de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-25] Selecionar equipamento
> Consulta equipamentos do livro e personalizados, com prévia de propriedades. Confirmar adiciona o item ao inventário com seus dados. Isso não significa usar, consumir ou equipar o objeto, e o desenho não define débito financeiro automático. Cancelar mantém o inventário anterior.

## PENPOT-110

- Frame/Node: RQ-037 / Modal / Criar Personalidade / Habilidade / Review — `478b36c0-ebbf-80ef-8008-d5895b603aba`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d5895b603abd (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 110; resolved=false; posição (43852, 5655). Datas das mensagens: 2026-10-23T17:59:44.543Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Configuração da habilidade vinculada à Personalidade em edição.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-26] Criar Personalidade / Habilidade
> Configuração da habilidade vinculada à Personalidade em edição. Nome/tipo/efeito identificam a habilidade; ativação, gatilho, usos/recuperação, alcance/alvos, custos/requisitos e teste/CD descrevem o uso. Para passiva ou uso sem limite, não criar contador artificial. Salvar habilidade volta ao rascunho da Personalidade; não salva outra Personalidade independente.

## PENPOT-111

- Frame/Node: RQ-034 / Modal / Selecionar habilidade / Transformação / Review — `478b36c0-ebbf-80ef-8008-d577f9e311c1`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d577f9e311c4 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 111; resolved=false; posição (38964, 4255). Datas das mensagens: 2026-10-23T17:59:45.035Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Catálogo de habilidades escolhíveis da especialização correspondente.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-27] Selecionar habilidade / Transformação
> Catálogo de habilidades escolhíveis da especialização correspondente. Filtrar por nível e pré-requisitos; no nível 1 a confirmação está bloqueada até o nível 2. A prévia mostra efeito, custo e condições. Selecionar registra a opção sem aplicar bônus automaticamente. As opções desenhadas são amostras, não o catálogo integral do livro.

## PENPOT-112

- Frame/Node: RQ-039 / Modal / Create Technique Step 1 / Review — `1078c1b9-eb75-8020-8008-d57150b2af51`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d571512bf47f (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 112; resolved=false; posição (41548, 2103). Datas das mensagens: 2026-10-23T17:59:45.586Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Etapa 01: identificar a Técnica e registrar como ela se aplica.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-28] Create Technique Step 1
> Etapa 01: identificar a Técnica e registrar como ela se aplica. Nome, Grau, Arquétipo, ativação, alcance/área e alvo compõem o registro; atributo do efeito e outros requisitos complementam a definição. Continuar preserva o rascunho. Os antigos campos de PT, quantidade e treinamento foram retirados por decisão do usuário.

## PENPOT-113

- Frame/Node: RQ-033 / Modal / Selecionar habilidade / Review — `1078c1b9-eb75-8020-8008-d57059230a7f`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d57059974cfb (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 113; resolved=false; posição (40396, 55). Datas das mensagens: 2026-10-23T17:59:46.065Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Catálogo de habilidades escolhíveis da especialização correspondente.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-29] Selecionar habilidade
> Catálogo de habilidades escolhíveis da especialização correspondente. Filtrar por nível e pré-requisitos; no nível 1 a confirmação está bloqueada até o nível 2. A prévia mostra efeito, custo e condições. Selecionar registra a opção sem aplicar bônus automaticamente. As opções desenhadas são amostras, não o catálogo integral do livro.

## PENPOT-114

- Frame/Node: RQ-042 / Modal / Selecionar Modificação / Review — `478b36c0-ebbf-80ef-8008-d5b93dd56985`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d5b93e6e1f2d (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 114; resolved=false; posição (50668, 55). Datas das mensagens: 2026-10-23T17:59:46.546Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Catálogo integral das 24 referências de 4.9: 9 Menores, 9 Maiores e 6 Excepcionais.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-30] Selecionar Modificação
> Catálogo integral das 24 referências de 4.9: 9 Menores, 9 Maiores e 6 Excepcionais. Cabeçalho do grupo informa custo original de 1/2/3 Espaços; cada opção mostra nome e resumo. Clicar adiciona a referência à construção de origem na implementação, em uma escolha imediata. Criar personalizada abre o formulário sobre o catálogo. Não aplicar o desconto de Qualidade automaticamente só por existir uma Qualidade.

## PENPOT-115

- Frame/Node: RQ-037 / Modal / Selecionar Personalidade / Opções 13–17 / Review — `478b36c0-ebbf-80ef-8008-d589e09d2048`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d589e09d204b (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 115; resolved=false; posição (45004, 4455). Datas das mensagens: 2026-10-23T17:59:47.023Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Parte do mesmo catálogo de 17 Personalidades; as três pranchas são listas de consulta, não três campos distintos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-31] Selecionar Personalidade / Opções 13–17
> Parte do mesmo catálogo de 17 Personalidades; as três pranchas são listas de consulta, não três campos distintos. A prévia separa traço, passivos/penalidades e habilidade. Confirmar atualiza passivos e habilidade juntos, mantendo a relação com a Individualidade. Efeitos e contadores são manuais. Listas adicionais retornam à seleção atual.

## PENPOT-116

- Frame/Node: RQ-033 / Modal / Selecionar condição / Review — `1078c1b9-eb75-8020-8008-d5706f40aab8`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d570703e58de (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 116; resolved=false; posição (43852, 55). Datas das mensagens: 2026-10-23T17:59:47.507Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Consulta condições para acrescentar ao personagem, com efeito e encerramento visíveis na prévia.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-32] Selecionar condição
> Consulta condições para acrescentar ao personagem, com efeito e encerramento visíveis na prévia. ADICIONAR cria um registro ativo com origem/duração quando informadas e preserva todas as outras condições. O seletor pode ser reaberto para acrescentar mais registros. Aplicações repetidas seguem a regra da condição, sem soma automática. Criação personalizada continua acessível; cancelar conserva a lista.

## PENPOT-117

- Frame/Node: RQ-037 / Modal / Selecionar Personalidade / Opções 7–12 / Review — `478b36c0-ebbf-80ef-8008-d589aef6ae4d`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d589aef6ae50 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 117; resolved=false; posição (42700, 4455). Datas das mensagens: 2026-10-23T17:59:47.996Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Parte do mesmo catálogo de 17 Personalidades; as três pranchas são listas de consulta, não três campos distintos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-33] Selecionar Personalidade / Opções 7–12
> Parte do mesmo catálogo de 17 Personalidades; as três pranchas são listas de consulta, não três campos distintos. A prévia separa traço, passivos/penalidades e habilidade. Confirmar atualiza passivos e habilidade juntos, mantendo a relação com a Individualidade. Efeitos e contadores são manuais. Listas adicionais retornam à seleção atual.

## PENPOT-118

- Frame/Node: RQ-039 / Modal / Create Technique Step 3 / Review — `1078c1b9-eb75-8020-8008-d5715cb8f67e`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d5715d3220aa (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 118; resolved=false; posição (43852, 2103). Datas das mensagens: 2026-10-23T17:59:48.482Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Etapa 03: descrição livre do efeito, manifestação e funcionamento.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-34] Create Technique Step 3
> Etapa 03: descrição livre do efeito, manifestação e funcionamento. Incluir condições e consequência Extrema quando houver. A antiga aba Limites foi substituída por Descrição. Avançar conserva o texto e abre a revisão de Espaços; Voltar não apaga o rascunho.

## PENPOT-119

- Frame/Node: RQ-042 / Modal / Criar Modificação / Review — `478b36c0-ebbf-80ef-8008-d5b21243ac45`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d5b212c88085 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 119; resolved=false; posição (48364, 2103). Datas das mensagens: 2026-10-23T17:59:49.021Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Cadastro de uma propriedade personalizada: nome e descrição definem o efeito; classe determina o custo bruto.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-35] Criar Modificação
> Cadastro de uma propriedade personalizada: nome e descrição definem o efeito; classe determina o custo bruto. Qualidade e desconto registram eventual redução compatível; final é resultado calculado. Criar e voltar cadastra a opção e retorna ao catálogo, onde ela pode ser selecionada. Voltar à seleção/× não confirmam o cadastro. O protótipo apenas demonstra esses retornos.

## PENPOT-120

- Frame/Node: RQ-039 / Modal / Atributo da Base / Review — `478b36c0-ebbf-80ef-8008-d5b25340d04b`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d5b253e4933c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 120; resolved=false; posição (48364, 4255). Datas das mensagens: 2026-10-23T17:59:49.506Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Seletor das sete opções de atributo, compartilhado pelos campos Ataque base e CD base.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-36] Atributo da Base
> Seletor das sete opções de atributo, compartilhado pelos campos Ataque base e CD base. Conservar qual campo abriu o popup e atualizar somente esse campo ao confirmar. Atributos de Ataque e CD podem ser diferentes, coerentes com a aplicação e aprovados com o Mestre; não escolher automaticamente o maior atributo.

## PENPOT-121

- Frame/Node: RQ-037 / Modal / Criar Personalidade / Passivos e traço / Review — `478b36c0-ebbf-80ef-8008-d5895a5442b1`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d5895a5442b4 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 121; resolved=false; posição (42700, 5655). Datas das mensagens: 2026-10-23T18:00:11.497Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cadastro de Personalidade personalizada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-37] Criar Personalidade / Passivos e traço
> Cadastro de Personalidade personalizada. Nome e traço definem a opção; passivos guardam bônus/penalidades; relação com a Individualidade é registro narrativo próprio. Configurar habilidade abre um subformulário do mesmo rascunho. Criar e voltar retorna ao seletor com passivos e habilidade associados. Seus efeitos permanecem manuais.

## PENPOT-122

- Frame/Node: RQ-033 / Modal / Creation Required Field / Review — `1078c1b9-eb75-8020-8008-d570f65ab7a1`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d570f722babb (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 122; resolved=false; posição (40396, 3127). Datas das mensagens: 2026-10-23T18:00:11.997Z.
- Feature: shared/ui / character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Estado de validação de campo obrigatório.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-38] Creation Required Field
> Estado de validação de campo obrigatório. Nome, Grau e vantagem natural da Qualidade precisam estar preenchidos. Mostrar o erro junto ao campo, manter os outros dados digitados e impedir salvar até corrigir. Não usar somente cor para indicar o problema.

## PENPOT-123

- Frame/Node: RQ-033 / Modal / Criar defeito / Review — `1078c1b9-eb75-8020-8008-d570efc81672`.
- Target/Node: Modal / Title — 1078c1b9-eb75-8020-8008-d570f065ee70 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 123; resolved=false; posição (40396, 2103). Datas das mensagens: 2026-10-23T18:00:12.481Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Criação direta de Defeito da Base: nome, D1–D5, gatilho e consequência, todos necessários para descrever o prejuízo real.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-39] Criar defeito
> Criação direta de Defeito da Base: nome, D1–D5, gatilho e consequência, todos necessários para descrever o prejuízo real. Confirmar adiciona um módulo. Seu Grau pertence à Base e não concede novamente Espaços na construção de Técnicas.

## PENPOT-124

- Frame/Node: RQ-039 / Modal / Classe da Modificação / Review — `478b36c0-ebbf-80ef-8008-d5b216fac9ee`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d5b217841532 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 124; resolved=false; posição (49516, 2103). Datas das mensagens: 2026-10-23T18:00:12.985Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Escolha Menor, Maior ou Excepcional, com custos brutos de 1, 2 ou 3 Espaços.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-40] Classe da Modificação
> Escolha Menor, Maior ou Excepcional, com custos brutos de 1, 2 ou 3 Espaços. Alterar somente a classe da Modificação que abriu este popup e recalcular seu custo final. Classe de Modificação é diferente do Grau G1–G5 de uma Técnica. Após escolher, voltar ao formulário anterior.

## PENPOT-125

- Frame/Node: RQ-034 / Modal / Criar habilidade / Mutante / Review — `478b36c0-ebbf-80ef-8008-d577fbf3362e`.
- Target/Node: Modal / Title — 478b36c0-ebbf-80ef-8008-d577fbf33631 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 125; resolved=false; posição (40116, 5175). Datas das mensagens: 2026-10-23T18:00:13.500Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Cadastro de habilidade escolhível da especialização em contexto.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003 / UX-004; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | MODAL-41] Criar habilidade / Mutante
> Cadastro de habilidade escolhível da especialização em contexto. Nome, especialização, nível mínimo e efeito são obrigatórios. Ativação, custo/frequência, requisitos, alcance/restrições e referência complementam o registro. Criar e voltar retorna à seleção sem liberar uma aquisição antes do requisito de nível.

## PENPOT-126

- Frame/Node: RQ-039 / Modal / Create Technique Step 1 / Review — `1078c1b9-eb75-8020-8008-d57150b2af51`.
- Target/Node: TechniqueForm / Name — 1078c1b9-eb75-8020-8008-d571533fb883 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 126; resolved=false; posição (41548, 2268). Datas das mensagens: 2026-10-23T18:00:13.996Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Texto que identifica o registro e aparece no cartão, no detalhe e nos vínculos de treinamento.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-01] Nome da Técnica
> Texto que identifica o registro e aparece no cartão, no detalhe e nos vínculos de treinamento. Obrigatório. Guardar um identificador estável separado do texto para que renomear não rompa as referências.

## PENPOT-127

- Frame/Node: RQ-039 / Modal / Create Technique Step 1 / Review — `1078c1b9-eb75-8020-8008-d57150b2af51`.
- Target/Node: TechniqueForm / Grade — 1078c1b9-eb75-8020-8008-d571538543b8 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 127; resolved=false; posição (42212, 2268). Datas das mensagens: 2026-10-23T18:00:14.486Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Seleção G1–G5 feita pelo jogador conforme treinamento aprovado.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-02] Grau da Técnica
> Seleção G1–G5 feita pelo jogador conforme treinamento aprovado. Determina Espaços-base, não dano ou nível do personagem. Alterar o Grau recalcula a capacidade de construção; não altera automaticamente os outros parâmetros.

## PENPOT-128

- Frame/Node: RQ-039 / Modal / Create Technique Step 1 / Review — `1078c1b9-eb75-8020-8008-d57150b2af51`.
- Target/Node: TechniqueForm / Archetype — 1078c1b9-eb75-8020-8008-d571540de26e (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 128; resolved=false; posição (41548, 2372). Datas das mensagens: 2026-10-23T18:00:14.970Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Modelo da aplicação do poder, como Disparo, Área, Controle, Proteção ou Suporte.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-03] Arquétipo
> Modelo da aplicação do poder, como Disparo, Área, Controle, Proteção ou Suporte. A opção orienta os parâmetros conforme 4.8. Não cobrar como Modificação uma propriedade já incluída no Arquétipo.

## PENPOT-129

- Frame/Node: RQ-039 / Modal / Create Technique Step 1 / Review — `1078c1b9-eb75-8020-8008-d57150b2af51`.
- Target/Node: TechniqueForm / Attribute — 1078c1b9-eb75-8020-8008-d57154a89037 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 129; resolved=false; posição (41880, 2372). Datas das mensagens: 2026-10-23T18:00:15.513Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Atributo coerente com o funcionamento desta aplicação, usado em fórmulas próprias de alcance/efeito quando a regra pedir.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-04] Atributo do efeito
> Atributo coerente com o funcionamento desta aplicação, usado em fórmulas próprias de alcance/efeito quando a regra pedir. É distinto das seleções de Ataque base e CD base da Individualidade. Registrar a escolha; não alternar para o maior atributo a cada uso.

## PENPOT-130

- Frame/Node: RQ-039 / Modal / Create Technique Step 1 / Review — `1078c1b9-eb75-8020-8008-d57150b2af51`.
- Target/Node: TechniqueForm / Activation — 1078c1b9-eb75-8020-8008-d57154f719b3 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 130; resolved=false; posição (42212, 2372). Datas das mensagens: 2026-10-23T18:00:15.982Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Ação necessária para executar a Técnica: padrão, bônus, reação, passiva ou outra forma aprovada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-05] Ativação
> Ação necessária para executar a Técnica: padrão, bônus, reação, passiva ou outra forma aprovada. Respeitar os custos e propriedades do Arquétipo/Modificações. Ser uma reação não concede Reações extras.

## PENPOT-131

- Frame/Node: RQ-039 / Modal / Create Technique Step 1 / Review — `1078c1b9-eb75-8020-8008-d57150b2af51`.
- Target/Node: TechniqueForm / RangeArea — 1078c1b9-eb75-8020-8008-d571553aa31f (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 131; resolved=false; posição (41548, 2476). Datas das mensagens: 2026-10-23T18:00:16.456Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Guardar alcance até o alvo/centro e dimensão/formato da área separadamente quando existirem.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-06] Alcance e área
> Guardar alcance até o alvo/centro e dimensão/formato da área separadamente quando existirem. Ampliar alcance não amplia área automaticamente. Pessoal, toque e fórmulas em metros devem preservar seus significados e frações.

## PENPOT-132

- Frame/Node: RQ-039 / Modal / Create Technique Step 1 / Review — `1078c1b9-eb75-8020-8008-d57150b2af51`.
- Target/Node: TechniqueForm / Target — 1078c1b9-eb75-8020-8008-d5715583af07 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 132; resolved=false; posição (42212, 2476). Datas das mensagens: 2026-10-23T18:00:16.946Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Define quem ou o que pode ser afetado: próprio usuário, criatura, objeto, ponto ou grupo permitido.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-07] Alvo
> Define quem ou o que pode ser afetado: próprio usuário, criatura, objeto, ponto ou grupo permitido. Não tratar ocupantes de uma área como cobrança automática de um alvo adicional por ocupante.

## PENPOT-133

- Frame/Node: RQ-039 / Modal / Create Technique Step 1 / Review — `1078c1b9-eb75-8020-8008-d57150b2af51`.
- Target/Node: TechniqueForm / Requirements — 1078c1b9-eb75-8020-8008-d57155c1c1e0 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 133; resolved=false; posição (41548, 2580). Datas das mensagens: 2026-10-23T18:00:17.429Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Texto das condições acordadas com o Mestre para aprender ou usar esta Técnica.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-08] Outros requisitos
> Texto das condições acordadas com o Mestre para aprender ou usar esta Técnica. Não recriar aqui os campos removidos de PT, treinamento ou quantidade. Requisitos não viram automaticamente Limitações que concedem Espaços.

## PENPOT-134

- Frame/Node: RQ-040 / Modal / Create Technique Step 2 / Review — `1078c1b9-eb75-8020-8008-d57156a3b8cc`.
- Target/Node: TechniqueForm / Duration — 1078c1b9-eb75-8020-8008-d5715a8e700c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 134; resolved=false; posição (42700, 2268). Datas das mensagens: 2026-10-23T18:00:17.901Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Prazo e forma de término do efeito.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-09] Duração e encerramento
> Prazo e forma de término do efeito. Instantânea resolve uma vez; duração não repete automaticamente dano, cura ou outro resultado. Efeitos mantidos/concentrados guardam também sua forma de pagamento e encerramento.

## PENPOT-135

- Frame/Node: RQ-040 / Modal / Create Technique Step 2 / Review — `1078c1b9-eb75-8020-8008-d57156a3b8cc`.
- Target/Node: TechniqueForm / Payment — 1078c1b9-eb75-8020-8008-d5715ad7e0aa (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 135; resolved=false; posição (43032, 2268). Datas das mensagens: 2026-10-23T18:00:18.385Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Registro do recurso, quantidade e momento de pagamento: uso, manutenção ou reserva conforme a regra.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-10] Pagamento e custo
> Registro do recurso, quantidade e momento de pagamento: uso, manutenção ou reserva conforme a regra. Alimenta o Consumo do cartão. Cadastrar/editar uma Técnica não executa esse pagamento; uma ação de uso deve respeitar o custo registrado.

## PENPOT-136

- Frame/Node: RQ-040 / Modal / Create Technique Step 2 / Review — `1078c1b9-eb75-8020-8008-d57156a3b8cc`.
- Target/Node: TechniqueForm / Recharge — 1078c1b9-eb75-8020-8008-d571609e7919 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 136; resolved=false; posição (43364, 2268). Datas das mensagens: 2026-10-23T18:00:18.856Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Abre o seletor da RQ-040.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-11] Recarga da Técnica
> Abre o seletor da RQ-040. Armazenar Sem recarga, 1/2/3 turnos ou Uma vez por Cena. A contagem começa após usar e bloqueia os próximos turnos próprios indicados. Recarga não é duração nem custo de PI.

## PENPOT-137

- Frame/Node: RQ-040 / Modal / Create Technique Step 2 / Review — `1078c1b9-eb75-8020-8008-d57156a3b8cc`.
- Target/Node: TechniqueForm / Trigger — 1078c1b9-eb75-8020-8008-d57160dd8e79 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 137; resolved=false; posição (42700, 2372). Datas das mensagens: 2026-10-23T18:00:19.335Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Evento que permite a ativação, especialmente em reações e efeitos condicionados.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-12] Gatilho
> Evento que permite a ativação, especialmente em reações e efeitos condicionados. Registrar um evento concreto. A própria ativação ou uma cadeia equivalente não deve gerar gatilhos ilimitados por interpretação automática.

## PENPOT-138

- Frame/Node: RQ-040 / Modal / Create Technique Step 2 / Review — `1078c1b9-eb75-8020-8008-d57156a3b8cc`.
- Target/Node: TechniqueForm / TimingFrequency — 1078c1b9-eb75-8020-8008-d571612259e1 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 138; resolved=false; posição (43364, 2372). Datas das mensagens: 2026-10-23T18:00:19.810Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Registra se o uso ocorre antes/depois do evento e seus limites por rodada, turno ou Cena.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-13] Momento e frequência
> Registra se o uso ocorre antes/depois do evento e seus limites por rodada, turno ou Cena. Mantém-se separado de Recarga: limite de frequência e intervalo de reutilização podem ser regras diferentes do mesmo efeito.

## PENPOT-139

- Frame/Node: RQ-040 / Modal / Create Technique Step 2 / Review — `1078c1b9-eb75-8020-8008-d57156a3b8cc`.
- Target/Node: TechniqueForm / Resistance — 478b36c0-ebbf-80ef-8008-d5b165c7db2c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 139; resolved=false; posição (42700, 2476). Datas das mensagens: 2026-10-23T18:00:38.747Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Teste que o alvo faz e resultado em sucesso/falha quando a Técnica exigir.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

- Decisão vinculada: DECISION-027.

Comentário original:

> [DEV RQ-043 | FORM-14] Resistência do alvo
> Teste que o alvo faz e resultado em sucesso/falha quando a Técnica exigir. Usar a CD final da Individualidade (base + bônus válido), com as exceções específicas aprovadas, sem somar novamente o bônus compartilhado. Não recolocar um campo numérico independente Ataque/CD retirado do formulário. Sem resistência aplicável, registrar essa ausência.

## PENPOT-140

- Frame/Node: RQ-039 / Modal / Create Technique Step 3 / Review — `1078c1b9-eb75-8020-8008-d5715cb8f67e`.
- Target/Node: TechniqueForm / Description — 478b36c0-ebbf-80ef-8008-d5b16673def8 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 140; resolved=false; posição (43852, 2268). Datas das mensagens: 2026-10-23T18:00:39.241Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Texto livre do efeito aprovado, sua manifestação, condições e consequência Extrema quando houver.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-15] Descrição da Técnica
> Texto livre do efeito aprovado, sua manifestação, condições e consequência Extrema quando houver. É a fonte do texto mostrado no detalhe da Técnica. Não tentar extrair automaticamente bônus, ações ou descontos de frases livres.

## PENPOT-141

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: SpaceBudget / Grade — 478b36c0-ebbf-80ef-8008-d58e2093f341 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 141; resolved=false; posição (45004, 2268). Datas das mensagens: 2026-10-23T18:00:39.711Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Ler o Grau escolhido no rascunho; o seletor pode revisá-lo aqui.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-16] Grau e Espaços-base
> Ler o Grau escolhido no rascunho; o seletor pode revisá-lo aqui. Base de capacidade: G1=1, G2=2, G3=3, G4=4, G5=5. G0 é Manifestação Instintiva e não usa este orçamento. O Grau de um Aprimoramento não substitui o Grau da Técnica.

## PENPOT-142

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: SpaceBudget / Limitations — 478b36c0-ebbf-80ef-8008-d58e2138a5cf (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 142; resolved=false; posição (45500, 2268). Datas das mensagens: 2026-10-23T18:00:40.191Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Quantidade informada após avaliação do impacto real com o Mestre.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-17] Espaços extras de Limitações
> Quantidade informada após avaliação do impacto real com o Mestre. Leve +1; Relevante +2; Severa +3. Defeitos e Limites Fundamentais da Base e a consequência obrigatória de Extremo não concedem estes extras. Não conceder capacidade automaticamente só pelo nome Recarga.

## PENPOT-143

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: SpaceBudget / Improvements — 478b36c0-ebbf-80ef-8008-d58e21aa4a88 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 143; resolved=false; posição (45748, 2268). Datas das mensagens: 2026-10-23T18:00:40.665Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Capacidade permanente adicional concedida por Aprimoramentos específicos já registrados.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-18] Espaços extras de Aprimoramentos
> Capacidade permanente adicional concedida por Aprimoramentos específicos já registrados. Não somar novamente Espaços-base por usar o Grau de um Aprimoramento; ele não é uma segunda Técnica.

## PENPOT-144

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: SpaceBudget / Header / Name — 478b36c0-ebbf-80ef-8008-d58e22c83593 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 144; resolved=false; posição (45020, 2476). Datas das mensagens: 2026-10-23T18:00:41.138Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Nome/classe identificam a propriedade; Efeito mostra o resumo na mesma linha.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-19] Linha de Modificação
> Nome/classe identificam a propriedade; Efeito mostra o resumo na mesma linha. Bruto, Qualidade, Desconto e Final explicam o custo em Espaços. Cada registro real precisa da descrição aprovada; a linha Adicionar é um acionador vazio e não consome capacidade.

## PENPOT-145

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: SpaceBudget / SelectModification — 478b36c0-ebbf-80ef-8008-d5b2313fb415 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 145; resolved=false; posição (45724, 2412). Datas das mensagens: 2026-10-23T18:00:41.622Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION, CONTENT.
- Interpretação: Abre o catálogo das 24 referências do livro e a opção de criar personalizada.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-20] Adicionar Modificação
> Abre o catálogo das 24 referências do livro e a opção de criar personalizada. Depois da escolha, incluir uma linha no rascunho e recalcular ocupados/livres na implementação. Selecionar repetidamente o mesmo benefício numérico não deve contornar as regras de acúmulo.

## PENPOT-146

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: SpaceBudget / Capacity — 478b36c0-ebbf-80ef-8008-d58e26cb5c10 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 146; resolved=false; posição (45004, 2700). Datas das mensagens: 2026-10-23T18:00:42.105Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Resultado = Espaços-base do Grau + extras aprovados de Limitações reais + extras registrados de Aprimoramentos.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-21] Capacidade total
> Resultado = Espaços-base do Grau + extras aprovados de Limitações reais + extras registrados de Aprimoramentos. É orçamento de construção, sem relação de conversão com PI, PT ou dados.

## PENPOT-147

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: SpaceBudget / Used — 478b36c0-ebbf-80ef-8008-d58e271271dc (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 147; resolved=false; posição (45336, 2700). Datas das mensagens: 2026-10-23T18:00:42.614Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Resultado = soma dos custos finais das Modificações incluídas.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-22] Espaços ocupados
> Resultado = soma dos custos finais das Modificações incluídas. Usar custo após desconto válido de Qualidade, nunca somar custo bruto e final juntos. Linhas vazias de adicionar não são Modificações.

## PENPOT-148

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: SpaceBudget / Remaining — 478b36c0-ebbf-80ef-8008-d58e275a3d59 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 148; resolved=false; posição (45668, 2700). Datas das mensagens: 2026-10-23T18:00:43.084Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Resultado = capacidade total − ocupados.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-23] Espaços livres
> Resultado = capacidade total − ocupados. Zero é válido; negativo impede concluir. Espaços que sobram não viram PI, PT, dano ou outra recompensa e não são gastos a cada uso da Técnica.

## PENPOT-149

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: SpaceBudget / Sources — 478b36c0-ebbf-80ef-8008-d58e279d7827 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 149; resolved=false; posição (45004, 2796). Datas das mensagens: 2026-10-23T18:00:43.569Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Texto que identifica as Limitações e os Aprimoramentos responsáveis pelos extras informados.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-24] Fontes dos extras
> Texto que identifica as Limitações e os Aprimoramentos responsáveis pelos extras informados. Permite conferir a construção com o Mestre. Não considerar um número sem fonte como uma concessão automática de regra.

## PENPOT-150

- Frame/Node: RQ-042 / Modal / Criar Técnica / Espaços e revisão / Review — `478b36c0-ebbf-80ef-8008-d58e1bb1d8ed`.
- Target/Node: TechniqueStep / Continue — 478b36c0-ebbf-80ef-8008-d58e1bb1d8fb (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 150; resolved=false; posição (45724, 3028). Datas das mensagens: 2026-10-23T18:00:44.045Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Validar os campos obrigatórios e a capacidade antes de criar.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | FORM-25] Concluir a criação
> Validar os campos obrigatórios e a capacidade antes de criar. Persistir um único registro completo, com os dados das quatro etapas; retornar à lista de Técnicas. A regra de quantas Técnicas o personagem pode criar deve respeitar o valor acordado, sem inventar progressão automática pelo Grau.

## PENPOT-151

- Frame/Node: RQ-042 / Modal / Criar Modificação / Review — `478b36c0-ebbf-80ef-8008-d5b21243ac45`.
- Target/Node: ModificationForm / Class — 478b36c0-ebbf-80ef-8008-d5b213e0220f (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 151; resolved=false; posição (49028, 2196). Datas das mensagens: 2026-10-23T18:00:44.536Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Menor custa 1 Espaço; Maior, 2; Excepcional, 3.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | CUSTOS-01] Classe e custo bruto
> Menor custa 1 Espaço; Maior, 2; Excepcional, 3. O seletor muda a classe da Modificação em edição. Custo bruto é derivado da classe, com aparência de resultado, e não é bônus de dano nem Grau da Técnica.

## PENPOT-152

- Frame/Node: RQ-042 / Modal / Criar Modificação / Review — `478b36c0-ebbf-80ef-8008-d5b21243ac45`.
- Target/Node: ModificationForm / Quality — 478b36c0-ebbf-80ef-8008-d5b2152d4dcb (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 152; resolved=false; posição (48696, 2492). Datas das mensagens: 2026-10-23T18:00:45.014Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Referência à Qualidade da Base diretamente ligada ao efeito desta Modificação.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | CUSTOS-02] Qualidade compatível
> Referência à Qualidade da Base diretamente ligada ao efeito desta Modificação. Compatibilidade exige avaliação, não apenas existência de qualquer Qualidade. Uma Qualidade já foi paga na Base e não é comprada de novo neste formulário.

## PENPOT-153

- Frame/Node: RQ-042 / Modal / Criar Modificação / Review — `478b36c0-ebbf-80ef-8008-d5b21243ac45`.
- Target/Node: ModificationForm / Discount — 478b36c0-ebbf-80ef-8008-d5b2157a6fb1 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 153; resolved=false; posição (49028, 2492). Datas das mensagens: 2026-10-23T18:00:45.498Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Redução de custo em Espaços: Q1/Q2 até 1; Q3/Q4 até 2; Q5 até 3, para uma Modificação diretamente relacionada.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | CUSTOS-03] Desconto aplicável
> Redução de custo em Espaços: Q1/Q2 até 1; Q3/Q4 até 2; Q5 até 3, para uma Modificação diretamente relacionada. O valor informado precisa respeitar a origem e a compatibilidade. Sobra não transfere para outra propriedade; Automática e Ação Independente não recebem esse desconto.

## PENPOT-154

- Frame/Node: RQ-042 / Modal / Criar Modificação / Review — `478b36c0-ebbf-80ef-8008-d5b21243ac45`.
- Target/Node: ModificationForm / Final — 478b36c0-ebbf-80ef-8008-d5b215c47185 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 154; resolved=false; posição (48364, 2596). Datas das mensagens: 2026-10-23T18:00:45.981Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Resultado = máximo(0, custo bruto − desconto compatível).
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-008; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | CUSTOS-04] Custo final
> Resultado = máximo(0, custo bruto − desconto compatível). É este valor que entra em Ocupados. Nunca criar custo negativo, crédito de Espaços ou desconto em PI/PT a partir da sobra.

## PENPOT-155

- Frame/Node: RQ-033 / Modal / Selecionar talento / Review — `1078c1b9-eb75-8020-8008-d57052dbefca`.
- Target/Node: Selection / Search — 1078c1b9-eb75-8020-8008-d570542f4a90 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 155; resolved=false; posição (39244, 148). Datas das mensagens: 2026-10-23T18:00:46.462Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Comportamento esperado: filtrar o catálogo em contexto por nome e descrição/efeito, preservando o termo ao abrir uma prévia.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | SELETORES-01] Busca no catálogo
> Comportamento esperado: filtrar o catálogo em contexto por nome e descrição/efeito, preservando o termo ao abrir uma prévia. O protótipo mostra o campo, mas não executa a busca. Usar o catálogo aprovado, não transformar as amostras de opções em lista exaustiva.

## PENPOT-156

- Frame/Node: RQ-033 / Modal / Selecionar talento / Review — `1078c1b9-eb75-8020-8008-d57052dbefca`.
- Target/Node: Selection / SourceFilter — 1078c1b9-eb75-8020-8008-d570549afc3a (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 156; resolved=false; posição (39908, 148). Datas das mensagens: 2026-10-23T18:00:46.939Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Origem separa opções do livro e personalizadas; botões de filtro restringem a lista conforme a categoria.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | SELETORES-02] Origem e filtros
> Origem separa opções do livro e personalizadas; botões de filtro restringem a lista conforme a categoria. Filtrar não concede, compra ou aplica uma opção. Registrar a origem no dado para distinguir texto do livro de cadastro do jogador.

## PENPOT-157

- Frame/Node: RQ-033 / Modal / Selecionar talento / Review — `1078c1b9-eb75-8020-8008-d57052dbefca`.
- Target/Node: Selection / Preview / Name — 1078c1b9-eb75-8020-8008-d57056bc3bbc (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 157; resolved=false; posição (39692, 388). Datas das mensagens: 2026-10-23T18:01:15.898Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Nos seletores com lista e prévia, clicar numa linha atualiza nome, efeito, requisitos, custos e referência da opção em foco.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | SELETORES-03] Prévia da opção
> Nos seletores com lista e prévia, clicar numa linha atualiza nome, efeito, requisitos, custos e referência da opção em foco. Isso é pré-seleção; a confirmação é a ação Selecionar. O seletor de Modificações é a exceção de inclusão imediata por cartão.

## PENPOT-158

- Frame/Node: RQ-033 / Modal / Selecionar talento / Review — `1078c1b9-eb75-8020-8008-d57052dbefca`.
- Target/Node: Selection / Confirm — 1078c1b9-eb75-8020-8008-d57058a5d360 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 158; resolved=false; posição (40020, 788). Datas das mensagens: 2026-10-23T18:01:16.382Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Na implementação, confirmar vincula a opção ao personagem/registro de origem e fecha o seletor.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | SELETORES-04] Confirmar seleção
> Na implementação, confirmar vincula a opção ao personagem/registro de origem e fecha o seletor. Validar espaço e requisitos aplicáveis. Selecionar Talento, habilidade escolhível, Variante ou Personalidade não calcula seus bônus na ficha automaticamente.

## PENPOT-159

- Frame/Node: RQ-033 / Modal / Selecionar talento / Review — `1078c1b9-eb75-8020-8008-d57052dbefca`.
- Target/Node: Selection / CreateCustom — 1078c1b9-eb75-8020-8008-d57057c8735f (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 159; resolved=false; posição (39244, 788). Datas das mensagens: 2026-10-23T18:01:16.871Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Abre o formulário sobre o seletor.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | SELETORES-05] Criar opção personalizada
> Abre o formulário sobre o seletor. Criar e voltar cadastra a opção e devolve ao catálogo; a aquisição/uso é uma etapa separada conforme a categoria. Preservar busca e contexto anterior ao voltar.

## PENPOT-160

- Frame/Node: RQ-033 / Modal / Selecionar talento / Review — `1078c1b9-eb75-8020-8008-d57052dbefca`.
- Target/Node: Selection / Cancel — 1078c1b9-eb75-8020-8008-d5705840aee0 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 160; resolved=false; posição (39860, 788). Datas das mensagens: 2026-10-23T18:01:17.357Z.
- Feature: talents / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Cancelar/× fecham o popup sem confirmar a escolha e preservam a vista que o abriu.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003; DESIGN-003/004.
- SPEC relacionada: SPEC-009 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-OPTIONS de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | SELETORES-06] Cancelar e fechar
> Cancelar/× fecham o popup sem confirmar a escolha e preservam a vista que o abriu. Evitar navegar sempre para uma aba fixa. Clique externo está desativado no padrão atual; restaurar foco no acionador na implementação.

## PENPOT-161

- Frame/Node: RQ-042 / Modal / Selecionar Modificação / Review — `478b36c0-ebbf-80ef-8008-d5b93dd56985`.
- Target/Node: ModificationSelector / Search — 478b36c0-ebbf-80ef-8008-d5b93f5bcd19 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 161; resolved=false; posição (50668, 148). Datas das mensagens: 2026-10-23T18:01:17.840Z.
- Feature: techniques / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Filtrar as 24 referências por nome ou efeito.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-004 / CONTENT-003; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-TECHNIQUES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

- Decisão vinculada: DECISION-025.

Comentário original:

> [DEV RQ-043 | SELETORES-07] Busca de Modificações
> Filtrar as 24 referências por nome ou efeito. Dados completos e resumos estão em RQs/RQ-042-modification-catalog.json. Cada cartão adiciona uma opção imediatamente; não exige o botão Selecionar usado pelos outros catálogos. Guardar descrição integral no registro, mesmo exibindo um resumo.

## PENPOT-162

- Frame/Node: RQ-032 / Sheet / Components and Handoff / Review — `1078c1b9-eb75-8020-8008-d56a02a7ef7a`.
- Target/Node: RQ-032 / Sheet / Components and Handoff / Review — 1078c1b9-eb75-8020-8008-d56a02a7ef7a (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 162; resolved=false; posição (34732, 2172). Datas das mensagens: 2026-10-23T18:01:18.313Z.
- Feature: shared/ui / character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER.
- Interpretação: Padrão da ficha: lápis/sublinhado ferrugem = entrada manual; seta = seleção; superfície neutra e = indicam resultado ou leitura vinculada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

- Decisão vinculada: DECISION-025.

Comentário original:

> [DEV RQ-043 | PADROES-01] Legenda dos componentes e dados
> Padrão da ficha: lápis/sublinhado ferrugem = entrada manual; seta = seleção; superfície neutra e = indicam resultado ou leitura vinculada. Reutilizar esses papéis em vez de tornar todos os campos editáveis. Cores, fontes e espaçamentos estão nas RQs da ficha e nos componentes; os números do personagem são amostras.

## PENPOT-163

- Frame/Node: RQ-033 / Modals / Flow and Components / Review — `1078c1b9-eb75-8020-8008-d5700f836b52`.
- Target/Node: RQ-033 / Modals / Flow and Components / Review — 1078c1b9-eb75-8020-8008-d5700f836b52 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 163; resolved=false; posição (41516, 3084). Datas das mensagens: 2026-10-23T18:01:18.791Z.
- Feature: shared/ui / character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER.
- Interpretação: Na implementação, manter foco dentro do modal, permitir uso por teclado e devolver foco ao acionador ao fechar.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-003; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-043 | PADROES-02] Comportamento comum dos modais
> Na implementação, manter foco dentro do modal, permitir uso por teclado e devolver foco ao acionador ao fechar. Esc deve seguir Cancelar. Não fechar por clique externo no padrão atual. Avançar/Voltar entre etapas preserva o rascunho; confirmar só salva após validação. As camadas do protótipo demonstram navegação, sem dados reais.

## PENPOT-164

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: EXP / Sheet / DamageDefenseRow / Default — f5beac06-6a21-802c-8008-d5c211cb019d (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 164; resolved=false; posição (34060, 1412). Datas das mensagens: 2026-10-23T18:29:33.714Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER, CONTENT.
- Interpretação: Tabela repetível abaixo de Condições.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-044 | RD-01] RD por tipo e contexto
> Tabela repetível abaixo de Condições. Cada linha registra tipo de dano/contexto, RD específica, resistência e imunidade. Três linhas vazias são exemplos, não um limite e não concedem proteção. Respeitar condições e acúmulo da origem; não interpretar automaticamente qualquer descrição. A lista acompanha a altura das condições.

## PENPOT-165

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: DamageDefense / RD — f5beac06-6a21-802c-8008-d5c2128cea66 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 165; resolved=false; posição (34296, 1420). Datas das mensagens: 2026-10-23T18:29:34.202Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Valor manual não negativo, inicialmente 0, válido somente para o tipo/contexto desta linha.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-044 | RD-02] Valor de RD específica
> Valor manual não negativo, inicialmente 0, válido somente para o tipo/contexto desta linha. Não presumir redução universal nem somar fontes que não autorizem acúmulo. RD de uma reação de Bloqueio continua condicional à reação; barreiras com PV próprios são registros distintos.

## PENPOT-166

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: DamageDefense / Resistance — f5beac06-6a21-802c-8008-d5c212e010e4 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 166; resolved=false; posição (34384, 1420). Datas das mensagens: 2026-10-23T18:29:34.705Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Toggle independente por linha.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-044 | RD-03] Resistência ao dano
> Toggle independente por linha. Desligado por padrão. Ligado registra resistência ao dano correspondente: reduzir esse dano à metade e depois aplicar RD conforme livro 7.12. Não é bônus de um teste de resistência. Respeitar gatilhos e duração da fonte.

## PENPOT-167

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: DamageDefense / Immunity — f5beac06-6a21-802c-8008-d5c2130b847e (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 167; resolved=false; posição (34496, 1420). Datas das mensagens: 2026-10-23T18:29:35.197Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Toggle independente por linha, desligado por padrão.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-044 | RD-04] Imunidade ao dano
> Toggle independente por linha, desligado por padrão. Ligado registra imunidade somente ao tipo/contexto indicado e nas condições da origem. Não conceder imunidade global. Resistência e imunidade não acumulam duas reduções sobre o dano já anulado.

## PENPOT-168

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: DamageDefenses / AddType — f5beac06-6a21-802c-8008-d5c213b34636 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 168; resolved=false; posição (34384, 1548). Datas das mensagens: 2026-10-23T18:29:35.683Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER.
- Interpretação: Na implementação, acrescenta uma linha vazia à tabela preservando as existentes.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-044 | RD-05] Adicionar tipo de dano
> Na implementação, acrescenta uma linha vazia à tabela preservando as existentes. A quantidade de três linhas no desenho não é limite. Tipo/contexto e RD são editáveis; toggles iniciam desligados. O protótipo estático não acrescenta dados reais.

## PENPOT-169

- Frame/Node: RQ-044 / Components / Damage defenses / Review — `f5beac06-6a21-802c-8008-d5c1d080f14d`.
- Target/Node: RQ-044 / Components / Damage defenses / Review — f5beac06-6a21-802c-8008-d5c1d080f14d (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 169; resolved=false; posição (51788, 12). Datas das mensagens: 2026-10-23T18:29:36.169Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, PLACEHOLDER.
- Interpretação: Mesmo componente reutilizado nas duas colunas.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-044 | RD-06] Estados do toggle de defesa
> Mesmo componente reutilizado nas duas colunas. Estados desligado e ligado estão ilustrados; cada instância altera somente sua linha/propriedade. Implementar controle de teclado, nome acessível com tipo de dano e resistência/imunidade, além de estado anunciado. Nenhuma proteção está ligada na amostra.

## PENPOT-170

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Resource / Temporary — f5beac06-6a21-802c-8008-d5c4a300a7dd (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 170; resolved=false; posição (34044, 416). Datas das mensagens: 2026-10-23T18:29:36.652Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Saldo manual separado dos PE atuais e máximos, inicialmente 0.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-01] PE temporários
> Saldo manual separado dos PE atuais e máximos, inicialmente 0. Não alterar a fórmula do máximo ao preencher. Uso, duração e acúmulo dependem do efeito que o concedeu; não inventar ordem universal de consumo nem extrair quantidades automaticamente do texto de opções.

## PENPOT-171

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Resource / Temporary — f5beac06-6a21-802c-8008-d5c4a323cccc (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 171; resolved=false; posição (34452, 416). Datas das mensagens: 2026-10-23T18:29:37.141Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Saldo manual separado dos PI atuais e máximos, inicialmente 0.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-02] PI temporários
> Saldo manual separado dos PI atuais e máximos, inicialmente 0. Não aumentar PI máximo bruto, descontar novamente a reserva ou reservar este saldo automaticamente ao preencher. Custos permitidos, consumo e expiração seguem a origem; não presumir conversão/recuperação universal.

## PENPOT-172

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / AttackBonus — f5beac06-6a21-802c-8008-d5c4e09425d7 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 172; resolved=false; posição (35348, 924). Datas das mensagens: 2026-10-23T18:29:37.620Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Total manual aplicável ao Ataque da Individualidade; valor inicial +0.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-03] Bônus de Ataque da Individualidade
> Total manual aplicável ao Ataque da Individualidade; valor inicial +0. Alimenta o Ataque final nesta seção. Selecionar Talento, habilidade escolhível, Variante ou Personalidade não preenche automaticamente. Usar somente efeitos que se aplicam; efeitos exclusivos de uma Técnica permanecem na sua descrição/modificações, sem repetição do mesmo bônus.

## PENPOT-173

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / AttackFinal — f5beac06-6a21-802c-8008-d5c4e0ee1360 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 173; resolved=false; posição (35636, 924). Datas das mensagens: 2026-10-23T18:29:38.102Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Leitura calculada = Ataque base + Bônus de Ataque válido.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-04] Ataque final
> Leitura calculada = Ataque base + Bônus de Ataque válido. A base contém 1d20 + atributo + proficiência quando aplicável; o bônus soma ao modificador, sem rolar automaticamente. Exemplo: 1d20 +6 com bônus +0 resulta em 1d20 +6. Atualizar após atributo, treinamento/proficiência ou bônus mudar.

## PENPOT-174

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / CDBonus — f5beac06-6a21-802c-8008-d5c4e144810c (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 174; resolved=false; posição (35348, 1020). Datas das mensagens: 2026-10-23T18:29:38.587Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR.
- Interpretação: Total manual aplicável à CD da Individualidade, inicialmente +0.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-05] Bônus de CD da Individualidade
> Total manual aplicável à CD da Individualidade, inicialmente +0. Alimenta a CD final. Seleções de opções não preenchem automaticamente este valor. Aplicar somente efeitos válidos, sem duplicar bônus específicos descritos na Técnica.

## PENPOT-175

- Frame/Node: RQ-045 / Sheet / Individualidade / Review — `1078c1b9-eb75-8020-8008-d56a0c158e46`.
- Target/Node: Individuality / CDFinal — f5beac06-6a21-802c-8008-d5c4e19afbf6 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 175; resolved=false; posição (35636, 1020). Datas das mensagens: 2026-10-23T18:29:39.074Z.
- Feature: abilities / custom-content.
- Tipo: UX, BEHAVIOR, CALCULATION.
- Interpretação: Leitura calculada = CD base + Bônus de CD válido.
- Impacto: especificar entradas/saídas e limites; confrontar mecânica com livro antes de automatizar; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004; CALC-001/002.
- SPEC relacionada: SPEC-003 / SPEC-010 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-ABILITIES de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-06] CD final
> Leitura calculada = CD base + Bônus de CD válido. Base = 10 + proficiência + atributo selecionado. Exemplo: 16 +0 = 16. Recalcular com mudanças das entradas; usar este resultado nas resistências pertinentes, com exceções aprovadas, sem criar nova entrada Ataque/CD no modal da Técnica.

## PENPOT-176

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Conditions / Add — f5beac06-6a21-802c-8008-d5c4c9aa3132 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 176; resolved=false; posição (34384, 1052). Datas das mensagens: 2026-10-23T18:29:39.931Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: Abre o seletor existente do livro, com criação personalizada.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; conteúdo e associação ao board revalidados no MCP em 2026-10-24 (thread aberta); node alvo, validação visual e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-07] Acrescentar condição
> Abre o seletor existente do livro, com criação personalizada. ADICIONAR cria um novo registro e preserva os outros. Não substituir a lista inteira ao confirmar uma opção. Reabrir para adicionar quantas condições forem necessárias; regras de agravamento da mesma condição continuam válidas.

## PENPOT-177

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Condition / Edit — f5beac06-6a21-802c-8008-d5c4de8ad9b8 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 177; resolved=false; posição (34476, 1124). Datas das mensagens: 2026-10-23T18:29:40.446Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT, OPEN_DECISION.
- Interpretação: Lápis identifica edição do registro desta linha: nome/efeito e dados de origem/duração pertinentes.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; conteúdo e associação ao board revalidados no MCP em 2026-10-24 (thread aberta); node alvo, validação visual e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-08] Editar condição registrada
> Lápis identifica edição do registro desta linha: nome/efeito e dados de origem/duração pertinentes. Preservar as outras condições e distinguir registro ativo da definição no catálogo. O design indica a ação; o formulário contextual e a persistência precisam ser implementados.

## PENPOT-178

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: Condition / Remove — f5beac06-6a21-802c-8008-d5c4deecbc07 (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 178; resolved=false; posição (34524, 1124). Datas das mensagens: 2026-10-23T18:29:40.932Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR, CONTENT.
- Interpretação: × encerra/remove somente a condição desta linha.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-005; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; conteúdo e associação ao board revalidados no MCP em 2026-10-24 (thread aberta); node alvo, validação visual e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-09] Encerrar condição registrada
> × encerra/remove somente a condição desta linha. As demais permanecem. Com lista vazia, mostrar Nenhuma condição ativa mantendo o botão de adicionar. Não apagar a definição do catálogo nem desfazer bônus não estruturados sem uma regra correspondente.

## PENPOT-179

- Frame/Node: RQ-045 / Components / Resource temporary / Review — `f5beac06-6a21-802c-8008-d5c485fddcdb`.
- Target/Node: RQ-045 / Components / Resource temporary / Review — f5beac06-6a21-802c-8008-d5c485fddcdb (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 179; resolved=false; posição (51788, 332). Datas das mensagens: 2026-10-23T18:29:41.420Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Variante reutilizada nos três recursos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-007; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-10] Card de recurso com temporário
> Variante reutilizada nos três recursos. Atual e temporário são entradas separadas; máximo é resultado. Temporários não ampliam máximos. A barra representa somente atual/máximo normal. Recursos temporários seguem origem/duração; não foi especificada uma ordem universal de consumo.

## PENPOT-180

- Frame/Node: RQ-045 / Sheet / Ficha geral / Review — `1078c1b9-eb75-8020-8008-d56a0759c8bb`.
- Target/Node: ChoiceBonuses / ManualNote — 478b36c0-ebbf-80ef-8008-d5844e81cc5b (guia complementar; validar existência atual no MCP antes de implementar).
- Thread: seqNumber 180; resolved=false; posição (33372, 1668). Datas das mensagens: 2026-10-23T18:29:41.902Z.
- Feature: character-sheet.
- Tipo: UX, BEHAVIOR.
- Interpretação: Uma linha com Defesa passiva, Deslocamento, Esquiva, Bloqueio, PV máximos e PE máximos.
- Impacto: especificar fluxo/estado descrito e critérios de aceite da feature; aplicar todas as ressalvas do original.
- Business Rules relacionadas: UX-002; DESIGN-003/004.
- SPEC relacionada: SPEC-005 / SPEC-017.
- RQ futuro: a definir após SPEC, no EPIC-SHEET de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.
- Status: CAPTURED / MAPPED; validação detalhada e aprovação do frame pendentes.

Comentário original:

> [DEV RQ-045 | ATUAL-11] Painel compacto de seis bônus
> Uma linha com Defesa passiva, Deslocamento, Esquiva, Bloqueio, PV máximos e PE máximos. RD específica está abaixo de Condições; PV/PE/PI temporários estão nos cards superiores. Ataque/CD e seus bônus estão na Individualidade. Ataques gerais, dano geral, margem e multiplicador crítico foram retirados daqui.

### PENPOT-202 · nova thread de revisão

- Frame: `RQ-045 / Sheet / Ficha geral / REVIEW · affordances editáveis 1280×1920` — `a7fff720-3585-80bf-8008-db3bc4ef0ef6`.
- Comentário vivo, thread seqNumber 202: Nome da ficha, Campanha e Nível são entradas manuais e exibem lápis. Exemplos continuam demonstrativos; resultados derivados e escolhas mantêm seus indicadores existentes.
- Status: REVIEW; não aprovado visualmente. Originais e comentários históricos permanecem intactos.

### PENPOT-203 · nova thread de revisão

- Frame: `RQ-034 / Sheet / Evolução e equipamento / REVIEW · affordances editáveis 1280×1664` — `a7fff720-3585-80bf-8008-db3bc675166f`.
- Comentário vivo, thread seqNumber 203: Item é seleção; Quantidade, Peso, Estado e Observação são entradas manuais nas linhas preenchidas. Linhas vazias não ganham controles; peso desconhecido não aciona cálculo automático.
- Status: REVIEW; não aprovado visualmente. Originais e comentários históricos permanecem intactos.

## Revisão do livro e affordances — 2026-10-28

Fonte viva consultada novamente pelo MCP; [captura das threads 235–252](sources/penpot-individualidades-revision-2026-10-28.json). As transcrições anteriores permanecem históricas. A resposta em PENPOT-249 e PENPOT-252 substituem a indicação antiga de nível manual. Aprovação visual não altera os limites funcionais registrados nos comentários.

### PENPOT-235

- Board: `ffbf9315-a4ea-806d-8008-dbfd1c61ed5e`.
- Estado na captura: aberto.

> [REVISÃO · PDF enviado em 2026-10-28] Esta cópia atualiza o cabeçalho e a nota da Ficha Geral para Especialização de Combate + Enfoque principal. A nova progressão de Individualidades está no capítulo 4: básicas nos níveis 1,3,5,7,9,12; enfoque nos níveis 1,6,12; escolhas de especialização uma por nível 2–12 e independentes dos Talentos. A nota evita declarar aplicação automática de efeitos além do recebimento/progressão indicado pelo livro. O comentário GERAL-18 original permanece histórico; navegar preserva a escolha atual, agora Ofensiva/Vanguarda como exemplo.

### PENPOT-236

- Board: `ffbf9315-a4ea-806d-8008-dbfd367f5806`.
- Estado na captura: aberto.

> [REVISÃO · livro enviado em 2026-10-28] A Base descreve o poder diretamente e não recebe classificação obrigatória (seção 4.2). As referências de Especialização de Combate e Enfoque são apenas leitura do estado do personagem escolhido em Talentos e Habilidades, não atributos da Base nem seletores locais. A nomenclatura antiga Estilo de Domínio foi removida desta revisão. Comentários BASE-01/02/03 do original ficam preservados como histórico, mas as referências a Emissora/Estilo precisam ser substituídas pela nova regra.

### PENPOT-237

- Board: `ffbf9315-a4ea-806d-8008-dbfd5ac94211`.
- Estado na captura: aberto.

> [REVISÃO · PDF enviado em 2026-10-28] O cabeçalho desta aba usa o estado Ofensiva/Vanguarda. As Técnicas pertencem à ficha e não à taxonomia antiga Emissora/Transformação/Mutante; o mesmo personagem e seus dados persistem entre abas. O comentário TECNICAS-01 sobre a lista e consulta continua aplicável.

### PENPOT-238

- Board: `ffbf9315-a4ea-806d-8008-dbfd4f9bbbc9`.
- Estado na captura: aberto.

> [REVISÃO · PDF enviado em 2026-10-28] O cabeçalho desta aba agora usa o estado de exemplo Ofensiva/Vanguarda em vez da antiga Emissora. A aba continua compartilhando o mesmo personagem e sua progressão; conceitos de especialização e enfoque são geridos em Talentos e Habilidades. O comentário EVOLUCAO-01 original sobre o mesmo personagem continua aplicável.

### PENPOT-239

- Board: `ffbf9315-a4ea-806d-8008-dbfd44909b6d`.
- Estado na captura: aberto.

> [REVISÃO · PDF enviado em 2026-10-28] Este estado de handoff demonstra a referência atual da ficha: Especialização de Combate Ofensiva e Enfoque principal Vanguarda. A fonte do personagem é o estado compartilhado do mesmo Sheet, não um valor independente da Base. As opções antigas de Especialização foram removidas da cópia. Padrões de lápis/seta/resultado do comentário PADROES-01 permanecem válidos.

### PENPOT-240

- Board: `ffbf9315-a4ea-806d-8008-dbfafd262cb2`.
- Estado na captura: aberto.

> [REVISÃO · PDF informado em 2026-10-28] Modal atualizado para selecionar a especialização de combate segundo a seção 4.2: Ofensiva, Tática ou Suporte. A escolha de Enfoque é outra decisão, feita no nível 1. Os níveis das básicas vêm do livro. Preservar a regra registrada no comentário anterior: não apagar automaticamente registros ao trocar; revisar compatibilidade com a mesa. As categorias antigas são apenas histórico no original.

### PENPOT-241

- Board: `ffbf9315-a4ea-806d-8008-dbfc01960e93`.
- Estado na captura: aberto.

> [REVISÃO · livro enviado em 2026-10-28] Estudo de fluxo para a escolha do enfoque principal de uma especialização. Para este exemplo, Ofensiva oferece Vanguarda, Duelista e Artilheiro. O enfoque é escolhido no nível 1; os estágios aparecem nos níveis 1, 6 e 12 e acumulam, salvo substituição expressa (seções 4.2–4.3 e seção Ofensiva, pp. 24–29). A escolha é distinta da descrição/conceito da Base. Um único componente pode receber a lista do sistema/especialização em contexto; este frame é amostra de Ofensiva, não enum global do Core.

### PENPOT-242

- Board: `ffbf9315-a4ea-806d-8008-dbfa41bf08f2`.
- Estado na captura: aberto.

> [REVISÃO · PDF informado em 2026-10-28] Baseado na nova edição enviada pelo usuário (SHA-256 1806B11741FF74220BF5D222F58D9380BB2592727F3F8AD4DCCA621FB141BE57), seções 4.2–4.3. Esta cópia substitui para revisão visual as categorias Emissora/Transformação/Mutante e Estilo de Domínio. Modelo atual: especialização de combate Ofensiva/Tática/Suporte, enfoque principal escolhido no nível 1, estágios Inicial/N1, Avançado/N6 e Máximo/N12; estágios cumulativos salvo substituição expressa. Seis básicas automáticas nos níveis 1,3,5,7,9,12. A Base não recebe classificação obrigatória; Talentos são independentes. Resumos conferidos com a seção específica desta especialização. Exemplos não são defaults.

### PENPOT-243

- Board: `ffbf9315-a4ea-806d-8008-dbfadd6b996f`.
- Estado na captura: aberto.

> [REVISÃO · PDF informado em 2026-10-28] Cópia baseada no PDF atualizado enviado pelo usuário, SHA-256 1806B11741FF74220BF5D222F58D9380BB2592727F3F8AD4DCCA621FB141BE57; seções 4.2–4.3 e especialização indicada: Tática · Atirador. A edição atual usa especialização de combate Ofensiva/Tática/Suporte e enfoque escolhido no nível 1 (estágios Inicial/N1, Avançado/N6 e Máximo/N12, cumulativos salvo substituição expressa). Concede básicas automáticas nos níveis 1,3,5,7,9,12 e uma habilidade escolhida a cada nível 2–12. A Base descreve o poder sem classificação obrigatória; Talentos são independentes. Os resumos das básicas foram conferidos no capítulo correspondente. Exemplos não são defaults.

### PENPOT-244

- Board: `ffbf9315-a4ea-806d-8008-dbfae55a695a`.
- Estado na captura: aberto.

> [REVISÃO · PDF informado em 2026-10-28] Cópia baseada no PDF atualizado enviado pelo usuário, SHA-256 1806B11741FF74220BF5D222F58D9380BB2592727F3F8AD4DCCA621FB141BE57; seções 4.2–4.3 e especialização indicada: Suporte · Guardião. A edição atual usa especialização de combate Ofensiva/Tática/Suporte e enfoque escolhido no nível 1 (estágios Inicial/N1, Avançado/N6 e Máximo/N12, cumulativos salvo substituição expressa). Concede básicas automáticas nos níveis 1,3,5,7,9,12 e uma habilidade escolhida a cada nível 2–12. A Base descreve o poder sem classificação obrigatória; Talentos são independentes. Os resumos das básicas foram conferidos no capítulo correspondente. Exemplos não são defaults.

### PENPOT-245

- Board: `ffbf9315-a4ea-806d-8008-dbfb1671af71`.
- Estado na captura: aberto.

> [REVISÃO · fonte enviada em 2026-10-28] Modal de catálogo baseado na seção Habilidades escolhidas e no exemplo Golpes de Pressão do livro atualizado. Por especialização, o catálogo tem 18 opções comuns e 3 por enfoque; para um enfoque selecionado, listar 21 disponíveis. Opções de enfoque exigem o enfoque principal; todas mantêm nível/requisitos e desbloqueio nos níveis 2, 6 e 10. Uma habilidade escolhida por nível 2–12, total 11. Selecionar registra, não aplica efeitos automaticamente. Nomes nas listas são amostras do livro, não catálogo completo.

### PENPOT-246

- Board: `ffbf9315-a4ea-806d-8008-dbfd7ba9dcd0`.
- Estado na captura: aberto.

> [REVISÃO · edição do livro enviada em 2026-10-28] Catálogo visual em contexto Tática/Atirador. Os cinco itens de amostra foram substituídos por opções de nível 2 listadas no livro. Há 18 opções comuns e 3 próprias de cada enfoque, totalizando 21 disponíveis no contexto escolhido; níveis/faixas e pré-requisitos continuam validados. A escolha do jogador é uma por nível 2–12 e não aplica efeitos automaticamente. Os nomes são amostras, não catálogo completo.

### PENPOT-247

- Board: `ffbf9315-a4ea-806d-8008-dbfd85d5cc39`.
- Estado na captura: aberto.

> [REVISÃO · edição do livro enviada em 2026-10-28] Catálogo visual em contexto Suporte/Guardião. Os cinco itens de amostra foram substituídos por opções de nível 2 listadas no livro. Há 18 opções comuns e 3 próprias de cada enfoque, totalizando 21 disponíveis no contexto escolhido; níveis/faixas e pré-requisitos continuam validados. A escolha é uma por nível 2–12 e não aplica efeitos automaticamente. Os nomes são amostras, não catálogo completo.

### PENPOT-248

- Board: `ffbf9315-a4ea-806d-8008-dbfb2e23d405`.
- Estado na captura: aberto.

> [REVISÃO · PDF informado em 2026-10-28] A edição atual define opções comuns à especialização e opções com requisito de enfoque principal; os desbloqueios de catálogo ocorrem nos níveis 2, 6 e 10, respeitados pré-requisitos. O personagem escolhe uma habilidade por nível 2–12. O formulário abaixo é um estudo de interface, não decisão de esquema: considerar especialização e enfoque aplicável como contexto. Conteúdo personalizado permanece privado ao usuário; anexá-lo à ficha produz snapshot, sem expor a biblioteca privada. Efeitos escolhidos não se aplicam automaticamente. Fonte: seção 4.2 e Habilidades escolhidas do livro enviado.

### PENPOT-249

- Board: `ffbf9315-a4ea-806d-8008-dbfd1c61ed5e`.
- Estado na captura: aberto.

> [UX · Edição direta] Para quem tem permissão de editar a ficha, ✎ marca valores editáveis diretamente — incluindo nome, campanha e nível. A seta indica seleção; “=” indica resultado calculado. Em formulário ou modal, os próprios controles mostram que são editáveis, sem repetir o lápis.

--- Resposta ---

> [CORREÇÃO · Nível] O nível é calculado automaticamente a partir da Experiência acumulada. O lápis do nível foi substituído por “=”; o comentário anterior fica supersedido quanto à edição do nível. Nome e campanha continuam editáveis.

### PENPOT-250

- Board: `ffbf9315-a4ea-806d-8008-dbfd4f9bbbc9`.
- Estado na captura: aberto.

> [UX · Inventário] O item é escolhido pelo seletor (seta). Quantidade, peso, estado e observação são campos editáveis da linha e usam ✎. Peso “—” significa não informado, não zero; preserve esse estado.

### PENPOT-251

- Board: `ffbf9315-a4ea-806d-8008-dbfd4f9bbbc9`.
- Estado na captura: aberto.

> [UX · Histórico de treinamentos] Os registros preenchidos podem ser corrigidos pelos membros com permissão de edição. ✎ marca os campos do registro; alterações no PT gasto atualizam o saldo Disponível, que continua calculado. As linhas com “—” são placeholders até adicionar um treinamento.

### PENPOT-252

- Board: `ffbf9315-a4ea-806d-8008-dbfd1c61ed5e`.
- Estado na captura: aberto.

> [DECISÃO DE UX · Nível por XP] Experiência acumulada é a entrada editável; nível é resultado calculado automaticamente e somente leitura. “NÍVEL · XP” e o sinal “=” indicam essa relação nas abas da ficha. Não desenhar edição direta do nível.

## Implementação dos seletores — RQ-007

Fonte adicional preservada em [rq007-penpot-catalogs-2026-10-28.json](sources/rq007-penpot-catalogs-2026-10-28.json): comentários resolvidos e abertos dos seletores e criações, texto, geometria e tokens. A precedência de PENPOT-159 sobre o rótulo “Criar e usar” resulta em “Criar e voltar”. Ficha e página Core permanecem separadas; nenhum frame/comentário foi movido ou sobrescrito. [Mapa dos fluxos e exceções](systems/individualidades/CONTENT_CATALOGS.md).

## MD-01 — implementação solicitada

Página d1632c30-3377-80de-8008-df1318e19413, arquivo db879e1e-2a0e-810a-8008-d4337802dd47. Comentários lidos ao vivo antes de editar o projeto; nenhuma alteração no Penpot nesta implementação.

## PENPOT-253 — MD-01 / Escopo

Thread seqNumber 253; tipo UX/BEHAVIOR; resolved=false. Proposta independente SYSTEM/INDIVIDUALIDADES. Preservar páginas anteriores. Fonte primária: página MD-01 e respectiva thread. Implementação: RQ-014.

## PENPOT-254 — MD-01 / Criação compacta

Thread seqNumber 254; tipo UX/BEHAVIOR; resolved=false. Rascunho único; parâmetros e capacidade sob demanda, sem assistente de quatro etapas. Substitui o fluxo antigo neste recorte. Fonte primária: página MD-01 e respectiva thread. Implementação: RQ-014.

## PENPOT-255 — MD-01 / Seletor

Thread seqNumber 255; tipo UX/BEHAVIOR; resolved=false. Intenções e busca dos 24 itens; Ver detalhes não seleciona nem altera Espaços. Fonte primária: página MD-01 e respectiva thread. Implementação: RQ-014.

## PENPOT-256 — MD-01 / Configuração

Thread seqNumber 256; tipo UX/BEHAVIOR; resolved=false. Só a referência concreta inclui um registro e revela campos. Área pede duas formas; voltar preserva escolhas. Fonte primária: página MD-01 e respectiva thread. Implementação: RQ-014.

## PENPOT-257 — MD-01 / Espaços

Thread seqNumber 257; tipo UX/BEHAVIOR/CALCULATION; resolved=false. Total de Grau e extras com origem; custos finais e saldo; nenhum PT/PI automático. Fonte primária: página MD-01 e respectiva thread. Implementação: RQ-014.

## PENPOT-258 — MD-01 / Detalhes

Thread seqNumber 258; tipo UX/BEHAVIOR; resolved=false. Texto integral recolhido e origem na edição atual; sem execução de efeitos. Fonte primária: página MD-01 e respectiva thread. Implementação: RQ-014.

## PENPOT-259 — MD-01 / Personalizada

Thread seqNumber 259; tipo UX/BEHAVIOR; resolved=false. Mesma superfície e fluxo privado existente; criação retorna ao catálogo antes de selecionar. Fonte primária: página MD-01 e respectiva thread. Implementação: RQ-014.

## PENPOT-260 — MD-01 / Cobertura

Thread seqNumber 260; tipo UX/BEHAVIOR; resolved=false. Os 24 itens permanecem; intenções são grupos de UX e não novas regras. Fonte primária: página MD-01 e respectiva thread. Implementação: RQ-014.

## PENPOT-261 — MD-01 / Estados

Thread seqNumber 261; tipo UX/BEHAVIOR; resolved=false. Protótipo de Área, detalhes, retorno, remoção e personalizada; foco/teclado/scroll e limites documentados. Fonte primária: página MD-01 e respectiva thread. Implementação: RQ-014.

## MD-02 — implementação RQ-015

Página 53019619-e2ed-8031-8008-dff5b6d1f6a6, arquivo db879e1e-2a0e-810a-8008-d4337802dd47. Os 22 quadros e comentários PENPOT-262–267 foram consultados; páginas anteriores permanecem intactas. Identificação/Funcionamento/Modificar Técnica + resumo lateral, seleção/configuração na mesma superfície, Mesa recolhida, estados pendentes e uma rolagem de conteúdo. Resumo se reorganiza em tablets.

Conflito explicitamente resolvido: usuário manteve piso universal final, inclusive RD e metros, em vez de ceil/frações dos exemplos. Implementação não altera os quadros/fontes históricos. Livro online preservado em docs/sources/rq015-technique-book.json; opções/cálculos ficam no módulo. Comparação visual é conferência contra a MD-02, não uma nova baseline aprovada automaticamente.

### PENPOT-262 — MD-02, fonte de comportamento

Comentário da proposta MD-02, consultado antes da implementação. Aplicável somente ao editor de Técnicas; os parâmetros selecionados, calculados e manuais são documentados no RQ-015. Não substitui os comentários históricos das demais páginas.

### PENPOT-263 — MD-02, fonte de comportamento

Fonte complementar do mesmo recorte e página. Regras mecânicas seguem o livro atual e as decisões explícitas do usuário.

### PENPOT-264 — MD-02, fonte de comportamento

Fonte complementar do mesmo recorte e página; não autoriza interpretar texto narrativo como efeito executável.

### PENPOT-265 — MD-02, fonte de comportamento

Fonte complementar do mesmo recorte e página; preservada junto à proposta separada, sem mover frames existentes.

### PENPOT-266 — MD-02, fonte de comportamento

Fonte complementar do mesmo recorte e página; detalhes de integração e limites em RQ-015.

### PENPOT-267 — MD-02, fonte de comportamento

Fonte complementar do mesmo recorte e página; arredondamento tem a decisão posterior e explícita de piso universal final.

## RQ-025 — Editor de conteúdo inicial de Template

Página nova `RQ-025 · Editor do Template / Individualidades` (id `abad9564-edeb-80de-8008-e2851f8d1c4b`), criada em separado; nenhuma página ou frame anterior foi movido ou alterado.

- Board `01 · Editor do conteúdo inicial / PROPOSTA` (`abad9564-edeb-80de-8008-e2855317d7ea`): estado inicial tipado, identidade/conceito, construção, seletores de módulo, catálogos oficiais e prévia lateral.
- Board `02 · Editor / identidade estendida e registros / PROPOSTA` (`abad9564-edeb-80de-8008-e2868bc59b97`): campos de identidade estendida, parâmetros de combate, defesas e registros restantes da matriz.
- Board `03 · Prévia e validação / PROPOSTA` (`abad9564-edeb-80de-8008-e285575b4bb6`): prévia somente leitura e validação do schema/referências, com retorno à gestão Core de versões.
- Comment threads 272–276: fronteira Core/módulo; campos permitidos e valores iniciais (DECISION-061/063); privacidade, prévia, publicação imutável e distinção entre campos manuais, selecionados e calculados.
- Escopo visual: desktop 1440×960, aprovado pelo usuário em 2026-11-02. O estilo do módulo deriva da MD-02; a navegação e governança de versões continuam no Core. A aprovação é visual e não substitui os gates de implementação.
- Fluxo relacionado preservado: Core board 56 (versões do autor) → board 58 (preparar nova versão) → editor do módulo (boards 01/02) → prévia (board 03) → gestão Core de versões/publicação. Os comentários 268–271 foram lidos antes do trabalho; a thread 271 recebeu resposta com as decisões posteriores, mantendo o comentário original e a pendência de autoria inativa; boards e comentários anteriores foram preservados.

IDs RQ-025 são internos ao repositório; os números/threads de Penpot acima permanecem IDs externos.

Complemento Core do RQ-025: na página `CORE PLATFORM / APP SHELL`, board `59 / Admin / Criar Template e designar autora / PROPOSTA · desktop 1440×960` (`abad9564-edeb-80de-8008-e2874337afa4`), com thread 277. É uma tela neutra para System Admin escolher nome, sistema e conta autora ativa elegível. Registra que a criação inicia draft vazio, sem publicar, conceder uso ou atribuir autoria/acesso ao Admin. O board 54 aprovado foi exportado/revisado e não foi modificado.

Aceite visual do RQ-025: o usuário aprovou em 2026-11-02 os três boards do editor de Individualidades e o board Core 59 em desktop 1440×960. Respostas de aprovação foram gravadas nas threads 272–275 e 277. O aceite não aprova implementação, responsividade nem comportamento fora dos comentários/regras.

Complemento visual de DECISION-079 — na página `CORE PLATFORM / APP SHELL`, board `60 / Dialog / Descartar rascunho / PROPOSTA · desktop 1440×960` (`93b09a03-b889-80d1-8008-e296498699ad`), thread 278. A composição deriva do dialog 58 de nova versão; boards 56/58 permanecem inalterados. O fundo deste frame mostra um draft em edição e a ação “Descartar”. O estado informa que definição e revisões do draft são eliminadas, preservando versões publicadas/retiradas, seus históricos e Sheets existentes. Cancelar/fechar preserva o draft. A resposta na thread 278 esclarece que a versão publicada não aparece na fixture de fundo, mas permanece preservada. Proposta desktop. O usuário aprovou visualmente em 2026-11-02 (“perfeito, seguimos”); atualização formal da thread 278 pendente porque o plugin suspendeu.


### RQ-025 — implementação e limite da revisão em 2026-11-02

Editor, criação/atribuição Core e descarte foram implementados com o handoff dos boards 01–03, 59 e 60 e threads 272–278 preservados. Chromium validou 1440×960 e layout funcional 1024×768, com screenshots locais em `tmp/rq025-ui`; não constituem baseline aprovada ou aceite responsivo. Após o usuário informar reconexão e aba ativa, `execute_code` ainda retornou “No Penpot instance connected for user token”. Portanto, nenhuma comparação visual ao vivo ou atualização de comentário foi concluída nesta execução. Nenhum board/página/comentário existente foi modificado. A resposta formal de aceite na thread 278 continua pendente. Evidências e rotas em [TEMPLATE_AUTHORING](systems/individualidades/TEMPLATE_AUTHORING.md).
