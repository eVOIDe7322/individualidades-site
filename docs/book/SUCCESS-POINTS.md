# Pontos de Sucesso

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: mapeamento textual e conferência visual de §9.4, p. 146. Não é implementação de rolagens, saldo transacional ou encerramento de sessão.

Fonte primária: [Individualidades.pdf](../../references/Individualidades.pdf), §9.4, p. 146; edição/hash em [SOURCES](../SOURCES.md). Conceito BOOK-050 em [INVENTORY](INVENTORY.md). Comentário de campo Penpot: PENPOT-076 em [PENPOT_NOTES](../PENPOT_NOTES.md).

## Regra registrada

- O Mestre pode conceder Pontos de Sucesso por interpretação coerente ou interações marcantes.
- Gastar 1 Ponto de Sucesso permite passar automaticamente em um teste.
- Pontos não utilizados expiram ao fim da sessão.

Classificação candidata: recurso temporário de campanha (`SESSION_STATE`), com concessão e julgamento do Mestre (`GM_DECISION`). O livro define a expiração no fim da sessão, mas esta seção não especifica transações, histórico, sessão como entidade digital ou automatização da expiração.

## Penpot

- PENPOT-076 / `EVOLUCAO-12` descreve saldo manual de Pontos de Sucesso. Registrar concessões e gastos conforme a regra usada; não confundir com XP, PT, PE ou PI.
- O comentário não especifica rolagem, confirmação de gasto, quando efetuar o gasto ou um fluxo para finalizar sessão e zerar pontos. Está capturado localmente como `CAPTURED / MAPPED`; estado atual/substituição da thread não foi revalidado no MCP neste lote.

## Ambiguidade e automação

- O texto não diz quando o ponto pode ser gasto em relação à rolagem do teste, nem quais tipos de teste aceitam a passagem automática. DECISION-055 mantém a questão aberta antes de qualquer automação/resolvedor.
- Não automatizar concessão por interpretação/interação, gasto, sucesso do teste ou expiração. O saldo permanece manual enquanto o fluxo de mesa/sessão não estiver especificado.
- Dependências: teste (§1.1), sessão/campanha, PENPOT-076, BOOK-050, DECISION-055.
- P. 146 foi extraída e conferida visualmente; §9.5 começa na mesma página e é o próximo lote.
