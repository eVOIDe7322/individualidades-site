# Requisitos de implementação

RQ-001 [Fundação documental](RQ-001-specification-foundation.md) está DONE. RQ-002 [Bootstrap técnico](RQ-002-technical-bootstrap.md) está implementado e validado na branch `rq/002-technical-bootstrap`; `pnpm run ci` e Supabase LOCAL passaram. Runner E2E próprio resolve o encerramento do servidor no Windows. A revisão e integração ainda estão pendentes. DECISION-018/019 foram fechadas em 2026-10-24; a próxima capacidade candidata é EPIC-ACCESS, ainda sem RQ READY até integrar o bootstrap e demonstrar localmente os fluxos definidos em SPEC-004/006. Escopo e gates estão no [roadmap](../ROADMAP.md#gate-detalhado-do-próximo-rq-candidato). [Template](RQ-000-TEMPLATE.md) para novos RQs.

RQ-000 é modelo; RQ-xxx nos nomes dos boards Penpot é namespace externo de design. Não assumir que existe implementação correspondente neste repositório.

Criar RQ a partir de SPEC suficientemente fechada → citar regras/ADRs/fontes → critérios e testes → branch rq/NNN-slug → mudança vertical → checks → PR/review → main estável. Scope e pendências devem ser revisáveis sem o chat. IDs permanecem estáveis; não gerar centenas de RQs antes de fechar o domínio.
