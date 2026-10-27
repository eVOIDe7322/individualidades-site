# Plataforma multi-RPG — instruções para agentes

Este repositório implementará uma plataforma de fichas para múltiplos RPGs; Individualidades é o primeiro módulo oficial. A fase atual é **SPEC + arquitetura + bootstrap técnico multi-RPG**, não implementação da ficha. Estas instruções especializam o AGENTS editorial do diretório pai. O contexto explícito de produto prevalece sobre a hierarquia editorial do pai.

## Comece aqui

1. Leia [README](README.md), [RQ ativo](docs/rq/README.md), Business Rules citadas e ADRs aplicáveis.
2. Identifique domínio, testes existentes e impacto em schema, contratos, segurança e frontend.
3. Classifique a mudança como CORE, SYSTEM/<id> ou CROSS-CUTTING. Consulte livro/Penpot apenas do módulo pertinente e fontes próprias do Core; livro de Individualidades não governa o Core.
4. Registre ambiguidades como DECISION-REQUIRED em OPEN_DECISIONS; continue trabalho independente.
5. Implemente somente critérios fechados do RQ. Sugestão não vira requisito por iniciativa do agente.

## Fontes de verdade

| Responsabilidade | Local |
| --- | --- |
| Produto | docs/PRODUCT.md |
| Glossário | docs/GLOSSARY.md |
| Regras de negócio | docs/BUSINESS_RULES.md |
| Mecânicas Individualidades | references/Individualidades.pdf + docs/book/ + docs/systems/individualidades/ |
| Decisão arquitetural | docs/adr/ |
| Design e comportamento | Penpot + docs/DESIGN_SYSTEM.md + docs/PENPOT_NOTES.md |
| Domínio | packages/domain/ (metadados mínimos; sem mecânicas RPG) |
| Banco atual | supabase/schemas/ |
| Histórico do banco | supabase/migrations/ |
| Tipos DB | packages/database-types/ (gerados; sem tabelas de produto) |
| Contratos | packages/contracts/ |
| Frontend por feature | apps/web/ |
| Segurança/RLS | docs/SECURITY.md + supabase/ |
| Requisito de implementação | docs/rq/ |
| Pendências | docs/OPEN_DECISIONS.md |
| Proveniência | docs/SOURCES.md |

Prioridade: decisões explícitas de produto > livro para mecânicas > Penpot para visual/UX e indicação de automação > ADRs aprovadas posteriormente. Conflitos são registrados; prioridade não autoriza alterar silenciosamente uma mecânica. Comentário prevalece sobre layout para comportamento. Comentário resolvido continua evidência histórica; verificar se foi substituído.

## Fronteiras

- apps/web pode consumir domain, contracts e database-types.
- domain é TypeScript puro: sem React, DOM, browser, Supabase ou CSS.
- contracts usa Zod em contratos compartilhados; não depende de React ou features.
- database-types é exclusivamente gerado: GENERATED FILE — DO NOT EDIT MANUALLY.
- supabase/functions pode consumir contratos e domínio compatíveis com o runtime; provar resolução de imports no bootstrap.
- Features importam APIs públicas (index.ts) de outras features; evitar ciclos e imports em diretórios internos.
- Sem apps/api, packages especulativos, Redux, Tailwind, Next, GraphQL, tRPC ou Turborepo.
- Dependência nova exige necessidade no RQ e atualização de lockfile. Zustand só com necessidade concreta.

## Trabalho rastreável

IDs permanecem estáveis. Livro: BOOK-xxx; comentário: PENPOT-xxx; regra de produto: prefixo do domínio; SPEC-xxx; RQ-xxx; CALC-xxx. Os RQ-xxx existentes no Penpot são **IDs de design externos**, não RQs deste repositório.
Cadeia: fonte/página ou node/comentário → regra → SPEC → RQ → código → teste/evidência.
Não inventar fórmula, catálogo, arredondamento, progressão ou automação. Fórmula no livro não basta: exige design/especificação explícita e ficha CALC validada.

## Git

main deve permanecer estável. Nunca desenvolver diretamente nela. Branches rq/NNN-slug para implementação e spec/NNN-slug para especificação. Não fazer commits, push, PR ou deploy sem necessidade/autorização da tarefa. Não reverter trabalho de outro autor.
RQ vertical mantém docs/domain/contracts/DB/frontend/testes na mesma branch/PR. Worktrees opcionais: ver docs/BOOTSTRAP_PLAN.md. Não iniciar agentes paralelos sem solicitação explícita ou instrução aplicável.

## Comandos e ambiente

Node 24 LTS e pnpm fixado no package.json. RQ-004 concilia o bootstrap técnico com a especificação multi-RPG. pnpm check executa docs, fronteiras AST, lint, tipos, unidade e build; test:e2e prova o shell técnico; test:edge prova imports em container isolado. Consulte docs/BOOTSTRAP_PLAN.md para comandos e limites. Isso não comprova funcionalidades de produto.
Não apresentar testes inexistentes como aprovados. Não testar em produção. LOCAL usa dados sintéticos e Supabase local; PRODUCTION não é alvo de reset, seed ou suíte automatizada.

## Segurança e banco

Leia supabase/AGENTS.md antes de backend. Sem SQL de produto até domínio/permissões fechados. Sem alteração manual de produção, bypass de RLS, senha em plaintext ou secret no browser.
Privacidade é testada com casos negativos. Custom content de terceiros nunca pode ser exposto por associação à ficha; usar snapshot próprio.
Ao alterar schema declarativo, gerar/revisar migration, reset local, testar grants/RLS e regenerar tipos; nunca editar tipos à mão.

## Definition of Done

Critérios do RQ, regras, fontes e pendências vinculados; typecheck/lint/unidade/DB/RLS/integração/E2E/visual aplicáveis aprovados com evidências; schema+migration verificados; docs atualizadas; nenhum TODO crítico oculto. Justificar N/A. Sem baseline visual inferida ou aceite baseado em “parecido”.
Nesta fase: links e IDs verificáveis, limites de cobertura explícitos, fonte preservada, nenhuma funcionalidade final.

## Core ou RPG System?

Antes de trabalhar, aplicar ADR-018 e declarar Scope no RQ. Se a funcionalidade existe por causa de regras de um RPG, colocá-la em systems/<id>; o Core usa Sheet/RpgSystem/Template e não conhece Técnica, PI/PT ou atributos. Core nunca importa módulos, inclusive por reexport; módulo depende de APIs públicas do Core. Composição web/servidor conecta renderer/validador compilados.

Domain e contracts separam src/core de src/systems/individualidades; features específicas ficam em apps/web/src/features/systems/individualidades. Autorização, sharing, histórico, autosave e offline são centrais. Preservar system_id/origem compatíveis e privacidade dos snapshots; não modelar tudo como JSON irrestrito. Novos tipos de conteúdo são do sistema, sem enum global.

Livro/Penpot atuais são de Individualidades; fontes históricas não são reescritas. IDs antigos permanecem aliases em docs/core/RULE_NAMESPACES.md. Usar nomes qualificados em regras novas. Sem builder, DSL, SDK de plugins, microserviços ou novos packages sem necessidade. O bootstrap multi-RPG está implementado e validado na branch `rq/004-multi-rpg-bootstrap`, aguardando revisão. RQ-003 está READY FOR IMPLEMENTATION; a execução começa em branch própria e não promove fixtures para schema de produto.
