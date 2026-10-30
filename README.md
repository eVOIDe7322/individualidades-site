# Plataforma de fichas RPG

Plataforma multi-RPG: Individualidades é o primeiro módulo oficial. A separação aprovada Core Platform / RPG Systems está em [ADR-018](docs/adr/ADR-018-multi-rpg-platform-architecture.md). Consulte o [relatório de adaptação](docs/MULTI_RPG_ADAPTATION.md) e o [prompt de bootstrap revisado](docs/BOOTSTRAP_AI_FIRST_PROMPT.md), aplicado no RQ-004.

Direção visual e UX: [Core Platform / App Shell](docs/CORE_UX_DESIGN_ARCHITECTURE.md), com acesso à nova página Penpot, 50 boards em revisão e separação da ficha de Individualidades preservada.

Plataforma web multi-RPG, inicialmente com suporte oficial a Individualidades, para criar fichas a partir de templates versionados de cada sistema, editar, armazenar, compartilhar, manter histórico e restaurar fichas da lixeira. Acesso restrito por allowlist.

**Fase atual: bootstrap multi-RPG revisado e acesso em implementação local.** RQ-004 foi implementado e revalidado; permanece em REVIEW. RQ-003 está IN PROGRESS: os gates locais de banco/RLS, Auth/Edge, revogação Google e alerta de retenção passaram; restam requisitos operacionais hospedados que dependem de projeto e identidade de operador configurados. Nenhum projeto remoto foi alterado. Consulte o [RQ-003](docs/rq/RQ-003-controlled-access.md), o [registro de acesso](docs/core/ACCESS_READINESS.md) e o [roadmap](docs/ROADMAP.md).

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

Requer Node 24 e pnpm da versão indicada em package.json. Instale as dependências com lockfile congelado. A prova Edge requer Docker local; o smoke E2E requer Chromium do Playwright. Nenhum check requer credenciais reais.

```sh
pnpm install --frozen-lockfile
pnpm check
pnpm test:e2e
pnpm test:edge
pnpm dev
```

`pnpm check` executa documentação, fronteiras, lint, tipos, unidade e build com scan do bundle. `pnpm dev` abre o placeholder técnico em http://127.0.0.1:5173. Comandos de banco e limites estão em [BOOTSTRAP_PLAN](docs/BOOTSTRAP_PLAN.md); iniciar Docker não reseta volumes.

## Estrutura

apps/web: SPA técnica; packages/domain: Core puro e módulo Individualidades; packages/contracts: contratos Zod separados por responsabilidade; packages/database-types: tipos gerados; supabase: infraestrutura local; docs: requisitos/fontes; tests/e2e: smoke técnico; tests/edge: prova isolada de imports; references: livro preservado; scripts: verificações e extração. Jornadas e comparação visual de produto são futuras.
Não criamos pastas de todas as features nem tabelas especulativas. Sua expansão seguirá RQs verticais fechados.

Decisões aprovadas no contexto estão registradas como aceitas nas ADRs. SPECs em DRAFT não estão aprovadas. Pendência bloqueia apenas a capacidade afetada. A fundação original inspecionou o Penpot sem alterar; a tarefa posterior de Design Architecture criou somente a página Core e novos assets/comentários de revisão.
