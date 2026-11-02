# Inventário inicial de cálculos explicitamente indicados

## CALC-123 — Expressões em descrições (edição atual)

Extensão [RQ-012](rq/RQ-012-training-calculation-formatting.md): treinamentos usam o mesmo renderer e contexto na prévia/tabela/formulário; PT registrados permanecem valores da compra, sem recalcular ou gastar de novo ao mudar XP. [RQ-019](rq/RQ-019-training-effects-and-editorial-refresh.md) aplica somente efeitos oficiais tipados de evolução.

Fonte: pedido explícito do usuário; critérios e limites em [RQ-010](rq/RQ-010-description-calculations.md). Entradas: sete atributos atuais, PROF e NVL. Saída: valor apresentado em cada expressão entre chaves, com piso final e tooltip expandido. Recalcular ao atualizar entradas; conservar texto original. Testes em DescriptionText.test.tsx cobrem aritmética, limites, entradas inválidas e atualização do renderer. Não altera recursos/efeitos. Implementação e evidência seguem o status do RQ; inventário histórico abaixo permanece preservado.

**Atualização 2026-11-01:** CALC-101/103 foram estendidos para os Treinamentos oficiais explicitamente tipados em RQ-019/RQ-018; demais CALCs históricos conservam seus gates. Nível manual foi substituído pela decisão do usuário em IND-PROG-001 e por CALC-122, cuja tabela usa a fonte atual. Não aplicar taxonomia/páginas antigas à edição nova.

## CALC-129 — Overrides textuais de cálculos por ficha

Status: especificado para RQ-016. Um membro Owner/Editor pode substituir, no escopo da ficha Individualidades, fórmulas de saídas numéricas calculadas. A sintaxe textual de CALC-123 permanece restrita; `AUTO` representa o resultado padrão daquela saída antes do override. O resultado usa piso final. Fórmulas inválidas não substituem o padrão e não executam efeitos nem gastos. Alvos, dependências, persistência e validação estão fechados em [RQ-016](rq/RQ-016-sheet-formula-overrides.md). Valores não numéricos, prosa e escolhas permanecem fora do parser.

Scope: SYSTEM/INDIVIDUALIDADES. Fichas CALC desta página são específicas do sistema; a política genérica de automação está nos aliases CORE-AUTOMATION-001/002. Nenhuma fórmula ou pendência foi alterada pela separação multi-RPG.

CALC-001/002 são regras gerais em BUSINESS_RULES. Identificadores de cálculos individuais começam em **CALC-101** para não colidir. Todos abaixo: **DESIGN_INDICATED / NOT_IMPLEMENTATION_READY**. Comentários autorizam intenção de automação; fórmulas, exceções e fontes ainda precisam de validação detalhada. Nenhuma função implementada.

Não é inventário final exaustivo. Temporários, PI bruto, XP, dinheiro, Outros, Talentos/Variante/Personalidade/escolhíveis são manuais conforme notas; texto livre não é linguagem de efeitos.

## CALC-101 — PV máximos

- Fonte no livro: 2.3, PDF 10; hash em SOURCES.
- Indicação explícita: PENPOT-005 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: FOR, CON, nível, ajustes manuais/automáticos válidos.
- Campo de saída: Máximo PV; atualização do atual pela diferença permanente.
- Momento de atualização: Mudança de atributo/nível/ajuste permanente.
- Arredondamento: DECISION-028: etapa do arredondamento.
- Casos-limite: Nível 1 vs seguintes; preservar dano; temporário separado.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-101.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: REVIEW — fórmula base e efeitos oficiais de PV estão implementados; consultar RQ-019 para limites e automações ainda pendentes.

## CALC-102 — PE máximos

- Fonte no livro: 2.3, PDF 10; hash em SOURCES.
- Indicação explícita: PENPOT-006 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: CON, POD, nível e ajustes válidos.
- Campo de saída: Máximo PE e ajuste permanente no atual.
- Momento de atualização: Mudança das entradas permanentes.
- Arredondamento: DECISION-028; total dos níveis seguintes explicitamente piso.
- Casos-limite: Não acumular totais de níveis anteriores; preservar gasto.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-102.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-103 — PI Máximo e máximo em jogo

- Fonte no livro atual: §2.3, p. 8, e §5.5, p. 76; hash em SOURCES.
- Indicação explícita: PENPOT-007 / 079 / 080 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: PI máximo base na Montagem da Base; PI reservado na página Técnicas.
- PI Máximo = PI máximo base + bônus automáticos de Treinamentos oficiais vinculados. Expansão de Reserva acrescenta +2 por aquisição registrada (Livro atual, §5.5, p. 76; ID oficial `cc3fe8ad-ac94-4680-a8d9-abc09ac250f0`).
- PI Reservado total = ajuste manual de PI reservado + custos Básicos de Técnicas não Passivas com pagamento Reserva marcadas ativas + custos Básicos de Técnicas com Arquétipo Passiva e modo Reserva, incluídos automaticamente. A linha “Passivas em Reserva” pode ser mostrada como discriminação do total, sem representar outra reserva.
- PI máximo em jogo = PI Máximo − PI Reservado total. A ficha geral e o valor de disponibilidade em Técnicas usam esse total ajustado, sujeitos às fórmulas pessoais já configuradas.
- Compras privadas, homônimos, texto editado e registros antigos sem vínculo oficial não concedem esse bônus.
- Campo de saída: PI Máximo total e PI máximo em jogo após reserva.
- Momento de atualização: Mudança na Base, inclusão/remoção do Treinamento oficial ou compromisso de PI.
- Arredondamento: Inteiros; o bônus de Expansão é +2 por registro oficial.
- Casos-limite: Treinamentos personalizados e vínculos sem item oficial não concedem bônus; temporários separados.
- Custos de PT, quantidade máxima de compras conforme Reserva e bônus de outras fontes permanecem fora do cálculo automático deste recorte.
- Status: REVIEW — bônus tipado de Expansão de Reserva (RQ-018) e compromissos de PI de Técnicas (RQ-020) implementados localmente.

## CALC-104 — Proficiência

- Fonte no livro: 3.2, PDF 18; hash em SOURCES.
- Indicação explícita: PENPOT-009 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Nível.
- Campo de saída: Bônus da tabela.
- Momento de atualização: Mudança do nível.
- Arredondamento: Tabela; sem arredondamento.
- Casos-limite históricos: nível fora da tabela/edição inválida. A restrição antiga à conversão de XP foi substituída por IND-PROG-001/CALC-122 em 2026-10-28.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-104.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-105 — Total por perícia

- Fonte no livro: 6.1, PDF 96–97; hash em SOURCES.
- Indicação explícita: PENPOT-010 / 011 / 012 / 013 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Atributo, treino, proficiência, automáticos válidos e Outros.
- Campo de saída: Modificador do teste.
- Momento de atualização: Mudança de entrada pertinente.
- Arredondamento: Conforme regras do bônus; fechar tipos.
- Casos-limite: Não somar 1d20 ao número; treino não duplica; Outros não aplica texto de Talento.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-105.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-106 — Defesa passiva

- Fonte no livro: 7.2, PDF 99; hash em SOURCES.
- Indicação explícita: PENPOT-014 / 021 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: VEL, treino Esquiva, proficiência e bônus permanentes.
- Campo de saída: 6 + entradas aplicáveis.
- Momento de atualização: Mudança das entradas.
- Arredondamento: Inteiros; validar exceções.
- Casos-limite: Não incluir bônus temporário de rolagem indiscriminadamente.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-106.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-107 — Deslocamento normal

- Fonte no livro: 2.3, PDF 11; hash em SOURCES.
- Indicação explícita: PENPOT-015 / 022 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: VEL, modalidade e bônus válidos/manual.
- Campo de saída: 9 + 1,5 × max(VEL,0) e alterações válidas.
- Momento de atualização: Mudança das entradas.
- Arredondamento: Preservar frações; exceções de modalidade.
- Casos-limite: Movimento concedido no turno não altera base; não duplicar VEL.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-107.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-108 — Modificador de Esquiva

- Fonte no livro: 7.2, PDF 99; hash em SOURCES.
- Indicação explícita: PENPOT-016 / 023 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Perícia Esquiva e adicional válido.
- Campo de saída: Modificador defensivo sem d20.
- Momento de atualização: Mudança de entrada.
- Arredondamento: Validar tipo do adicional.
- Casos-limite: Não repetir Outros da perícia.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-108.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-109 — Modificador de Bloqueio

- Fonte no livro: 7.2, PDF 99–101; hash em SOURCES.
- Indicação explícita: PENPOT-017 / 024 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: TEC, treino Luta, Outros/automáticos e adicional.
- Campo de saída: Modificador defensivo.
- Momento de atualização: Mudança das entradas.
- Arredondamento: Verificar seção completa antes de fórmula final.
- Casos-limite: Não duplicar Luta; RD CON da reação não é permanente.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-109.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-110 — Ataque base da Individualidade

- Fonte no livro: Referência mecânica a localizar além de 4.7, PDF 64; hash em SOURCES.
- Indicação explícita: PENPOT-042 / 043 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Atributo selecionado e proficiência quando aplicável/treino.
- Campo de saída: Expressão 1d20 + modificador.
- Momento de atualização: Mudança de atributo/treino/proficiência.
- Arredondamento: Sem rolagem; representação de inteiro assinado.
- Casos-limite: Escolha de Ataque independente da CD; não escolher maior atributo.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-110.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-111 — Básicas liberadas

- Fonte no livro: 3.3 PDF 19; 4.2 PDF 31; hash em SOURCES.
- Indicação explícita: PENPOT-053 / 058 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Nível e especialização.
- Campo de saída: Contagem/lista liberada nas faixas 1,3,5,7,9,12.
- Momento de atualização: Mudança de nível/especialização.
- Arredondamento: Tabela discreta.
- Casos-limite: Futuras visíveis sem aplicar; escolhas internas não desaparecem.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-111.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-112 — PT disponível

- Fonte no livro: 5.2, PDF 89; custos/requisitos correlatos em §§5.1–5.6, PDF 89–95, mapeados em [TRAINING](book/TRAINING.md); hash em SOURCES.
- Indicação explícita: PENPOT-066 / 070 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: PT recebidos (entrada manual acumulada) e soma dos custos de compras efetivamente confirmadas no histórico.
- Campo de saída: PT disponíveis = recebidos − gastos confirmados.
- Momento de atualização: Recebimento manual ou confirmação única de compra; consulta, seleção ou criação de opção personalizada não debita.
- Arredondamento: Não aplicável ao saldo inteiro; custo vem da entrada/regra aplicável.
- Casos-limite: O exemplo 25 − 8 = 17 é ilustrativo; replay não duplica compra; saldo negativo, reembolso/estorno e correção do histórico pendentes em DECISION-042.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-112.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/006/009/010/012/013/016/017, DECISION-042 e RQ de compra; custos foram conferidos em PDF 89–95, mas permissões, histórico concorrente, saldo negativo e correção/reembolso permanecem pendentes.

## CALC-113 — CD base da Individualidade

- Fonte no livro: Referência mecânica a localizar além de 4.7, PDF 64; hash em SOURCES.
- Indicação explícita: PENPOT-044 / 045 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Proficiência e atributo CD.
- Campo de saída: 10 + proficiência + atributo escolhido.
- Momento de atualização: Mudança de atributo/proficiência/escolha.
- Arredondamento: Inteiro; validar exceções de aplicação.
- Casos-limite: Não é rolagem; seleção independente de Ataque.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-113.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-114 — Ataque final

- Fonte no livro: Mesma validação de CALC-110; hash em SOURCES.
- Indicação explícita: PENPOT-172 / 173 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Ataque base e bônus manual válido.
- Campo de saída: Base + bônus sem rolar.
- Momento de atualização: Mudança de base/bônus.
- Arredondamento: Preservar expressão 1d20.
- Casos-limite: Não duplicar bônus específicos de Técnica.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-114.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-115 — CD final

- Fonte no livro: Mesma validação de CALC-113; hash em SOURCES.
- Indicação explícita: PENPOT-174 / 175 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: CD base e bônus manual válido.
- Campo de saída: Base + bônus.
- Momento de atualização: Mudança de base/bônus.
- Arredondamento: Inteiro.
- Casos-limite: Sem recriar input numérico por Técnica; DECISION-027.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-115.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-116 — Espaços-base

- Fonte no livro: 4.7, PDF 63–64; hash em SOURCES.
- Indicação explícita: PENPOT-141 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Grau manual G1–G5.
- Campo de saída: Capacidade 1–5.
- Momento de atualização: Mudança do Grau no contexto.
- Arredondamento: Inteiro/tabela.
- Casos-limite: G0 não usa orçamento; Grau de Aprimoramento não substitui Técnica.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-116.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-117 — Capacidade total

- Fonte no livro: 4.9–4.10, PDF 68–73; 4.14; hash em SOURCES.
- Indicação explícita: PENPOT-142 / 143 / 146 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Espaços-base + extras aprovados de Limitações/Aprimoramentos.
- Campo de saída: Soma de capacidade.
- Momento de atualização: Mudança de Grau/extras.
- Arredondamento: Inteiros.
- Casos-limite: Extras exigem fonte/avaliação; Base/Extremo não concedem novamente.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-117.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-118 — Espaços ocupados

- Fonte no livro: 4.9, PDF 68–71; hash em SOURCES.
- Indicação explícita: PENPOT-144 / 147 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Custos finais das Modificações incluídas.
- Campo de saída: Soma dos finais.
- Momento de atualização: Adicionar/editar/remover Modificação.
- Arredondamento: Inteiros.
- Casos-limite: Linhas vazias não contam; bruto e final não somam juntos.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-118.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-119 — Espaços livres

- Fonte no livro: 4.9–4.10, PDF 68–73; hash em SOURCES.
- Indicação explícita: PENPOT-148 / 150 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Capacidade e ocupados.
- Campo de saída: Capacidade menos ocupados.
- Momento de atualização: Mudança dos totais.
- Arredondamento: Inteiro com sinal.
- Casos-limite: Zero válido; negativo impede concluir; sobra não vira PI/PT.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-119.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-120 — Custo bruto de Modificação

- Fonte no livro: 4.9, PDF 68; hash em SOURCES.
- Indicação explícita: PENPOT-151 / 124 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Classe Menor/Maior/Excepcional.
- Campo de saída: 1/2/3 Espaços.
- Momento de atualização: Mudança da classe no registro.
- Arredondamento: Tabela discreta.
- Casos-limite: Não confundir com Grau ou dano.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-120.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-121 — Custo final de Modificação

- Fonte no livro: 4.4/4.9, PDF 57–58/68–71; hash em SOURCES.
- Indicação explícita: PENPOT-152 / 153 / 154 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: Custo bruto e desconto informado compatível.
- Campo de saída: max(0, bruto − desconto válido).
- Momento de atualização: Mudança de classe/desconto/Qualidade válida.
- Arredondamento: Inteiro; desconto exige avaliação/validação.
- Casos-limite: Automática/Ação Independente sem desconto; sobra não transfere.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-121.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

## CALC-122 — Nível e proficiência por XP acumulado

- Scope: SYSTEM/INDIVIDUALIDADES; fonte atual §§3.1–3.2, PDF p. 14, SHA-256 1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57.
- Indicação explícita: pedido do usuário de nível automático; PENPOT-252 e correção em PENPOT-249. Substitui apenas a antiga indicação de nível manual.
- Entrada: XP acumulado inteiro seguro, não negativo; sem coerção de texto ou arredondamento.
- Saída: nível e proficiência na linha de maior limiar atingido da [tabela atual](systems/individualidades/CURRENT_RULESET.md).
- Atualização: mudança de XP ou leitura inicial. Nível/proficiência não são fontes editáveis persistidas em paralelo.
- Limites: XP 0 → nível 1/+2; XP acima do último limiar → nível 12/+6; negativos, frações, NaN, infinitos e inteiros inseguros são rejeitados.
- Efeitos excluídos: não escolhe/concede opções, aplica bônus, recalcula PV/PE, altera PT ou muda Grau de Técnica.
- Casos exigidos: cada limiar, imediatamente anterior e posterior; invariantes de monotonicidade e entradas inválidas.
- Status: IMPLEMENTED / DOMAIN ONLY no RQ-005; tabela conferida visualmente e automação autorizada. Implementação em `packages/domain/src/systems/individualidades/progression.ts`, casos executados em `scripts/sheet-creation.test.mjs` e prova real Edge. Ainda não ligado à edição de XP na UI; demais efeitos da progressão não foram automatizados.

## Execução no RQ-006 — fonte atual e arredondamento

O usuário fechou DECISION-028: piso no resultado completo. O inventário histórico acima conserva sua origem, mas os seguintes recortes foram revalidados no PDF atual: CALC-101/102 (seção 2.3, PDF 8), CALC-105 (6.1, PDF 79–80), CALC-106/108/109 (7.2, PDF 82), CALC-107 (2.3, PDF 8), CALC-113/114 (fórmula de Ataque/CD, PDF 54, e PENPOT-042/044). CALC-122 já tem tabela atual conferida. Não transportar páginas da edição anterior.

Implementados totais de perícia com treino booleano e Outros assinado; PV/PE com piso somente no total; aumentos permanentes preservam dano/gasto ao elevar atuais pela diferença positiva dos máximos; atuais nulos continuam não informados. Defesa passiva usa somente bônus permanentes do painel, não interpreta Outros condicional. Esquiva/Bloqueio partem das perícias correspondentes. Deslocamento aplica max(VEL,0) uma vez e piso no total conforme a decisão posterior do usuário. Ataque só recebe Proficiência quando a perícia registrada para a aplicação estiver treinada; CD usa atributo próprio. Texto de opções não executa efeitos. PT disponível é relatório do recebido menos registros manuais de gasto, não operação de compra, reembolso ou aplicação de requisitos (DECISION-042 não foi resolvida por este recorte).

Testes numéricos em scripts/sheet-editing.test.mjs e testes SQL de diferenças/revisões em supabase/tests/sheet_editing.test.sql; edição/reload no navegador. Fichas com atributos ímpares são cobertas. Efeitos estruturados, penalidades de condições e alternativas internas continuam com seus próprios gates; nenhum texto livre é interpretado.

## CALC-124 — Espaços de construção, MD-01

Scope: SYSTEM/INDIVIDUALIDADES. Autorização: pedido de implementação e PENPOT-257; PDF atual §4.9 pp.57–59. Total = Grau G1–G5 + extras explicitamente registrados com origem; custo final = custo de classe menos desconto explicitamente escolhido, limitado pelo custo e pela Qualidade relacionada (Q1/Q2:1; Q3/Q4:2; Q5:3). Automática e Ação Independente não recebem desconto. Usados = soma de custos finais; livres = total − usados. Zero válido; negativo não conclui. Testes em scripts/technique-modifications.test.mjs e integração isolada. Extras e compatibilidade continuam decisões humanas, sem inferência textual.

Complemento G0 autorizado pelo usuário: §4.6–4.7 p.53 distingue a Manifestação Instintiva (0 PT, sem Espaços-base) de G1–G5. A leitura de G0 retorna total 0, sem financiar uma construção por extras. O editor grava `construction: null` e preserva os parâmetros de execução e o consumo manual de PI; trocar o Grau não apaga escolhas existentes silenciosamente. Singularidade da Manifestação permanece sob conferência da mesa; este complemento não cria contagem ou concessão automática.

## CALC-125 — Alcance ampliado, MD-01

Scope: SYSTEM/INDIVIDUALIDADES. Fonte: pedido explícito e referência Alcance ampliado em §4.9 p.57. Dobrar uma vez o alcance original calculado, respeitando percepção/obstáculos; não alterar área. Reutilizar CALC-123 para expressão existente e aplicar ×2 ao seu resultado. Não derivar distância por Arquétipo ou de Pessoal/Toque. Preservar entrada original para edição, remoção e futuras mudanças de atributos. Precisão reutiliza CALC-113/114, escolhendo apenas a saída que recebe o acréscimo do livro.

## CALC-126 — Benefícios por Arquétipo e Intensidade, MD-02

Scope: SYSTEM/INDIVIDUALIDADES. Status: IMPLEMENTED / LOCAL VERIFIED, conforme evidência do RQ-015. Autorização: pedido explícito MD-02; livro online §§4.6–4.8, 4.13, 5.4; comentários PENPOT-262–267. Implementação pura em technique-calculations.ts; casos em scripts/technique-editor.test.mjs. Atributo escolhido explicitamente; DP 1–2:d4, 3–4:d6, 5–6:d8, 7–8:d10, 9–10:d12; fora da tabela sem extrapolação. Maestria PROF 2–3:0, 4–5:1, 6:2.

Disparo 3DP+Maestria; Barreira/estrutura destrutível 4DP+Maestria PV, RD 0; Cura 2DP+Maestria PV; Controle 2×atributo m; Reforço atributo/2+Maestria RD; Suporte +3 na rolagem registrada; Mobilidade 3×atributo m. Reação ofensiva 2DP+Maestria; proteção reativa e Reserva usam metade do equivalente ativo, mínimo 1. Natural não herda um efeito ativo completo. Invocação não ganha turnos/ações grátis. Aplicações específicas sem regra estruturada usam registro manual justificado.

Ordem: referência + Maestria + Potência aumentada (+2DP)/Rajada (+1DP) antes de Intensidade (1/1,5/2); depois aplicar **uma** redução pertinente (50% dos dados técnicos de arma/golpe OU 75% por resistência/área), piso somente final, mínimo 1 dado. Arma normal uma vez, fora desses fatores; não interpretar expressão ou bônus externos. Grau altera capacidade, jamais dano/PI. RD ímpar usa piso final por decisão do usuário: CON5, PROF4 → RD3. DP e valores fixos não são intercambiáveis.

## CALC-127 — Distâncias e área, MD-02

Fontes: mesmas de CALC-126, §§4.4, 4.8–4.9. Atributo negativo conta zero nas distâncias. À distância: 9+1,5×atributo; corporal ampliado: 1,5+0,5×atributo; raio: 3+0,5×atributo; linha/cone: 6+0,5×atributo. Alcance ampliado dobra apenas alcance; Grande área triplica somente dimensões. Piso após a expressão completa, sem arredondamento intermediário: POD5 → alcance ampliado 33 m, raio com Grande área 16 m. Precisão consome as saídas existentes de CALC-113/114. Movimento breve/Empurrão pequeno: max(1,5;0,75×atributo) antes do piso final; interceptação limita 1,5×atributo ao deslocamento atual. Percepção, obstáculos e condições continuam conferência contextual; não há executor de combate.

## CALC-128 — PI informativo e custos adicionais, MD-02

§§4.6, 4.10–4.11. Básica/Potencializada/Extrema: 2/4/8 PI, fatores 1/1,5/2; Extrema conserva consequência registrada. Eficiência com origem respeita pisos 1/3/6. Limitações tipadas de PI/PE acrescentam 1/2/4 conforme impacto; Autodano 5/10/20% dos PV máximos (piso). A combinação PI adicional+Eficiência fica manual até DECISION-065; não presumir ordem. A interface rotula Consumo, Reserva e Consumo Contínuo por Intensidade; somente compromissos de Reserva aprovados em RQ-020 reduzem PI Máximo em Jogo, sem debitar PI atual. PT é manual e não recebe registro automático. Entradas ausentes não viram zero definitivo. Valores derivados não são autoridade persistida.
