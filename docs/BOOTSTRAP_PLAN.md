# Plano de bootstrap

Status: RQ-004 em REVIEW na branch `rq/004-multi-rpg-bootstrap`, baseada em main/9b83dcc e integrada à especificação spec/001-product-scope/feff6bd sem commit. Revalidação em 2026-10-27: `pnpm run ci` e `pnpm test:edge` passaram; ver evidência atual no [RQ-004](rq/RQ-004-multi-rpg-bootstrap.md). A arquitetura multi-RPG segue ADR-018. Nenhuma funcionalidade final ou schema de produto.

O [registro original do RQ-002](BOOTSTRAP_RQ002_RECORD.md) preserva as evidências anteriores. Resultados atuais ficam no [RQ-004](rq/RQ-004-multi-rpg-bootstrap.md); não confundir execução herdada com verificação desta branch.

## Bootstrap entregue

- Node `>=24 <25`; pnpm fixado em `12.15.0`; workspaces `apps/*` e `packages/*`; lockfile gerado pelo pnpm.
- Packages `@individualidades/web`, `domain`, `contracts` e `database-types`. TypeScript strict; domain e contracts separam src/core de src/systems/individualidades e compilam sem DOM/React. Exports explícitos publicam APIs; barrel raiz expõe somente Core. Namespace legado permanece até DECISION-060.
- Core publica RpgSystemDefinition id/name; Individualidades fornece apenas metadados. Composição estática web valida o único módulo compilado. Não há renderer nem regras RPG.
- Checker TypeScript AST cobre imports, reexports, tipos, imports dinâmicos literais, barrels, fronteiras de features e ciclos. Imports computados e aliases internos sem resolução conhecida são rejeitados. Resolução cobre caminhos relativos e exports explícitos do workspace; novos aliases exigem resolver e testes.
- React/Vite/Router/TanStack Query com placeholder mínimo e CSS Modules/Variables; sem Radix, supabase-js ou features até um RQ os utilizar.
- Vitest/RTL para o shell técnico; Playwright no diretório raiz `tests/e2e` para um smoke determinístico; sem baseline visual.
- ESLint flat config, typecheck, build e scan do bundle (marcadores de segredos e source maps).
- Supabase CLI versionado, config local com pg-delta, Auth desabilitada no arquivo versionado, sem project ref, SQL de produto, migration ou seed de negócio.
- Wrappers `db:reset` e `db:types` exigem project ID conhecido, ausência de vínculo remoto e API URL loopback; reset/typegen usam explicitamente `--local`.
- README e AGENTS documentam comandos, requisitos e limites. Docker Desktop é exigido somente para tarefas Supabase.
- Vite dev usa 5173; Playwright smoke usa 4173; Supabase local usa API 54321, Postgres 54322, shadow Postgres 54320, Studio 54323 e Mailpit 54324. O serviço fica em loopback.

## Versões fixadas

Versões confirmadas em 2026-10-24 com documentação oficial e metadados do registry; lockfile fixa também as dependências transitivas.

| Componente | Versão |
| --- | --- |
| Node.js | 24.x (engine `>=24 <25`) |
| pnpm | 12.15.0 |
| React / React DOM | 19.3.1 |
| Vite / plugin React | 8.3.5 / 6.1.2 |
| React Router | 8.5.0 |
| TanStack Query | 5.104.5 |
| Zod | 4.6.7 |
| TypeScript | 6.0.3 (faixa aceita pelo typescript-eslint atual) |
| ESLint / typescript-eslint | 10.13.0 / 8.72.0 |
| Vitest / RTL | 5.0.5 / 16.3.3 |
| Playwright | 1.64.1 |
| Supabase CLI | 2.122.0 |

Radix Primitives e `@supabase/supabase-js` são stack aprovada, mas permanecem fora das dependências até um RQ usar seus comportamentos. Nenhum package vazio importa runtime fictício.

## Árvore técnica implantada e espaços reservados

```text
AGENTS.md README.md package.json pnpm-workspace.yaml pnpm-lock.yaml
tsconfig.base.json eslint.config.js .env.example .gitignore
apps/web/{AGENTS.md,package.json,vite.config.ts,index.html,src/{app,routes,features,shared,main.tsx}}
packages/{domain/src/{core,systems/individualidades},contracts/src/{core,systems/individualidades},database-types}
supabase/{AGENTS.md,config.toml,schemas,migrations,functions,tests,seed.sql}
tests/{e2e,edge/imports}
docs/{core,systems/individualidades,documentos temáticos,adr,spec,rq,book,sources}
references/Individualidades.pdf
scripts
```

Features, regras executáveis e schema de produto permanecem ausentes por decisão de escopo. Readmes/.gitkeep mantêm espaços vazios rastreáveis. Features surgirão conforme capacidade implementada; não criar dezenas de diretórios sem código.

## Contrato dos comandos

| Comando | Responsabilidade atual |
| --- | --- |
| `pnpm dev` | Vite web na máquina local |
| `pnpm check:docs` | links/IDs/cobertura/hash do PDF |
| `pnpm check:boundaries` | AST: packages, Core/módulos, features, APIs públicas e ciclos |
| `pnpm lint` / `pnpm typecheck` | ESLint e TypeScript nos workspaces |
| `pnpm test` / `pnpm test:unit` | Vitest/RTL + Node: fronteiras AST e guardas locais |
| `pnpm test:e2e` | Playwright smoke local; instalar Chromium uma vez |
| `pnpm test:edge` | imports reais em containers descartáveis Edge Runtime, sem rede ou portas; requer stack local existente |
| `pnpm build` | typecheck, build estático e scan do bundle |
| `pnpm check` | docs + fronteiras + lint + typecheck + unit + build |
| `pnpm run ci` | `check` + smoke E2E (`pnpm ci` é alias reservado do gerenciador para instalação congelada) |
| `pnpm db:start` / `pnpm db:stop` | iniciar/parar apenas a stack Supabase local |
| `pnpm db:reset` | guarda local e `supabase db reset --local` |
| `pnpm db:types` | guarda local e geração com `supabase gen types typescript --local` |
| `pnpm test:db`, `pnpm test:visual` | não expostos: sem schema de produto ou baseline aprovada |

Pré-condições: Node 24 e pnpm 12.15.0; Docker Desktop ligado para `db:*`; Chromium instalado para Playwright. Nenhum comando de reset usa `--linked` ou `--db-url`; seeds e testes não se conectam à produção.

## Validação e limites

RQ-002 tem evidências históricas no registro preservado. RQ-004 registra nova instalação congelada e checks técnicos no próprio RQ. Não inclui reset, seed ou regeneração de tipos: nenhum schema mudou. Containers existentes são retomados preservando volumes. Configuração efetiva de containers previamente iniciados pode diferir do config.toml versionado; não deduzir estado de Auth pelo arquivo.

A prova Edge usa a imagem local já existente, bundle offline com import map explícito e Zod instalado. Executa somente metadados constantes, sem DB/Auth/secrets. Containers temporários são removidos; não há deploy em supabase/functions. Prova de imports não representa integração ou autorização de endpoint funcional.

pgTAP/RLS e visual regression de produto permanecem N/A até RQs e fontes aprovados. Aprovar o bootstrap não aprova design REVIEW nem fecha RQ-003.

## Git e worktrees opcionais

```sh
git switch main
git switch -c rq/002-technical-bootstrap
# Alternativa após main existir:
git worktree add ../worktrees/rq-002 -b rq/002-technical-bootstrap main
```

Um RQ/branch/PR vertical. Worktrees não compartilham banco/portas mutáveis: separar project_id e portas locais antes de rodar em paralelo. Não exigir worktrees ou delegação nesta fase.
