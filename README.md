# Individualidades

Aplicação web para criar fichas de RPG a partir de templates versionados, editar, armazenar, compartilhar, manter histórico e restaurar fichas da lixeira. Acesso restrito por allowlist.

**Fase atual: bootstrap técnico concluído em `rq/002-technical-bootstrap`.** Existe uma SPA técnica de placeholder e uma stack Supabase LOCAL reproduzível. Não existe ficha funcional, banco de produto, autenticação de produto ou UI final.

Fundação documental: [relatório da entrega inicial](docs/FOUNDATION_REPORT.md). Ambiente técnico e comandos: [plano de bootstrap](docs/BOOTSTRAP_PLAN.md).

## Comece por estas fontes

| Pergunta | Documento |
| --- | --- |
| O que é o produto e o que está fora de escopo? | [Produto](docs/PRODUCT.md) |
| Onde estão as regras e termos? | [Regras](docs/BUSINESS_RULES.md), [glossário](docs/GLOSSARY.md) |
| Onde estão o livro e seu mapeamento? | [Fontes](docs/SOURCES.md), [mapa do livro](docs/book/README.md) |
| Onde estão design, comentários e cálculos? | [Design](docs/DESIGN_SYSTEM.md), [notas](docs/PENPOT_NOTES.md), [cálculos candidatos](docs/CALCULATIONS.md) |
| Como o domínio e a segurança se organizam? | [Domínio](docs/DOMAIN_MODEL.md), [permissões](docs/PERMISSIONS.md), [segurança](docs/SECURITY.md) |
| Como navegar e implementar? | [Arquitetura](docs/ARCHITECTURE.md), [ADRs](docs/adr/README.md), [AGENTS](AGENTS.md) |
| Como alterar banco e gerar tipos? | [Guia Supabase](supabase/AGENTS.md) |
| Como testar? | [Estratégia](docs/TEST_STRATEGY.md) |
| O que falta decidir e especificar? | [Decisões](docs/OPEN_DECISIONS.md), [SPEC roadmap](docs/spec/README.md) |
| Como criar RQ? | [Workflow](docs/rq/README.md), [template](docs/rq/RQ-000-TEMPLATE.md) |
| Qual a próxima entrega técnica? | [Bootstrap](docs/BOOTSTRAP_PLAN.md) |
| Qual era o workspace? | [Auditoria](docs/WORKSPACE_AUDIT.md) |

## Ambiente local

Requer Node 24, pnpm 12.15.0, Git e Docker Desktop para as tarefas Supabase. Nenhum secret ou projeto remoto é necessário.

```sh
pnpm install --frozen-lockfile
pnpm dev
pnpm check
pnpm test:e2e
pnpm db:start
pnpm db:reset
pnpm db:types
pnpm db:stop
```

Instale o navegador E2E uma vez com `pnpm exec playwright install chromium`. `pnpm check` roda documentação, fronteiras, lint, typecheck, unidade e build. `pnpm run ci` acrescenta o smoke E2E. Use `pnpm run ci` porque `pnpm ci` é reservado pelo pnpm para instalação congelada. Os comandos de DB usam o CLI fixado e só atuam na instância local; `db:reset` e `db:types` verificam project ID, vínculo e endereço loopback antes de operar.

O placeholder serve apenas para verificar a execução técnica e não é referência visual. A stack Supabase local não possui schema de produto nem dados de seed.

## Estrutura

apps/web: SPA técnica e futura UI por feature; packages/domain: regras puras; packages/contracts: contratos Zod; packages/database-types: tipos gerados; supabase: backend local/de produto; docs: requisitos/fontes; tests/e2e: smoke e jornadas futuras; references: livro preservado; scripts: verificações e segurança local.
Não criamos pastas de todas as features nem tabelas especulativas. Sua expansão seguirá RQs verticais fechados.

Decisões aprovadas no contexto estão registradas como aceitas nas ADRs. SPECs em DRAFT não estão aprovadas. Pendência bloqueia apenas a capacidade afetada. Nenhuma alteração foi feita no Penpot.
