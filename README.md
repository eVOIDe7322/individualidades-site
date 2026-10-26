# Plataforma de fichas RPG

Plataforma multi-RPG: Individualidades é o primeiro módulo oficial. A separação aprovada Core Platform / RPG Systems está em [ADR-018](docs/adr/ADR-018-multi-rpg-platform-architecture.md). Comece pelo [relatório de adaptação](docs/MULTI_RPG_ADAPTATION.md) e use o [prompt de bootstrap revisado](docs/BOOTSTRAP_AI_FIRST_PROMPT.md) na próxima etapa.

Direção visual e UX: [Core Platform / App Shell](docs/CORE_UX_DESIGN_ARCHITECTURE.md), com acesso à nova página Penpot, 50 boards em revisão e separação da ficha de Individualidades preservada.

Plataforma web multi-RPG, inicialmente com suporte oficial a Individualidades, para criar fichas a partir de templates versionados de cada sistema, editar, armazenar, compartilhar, manter histórico e restaurar fichas da lixeira. Acesso restrito por allowlist.

**Fase atual: especificação e arquitetura.** Este worktree continua documental: não contém aplicação executável, banco de produto, autenticação ou UI final. RQ-002 foi revisado e integrado em `main` no commit `9b83dcc`; consulte [status dos RQs](docs/rq/README.md) e use o worktree de `main` para executar o bootstrap.

Entrega atual: [relatório de fundação com cobertura, pendências e validações](docs/FOUNDATION_REPORT.md).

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
| Qual o próximo passo? | [Status dos RQs](docs/rq/README.md), [roadmap](docs/ROADMAP.md) e [gates do bootstrap](docs/BOOTSTRAP_PLAN.md) |
| Qual era o workspace? | [Auditoria](docs/WORKSPACE_AUDIT.md) |

## Executar a validação disponível

Requer Node 24 e pnpm da versão indicada em package.json. A validação não requer secrets, rede, Docker ou dependências de aplicação.

```sh
node scripts/check-docs.mjs
pnpm check
```

O lockfile registra apenas o workspace documental. pnpm dev/build/test/db:* ainda são **planejados**, com escopo e critérios em BOOTSTRAP_PLAN. Não há servidor para iniciar nesta entrega.

## Estrutura

apps/web: SPA futura; packages/domain: regras puras; packages/contracts: contratos Zod; packages/database-types: tipos gerados; supabase: backend; docs: requisitos/fontes; tests/e2e: jornadas e comparação visual futura; references: livro preservado; scripts: verificações e extração.
Não criamos pastas de todas as features nem tabelas especulativas. Sua expansão seguirá RQs verticais fechados.

Decisões aprovadas no contexto estão registradas como aceitas nas ADRs. SPECs em DRAFT não estão aprovadas. Pendência bloqueia apenas a capacidade afetada. A fundação original inspecionou o Penpot sem alterar; a tarefa posterior de Design Architecture criou somente a página Core e novos assets/comentários de revisão.
