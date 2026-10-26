# Requisitos de implementação

Regra a partir de ADR-018: todo RQ declara Scope CORE, SYSTEM/INDIVIDUALIDADES ou CROSS-CUTTING; novos RPGs usam SYSTEM/<id>. O próximo passo imediato é o [bootstrap AI First revisado](../BOOTSTRAP_AI_FIRST_PROMPT.md), reconciliado com RQ-002 já integrado. Tags de escopo acrescentadas aos RQs históricos são classificação documental; não mudam seu aceite passado.

RQ-001 [Fundação documental](RQ-001-specification-foundation.md) e RQ-002 [Bootstrap técnico](RQ-002-technical-bootstrap.md) estão DONE. RQ-002 foi integrado em `main` no commit `9b83dcc`; `pnpm run ci` passou em Windows em 2026-10-25. Supabase LOCAL está iniciado, mas Auth segue desabilitado conforme escopo do bootstrap. A próxima capacidade candidata é EPIC-ACCESS, ainda sem RQ READY até demonstrar localmente os fluxos definidos em SPEC-004/006. Escopo e gates estão no [roadmap](../ROADMAP.md#gate-detalhado-do-próximo-rq-candidato). [Template](RQ-000-TEMPLATE.md) para novos RQs.

RQ-000 é modelo; RQ-xxx nos nomes dos boards Penpot é namespace externo de design. Não assumir que existe implementação correspondente neste repositório.

RQ-003 [Acesso controlado e autenticação](RQ-003-controlled-access.md) foi criado como **DRAFT — NOT READY**. Probes descartáveis ampliaram a evidência de refresh, Data API CRUD, RPC, Edge e grants, mas integração Google com a barreira/mutex, procedimento administrativo, visual Penpot e schema final ainda bloqueiam início.

Criar RQ a partir de SPEC suficientemente fechada → citar regras/ADRs/fontes → critérios e testes → branch rq/NNN-slug → mudança vertical → checks → PR/review → main estável. Scope e pendências devem ser revisáveis sem o chat. IDs permanecem estáveis; não gerar centenas de RQs antes de fechar o domínio.
