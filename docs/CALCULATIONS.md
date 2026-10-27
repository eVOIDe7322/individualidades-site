# Inventário inicial de cálculos explicitamente indicados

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
- Casos-limite: Nível fora da tabela/edição inválida; não converter XP automaticamente.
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
