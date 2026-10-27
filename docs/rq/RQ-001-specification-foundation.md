# RQ-001 — Fundação de especificação e arquitetura

Scope: CROSS-CUTTING. Classificação documental de 2026-10-26 conforme ADR-018; histórico/evidências anteriores permanecem limitados ao recorte executado.

## Status

DONE — fundação documental e verificação aprovadas em 2026-10-24. Isso encerra o entregável de especificação; não aprova escopo de release nem libera implementação funcional. Branch spec/000-foundation, integrado localmente após revisão; sem push/deploy.

## Context

Repositório inicial continha apenas o livro; pedido do usuário exige especificar antes de implementar. Fonte: contexto Produto §§1–66 + comentários formais Penpot.

## Objective

Permitir que outro agente encontre fontes, decisões, regras, domínio, limites, plano de implementação e verificações sem reconstruir o chat; detalhar inicialmente o fluxo de acesso autorizado, ficha derivada de template e edição básica, preservando gates em aberto.

## Business Rules

Todas as decisões explícitas consolidadas em [BUSINESS_RULES](../BUSINESS_RULES.md) e SEC-001–009; DESIGN-003 requer registro de comentários.

## Related Specs

[Roadmap SPEC](../spec/README.md), em DRAFT. Esta entrega não fecha 19 SPECs nem 152 páginas de mecânicas.

## Related ADRs

[ADRs iniciais](../adr/README.md), registrando somente decisões explícitas.

## Penpot Reference

Arquivo/página/boards e 180 conversas em [PENPOT_NOTES](../PENPOT_NOTES.md). Inspeção read-only; nenhum frame final implementado.

## Scope

Auditoria, estrutura documental, AGENTS, mapa inicial do livro, decisões, roadmap, template de RQ e validador documental; detalhamento inicial de SPEC-001/004/005/006/008/013 e proposta de escopo do primeiro fluxo.

## Out of Scope

Ficha, auth, SQL de produto/RLS, UI final, catálogo completo, integração paga ou publicação.

## Domain Changes

Mapa conceitual e inventário com proveniência; sem regra executável.

## Database Changes

Nenhuma tabela/migration/tipo gerado. Diretórios e guia de workflow futuros.

## Security Impact

Regras e testes planejados; sem secrets ou conexão remota. Privacidade e permissões pendentes explícitas.

## Frontend Changes

Somente diretórios de responsabilidade e instruções; sem runtime UI.

## Backend Changes

Somente diretórios, instruções e seed sem dados; config ativo adiado ao bootstrap técnico.

## Acceptance Criteria

- Auditoria e plano contrastam estado encontrado com árvore alvo.
- Fontes e prioridades localizáveis; livro preservado com hash.
- ADRs, AGENTS, documentos e SPECs com conteúdo útil e limites explícitos.
- Sumário mapeado, inventário inicial e continuidade por capítulo.
- Comentários preservados e ligados a board/feature/BR/SPEC/épico de RQ.
- Sem regra, aprovação visual ou funcionalidade inventada.
- Primeiro fluxo permanece como proposta de especificação, com DECISION-018/019/022/026/030 e políticas de concorrência como gates.

## Tests Required

pnpm check: links locais/IDs/cobertura estruturada/hash do PDF. Revisão humana de consistência semântica. Unit/DB/E2E/visual N/A: nenhuma aplicação, schema ou UI de produto foi implementada.

## Dependencies

PDF local e MCP Penpot. Dependências temporárias PDF não são runtime da aplicação.

## Migration Notes

Sem dados legados ou migração; manter PDF byte a byte.

## Incremento documental em andamento

Por orientação subsequente do usuário, RQ-001 também detalha o primeiro fluxo proposto em SPEC-001/004/005/006/008/013, o vocabulário/mapa conceitual em SPEC-002/003, o mapeamento inicial do livro em SPEC-011 e os gates de segurança/testes para bootstrap em SPEC-014/018. O lote do livro cobre visualmente pp. 8–19 e, apenas estruturalmente, a extração das pp. 20–29. A ampliação continua documental: não aprova release, arquitetura física, regra mecânica ou comportamento de UI além das fontes citadas.

## Definition of Done

Critérios acima e validação documental passam; relatório de entrega explicita cobertura e limitações. Aceite de produto e decisões pendentes continuam sem aprovação implícita.
