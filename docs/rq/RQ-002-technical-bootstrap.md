# RQ-002 — Bootstrap técnico reproduzível

Scope: CROSS-CUTTING. Classificação documental de 2026-10-26 conforme ADR-018; histórico/evidências anteriores permanecem limitados ao recorte executado.

## Status

DONE — implementado, revisado e integrado em `main` (`9b83dcc`). A revalidação de `pnpm run ci` em Windows passou em 2026-10-25 após limitar workers do Vitest e substituir o gerenciamento Playwright do servidor por runner Node. Auth continua fora do escopo e desabilitado; não há funcionalidade de produto. Sem push ou deploy.

## Context

O repositório tem documentação, validador documental e esqueleto de diretórios; não há aplicação executável, runtime tests ou ambiente Supabase local comprovado. O usuário definiu React 19, TypeScript strict, Vite, TanStack Query, Zod, Radix, CSS Modules, Supabase, Node 24 e pnpm Workspaces.

Este RQ propõe a menor estrutura executável e verificável para desenvolvimento futuro por agentes. Não implementa autenticação, ficha ou UI final. Fontes: [BOOTSTRAP_PLAN](../BOOTSTRAP_PLAN.md), [SPEC-001](../spec/SPEC-001.md), [SPEC-014](../spec/SPEC-014.md) e [SPEC-018](../spec/SPEC-018.md).

## Objective

Em checkout limpo, instalar dependências com lockfile congelado, iniciar um shell SPA vazio e Supabase local quando solicitado, validar fronteiras de packages, e executar comandos reais de check/build/test sem credenciais produtivas nem schema de produto.

## Business Rules

- ENV-001: LOCAL e PRODUCTION inicialmente; nunca usar produção para testes/seed.
- ENV-002: Supabase Cloud é backend inicial; hosting SPA continua pendente e build permanece portátil.
- SEC-001/006/018: autorização não depende da UI; service-role key não chega ao browser; migrations/seeds/testes ficam em LOCAL.
- CALC-001: não adicionar cálculos ou regras RPG como parte do shell técnico.

## Related Specs

- SPEC-001: escopo do bootstrap separado da proposta de primeiro fluxo funcional.
- SPEC-002/003: vocabulário e domínio conceitual; sem schema de produto neste RQ.
- SPEC-014: recorte de ameaças/secrets/ambiente local para bootstrap documentado; aplicar critérios acima.
- SPEC-018: critérios de install/check/build/smoke/local DB para bootstrap documentados; validar comandos reais na implementação.
- SPEC-015/016 são dependências somente se o RQ passar a criar schema/API de produto; expansão exige novo escopo.

Pendências: pesquisar versões compatíveis e comandos atuais imediatamente antes de implementar; provar localmente o mecanismo declarativo/CLI do Supabase. DECISION-018/019/022/034 bloqueiam RQs de produto, mas não este ambiente vazio.

## Related ADRs

ADR-001/002/003/004/005/006/007/008/009/014/015. Nenhuma nova ADR necessária se implementação seguir decisões aceitas. ADR-003 não decide hosting; DECISION-010 permanece aberta.

## Penpot Reference

N/A para tela de produto: não há frame aprovado para shell técnico. Nenhuma baseline visual ou interação funcional deve ser inferida. Comentários de ficha e RQs externos do Penpot ficam fora do shell.

## Scope

- Fixar Node 24 e pnpm por mecanismos compatíveis; definir workspaces apps/* e packages/* e lockfile gerado pelo pnpm.
- Criar fronteiras mínimas para web, domain, contracts e database-types; sem exports ou domínio fictícios.
- Strict TypeScript e regras de import: domain sem React/DOM/browser/Supabase/CSS; contracts sem React/features; database-types identificado como gerado e sem tipos manuais de banco.
- SPA mínima React/Vite/Router com providers necessários e shell neutro, sem conteúdo final; CSS Modules/Variables como base, sem tema ou layout inventado.
- Configurar lint/typecheck/build e testes unitários/RTL para fronteiras. Configurar Playwright/E2E apenas com smoke técnico determinístico.
- Criar config Supabase local com versão fixada, estrutura declarativa e comandos explícitos de start/stop/reset local; nenhuma tabela ou política de produto.
- .env.example, .gitignore e instruções LOCAL sem valores secretos. Validar ausência de secret/service role no bundle.
- Atualizar root scripts somente quando cada comando tiver responsabilidade real e falhar em pré-condição ausente.

## Out of Scope

Auth/allowlist funcional, contas/admin, tabelas de produto, RLS, policies, RPC/Edge de produto, seed de pessoas reais, conteúdo do livro, ficha, autosave funcional, offline queue, layout Penpot, acessibilidade específica de produto, visual baseline, hospedagem, produção e integrações pagas.

## Domain Changes

Nenhum domínio RPG ou de ficha executável. Somente packages vazios com documentação/fronteiras provadas. Não introduzir CALC, enum, entidade ou regra de acesso.

## Database Changes

Configuração Supabase local e pastas vazias rastreáveis somente. Nenhuma tabela, grant, RLS, migration de produto, seed de negócio ou tipo TypeScript manual. Se houver schema de ferramenta indispensável, documentar por que não é produto e como reset local reproduz estado.

## Security Impact

- Cliente recebe somente chave publicável/anon destinada a browser; service-role/secret e chaves pagas nunca entram em VITE_*, código cliente ou source maps.
- Nenhum segredo real em .env.example, lockfile, logs, fixtures ou CI.
- Comandos DB de teste/reset falham se URL/project ref não for local. Nunca executar reset/seed em produção.
- Sem Auth/RLS implementadas, não anunciar shell como protegido ou acesso autorizado.
- Nenhum token ou credencial remota necessário para executar docs, build e suites locais do bootstrap.

## Frontend Changes

SPA técnica mínima em apps/web; sem feature folders especulativas e sem tela final. Router e query provider podem ser incluídos apenas se usados pelo shell e exercitados. Radix só entra quando um primitive for usado. Imports seguem fronteiras e APIs públicas.

## Backend Changes

Supabase CLI e serviço LOCAL somente. Provar que supabase start, stop e db reset funcionam com configuração sem secret de produção. Não criar Edge Functions sem operação real. Provar resolução de imports compartilhados em Edge apenas se necessário, sem introduzir API falsa.

## Acceptance Criteria

1. Checkout limpo com Node/pnpm definidos conclui instalação congelada sem editar lockfile à mão.
2. Comandos root dev, check, lint, typecheck, test/unit, build e CI executam trabalho real ou não são expostos até serem implementados.
3. Domain compila sem DOM/React/Supabase; contracts compila sem React; web consome só APIs públicas dos packages.
4. Bundle SPA não contém service-role key, senha, token administrativo ou API key paga.
5. Shell web inicia localmente sem assumir viewport/tela ou aprovar design.
6. Supabase local inicia, para e reseta com dados/config sintéticos; a guarda recusa target remoto/prod.
7. README/AGENTS documentam requisitos, versões, comandos, portas e falhas comuns; checkout limpo reproduz o fluxo.
8. Nenhuma funcionalidade de produto, cálculo RPG, tabela/RLS de produto ou catálogo foi adicionada.

## Tests Required and Evidence

| Critério | Evidência executada em 2026-10-24 | Resultado |
| --- | --- | --- |
| 1, 7 | `pnpm install --frozen-lockfile`; Node 24.6.0 / pnpm 12.15.0; documentação revisada | PASS |
| 2 | `pnpm run ci`; scripts root executam checks reais | PASS |
| 3 | typecheck de domain/contracts/web e `check:boundaries` | PASS |
| 4 | build de produção e scan de marcadores secretos/source maps | PASS |
| 5 | Playwright Chromium verifica o shell pelo heading esperado | PASS |
| 6 | Supabase CLI 2.122.0 local: start, reset, types, stop; guardas local/remota exercitadas | PASS |
| 8 | Revisão do escopo/diff e documentação; sem domínio de produto, schema funcional ou baseline visual | PASS |

O smoke E2E é executado por `scripts/test-e2e.mjs`: Vite inicia como processo Node direto, Playwright reutiliza o servidor, e o runner encerra Vite ao terminar. Isso evita o processo pendurado do `webServer` gerenciado pelo Playwright no Windows. pgTAP/RLS de produto, E2E funcional e visual regression são N/A por ausência de schema, jornadas e frames aprovados.

## Dependencies

- RQ-001 revisado e base Git estável.
- SPEC-014/018 fechadas para bootstrap; versão/CLI atuais conferidos antes de codar.
- Docker disponível para Supabase local; instalação de browsers documentada quando Playwright for incluído.
- Nenhuma resposta a DECISION-018/019/022/034 necessária, pois RQ não implementa acesso ou criação de ficha.

## Migration Notes

Sem dados legados e sem schema de produto. Config/migrations de infraestrutura são locais; provar rollback/reset apenas LOCAL. Tipos DB permanecem gerados quando existir schema declarado; não criar arquivo TypeScript manual para preencher package.

## Definition of Done

Critérios aplicáveis passaram; instalação congelada reproduzida; dependências justificadas e fixadas; lint/typecheck/unit/build/E2E/Supabase local passaram; scan de bundle sem marcadores proibidos ou source maps; docs e comandos conferidos; N/A registrados; nenhum código de produto, schema funcional ou baseline visual inferida. Evidências acima foram executadas em 2026-10-24.
