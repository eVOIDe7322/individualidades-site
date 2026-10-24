# Individualidades — instruções para agentes

Este repositório implementará uma aplicação de fichas de RPG. A fundação SPEC/arquitetura foi concluída; a fase atual é **bootstrap técnico RQ-002**, sem implementação da ficha. Estas instruções especializam o AGENTS editorial do diretório pai. O contexto explícito de produto prevalece sobre a hierarquia editorial do pai.

## Comece aqui

1. Leia [README](README.md), [RQ ativo](docs/rq/README.md), Business Rules citadas e ADRs aplicáveis. O RQ-002 só autoriza o shell técnico, ambiente local e validações documentadas.
2. Identifique domínio, testes existentes e impacto em schema, contratos, segurança e frontend.
3. Consulte as páginas do livro e os comentários Penpot pertinentes antes de alterar comportamento.
4. Registre ambiguidades como DECISION-REQUIRED em OPEN_DECISIONS; continue trabalho independente.
5. Implemente somente critérios fechados do RQ. Sugestão não vira requisito por iniciativa do agente.

## Fontes de verdade

| Responsabilidade | Local |
| --- | --- |
| Produto | docs/PRODUCT.md |
| Glossário | docs/GLOSSARY.md |
| Regras de negócio | docs/BUSINESS_RULES.md |
| Mecânicas RPG | references/Individualidades.pdf + docs/book/ |
| Decisão arquitetural | docs/adr/ |
| Design e comportamento | Penpot + docs/DESIGN_SYSTEM.md + docs/PENPOT_NOTES.md |
| Regra executável | packages/domain/ (ainda sem implementação) |
| Banco atual | supabase/schemas/ |
| Histórico do banco | supabase/migrations/ |
| Tipos DB | packages/database-types/ (geração futura) |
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

Node 24 LTS e pnpm 12.15.0 fixado em package.json. `pnpm check` valida docs, fronteiras, lint, typecheck, unidade e build; `pnpm test:e2e` executa somente smoke técnico. `pnpm db:*` atua apenas em Supabase LOCAL; consulte docs/BOOTSTRAP_PLAN.md e supabase/AGENTS.md. Não anunciar o placeholder como ficha funcional.
Não apresentar testes inexistentes como aprovados. Não testar em produção. LOCAL usa dados sintéticos e Supabase local; PRODUCTION não é alvo de reset, seed ou suíte automatizada.

## Segurança e banco

Leia supabase/AGENTS.md antes de backend. Sem SQL de produto até domínio/permissões fechados. Sem alteração manual de produção, bypass de RLS, senha em plaintext ou secret no browser.
Privacidade é testada com casos negativos. Custom content de terceiros nunca pode ser exposto por associação à ficha; usar snapshot próprio.
Ao alterar schema declarativo, gerar/revisar migration, reset local, testar grants/RLS e regenerar tipos; nunca editar tipos à mão.

## Definition of Done

Critérios do RQ, regras, fontes e pendências vinculados; typecheck/lint/unidade/DB/RLS/integração/E2E/visual aplicáveis aprovados com evidências; schema+migration verificados; docs atualizadas; nenhum TODO crítico oculto. Justificar N/A. Sem baseline visual inferida ou aceite baseado em “parecido”.
O bootstrap técnico está em `rq/002-technical-bootstrap`; comandos implementados nesta branch devem ser descritos como bootstrap, não como aplicação de produto. Links/IDs documentais permanecem verificáveis e o PDF de referência preservado byte a byte.
