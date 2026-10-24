# ADR-007 — Domínio puro

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §§6,29

## Contexto

Regras executáveis devem ser isoladas e só automatizar o que foi indicado.

## Decisão

packages/domain sem React/browser/DOM/Supabase/CSS; funções puras aprovadas.

## Consequências

Fórmula do livro sozinha não autoriza código. Executabilidade exige CALC ou regra de validação fechada.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
