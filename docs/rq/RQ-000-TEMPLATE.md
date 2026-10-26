# RQ-XXX — Nome

## Status

DRAFT. Fonte da demanda, autor, branch e data. Estados: DRAFT → READY → IN_PROGRESS → REVIEW → DONE; BLOCKED somente com causa explícita. Este template RQ-000 não é requisito executável.

## Context

Problema concreto e fontes verificáveis. Distinguir decisão aprovada de hipótese. Não depender do histórico do chat.

## Objective

Comportamento observável e resultado delimitado.

## Business Rules

IDs estáveis e links para regras; regras mecânicas com BOOK/seção/página/hash. Nenhuma regra inventada.

## Related Specs

SPECs e saídas fechadas necessárias. Pendências que bloqueiam este RQ.

## Related ADRs

ADRs aplicáveis; nova decisão arquitetural só se necessária.

## Penpot Reference

File/page/node, estado e aprovação, comentários PENPOT-xxx relidos com data, screenshot/viewport oficial. N/A justificado quando sem UI. RQ externo de design identificado separadamente.

## Scope

Classification: CORE | SYSTEM/INDIVIDUALIDADES | CROSS-CUTTING (selecionar uma). Para outro RPG, usar SYSTEM/<id> registrado. Explicar Core afetado, módulo afetado e ponto de composição. Não criar tipos de conteúdo ou UI de RPG em Core.

Mudança vertical mínima em todas as camadas necessárias.

## Out of Scope

Capacidades vizinhas excluídas explicitamente.

## Domain Changes

Entidades/invariantes e CALCs autorizados; dependências e limites.

## Database Changes

Estado declarativo, migration gerada, constraints/grants/RLS e tipos regenerados, ou N/A justificado.

## Security Impact

Quem pode executar/ver, casos negativos, escopo e secrets, revogação e auditoria.

## Frontend Changes

Features/componentes/rotas e estados, comportamento acessível e tokens aprovados.

## Backend Changes

Data API/RPC/Edge, transação/revisão/idempotência e contratos compartilhados.

## Acceptance Criteria

Casos observáveis Given/When/Then ligados a regras/fontes. DECISION-REQUIRED relevante não pode ser preenchido por inferência.

## Tests Required

Matriz critério → teste/caminho → comando/evidência. Unit/RTL/DB/RLS/Edge/E2E/visual aplicáveis; N/A com razão. Não afirmar suíte ainda inexistente como passada.

## Dependencies

RQ/SPEC/decisão/ambiente externos; não fechar RQ se dependência necessária ausente.

## Migration Notes

Dados existentes, compatibilidade/schema_version, rollback e restauração; nunca testar em produção.

## Definition of Done

Critérios atendidos; regras e segurança respeitadas; lint/typecheck/testes aplicáveis aprovados; schema/migration/tipos consistentes; docs atualizadas; diffs revisados; sem TODO crítico oculto; evidências e limites registrados.
