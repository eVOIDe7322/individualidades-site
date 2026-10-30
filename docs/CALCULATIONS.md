# Inventário inicial de cálculos explicitamente indicados

## CALC-123 — Expressões em descrições (edição atual)

Extensão [RQ-012](rq/RQ-012-training-calculation-formatting.md): treinamentos usam o mesmo renderer e contexto na prévia/tabela/formulário; PT registrados permanecem valores da compra, sem recalcular ou gastar de novo ao mudar XP.

Fonte: pedido explícito do usuário; critérios e limites em [RQ-010](rq/RQ-010-description-calculations.md). Entradas: sete atributos atuais, PROF e NVL. Saída: valor apresentado em cada expressão entre chaves, com piso final e tooltip expandido. Recalcular ao atualizar entradas; conservar texto original. Testes em DescriptionText.test.tsx cobrem aritmética, limites, entradas inválidas e atualização do renderer. Não altera recursos/efeitos. Implementação e evidência seguem o status do RQ; inventário histórico abaixo permanece preservado.

**Atualização 2026-10-28:** os CALCs 101–121 são inventário histórico da edição anterior e conservam seus gates. Nível manual foi substituído pela decisão do usuário em IND-PROG-001 e por CALC-122, cuja tabela usa a fonte atual. Não aplicar taxonomia/páginas antigas à edição nova.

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
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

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

## CALC-103 — PI disponível máximo

- Fonte no livro: 4.5, PDF 61; hash em SOURCES.
- Indicação explícita: PENPOT-007 / 079 / 080 (conversas; consultar originais em PENPOT_NOTES).
- Campo de entrada: PI máximo bruto manual e PI reservado.
- Campo de saída: Bruto menos reservado.
- Momento de atualização: Mudança de bruto ou compromisso.
- Arredondamento: Inteiros; limites de saldo a especificar.
- Casos-limite: Não descontar reserva de novo do saldo livre; temporários separados.
- Teste correspondente planejado: `packages/domain/src/calculations/calc-103.test.ts`, cenários de entradas/limites acima; arquivo ainda inexistente, criar só no RQ aprovado.
- Status: DESIGN_INDICATED / NOT_IMPLEMENTATION_READY. Dependências: SPEC-003/011/017 e decisões pertinentes; fonte mecânica/regras condicionais a revisar.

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
