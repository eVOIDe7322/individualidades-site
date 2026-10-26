# Plano de bootstrap

Status: plano técnico do RQ-002. O bootstrap está implementado e validado na branch `rq/002-technical-bootstrap`, em worktree separado; revisão final e integração ainda estão pendentes. O worktree documental atual continua sem SPA executável e sem tabelas de produto. Esta página registra o plano/contrato; consulte o RQ para escopo e evidências, e não trate a implementação como disponível neste worktree antes da integração.

## Estado de acompanhamento

RQ-002 adicionou a estrutura técnica mínima prevista, incluindo workspace React/Vite, packages, checks de fronteira, configuração Supabase LOCAL e comandos de suporte. `pnpm install --frozen-lockfile`, `pnpm run ci` e `db:start/reset/types/stop` passaram em ambiente local. O smoke E2E usa runner Node que inicia Vite diretamente e o encerra após o teste, evitando o teardown pendurado do servidor gerenciado pelo Playwright no Windows. Nenhuma funcionalidade de ficha foi incluída. O commit permanece separado e aguarda integração após review.

## Sequência a partir da auditoria

1. RQ-001 documental concluído e revisado em `spec/000-foundation`; estabelecer `main` local a partir dessa base e abrir uma branch dedicada para cada RQ de implementação.
2. Revisar o primeiro fluxo proposto em SPEC-001 e detalhar SPEC-002/003/004/005/006/008/011/012/013/014/017/018 no subconjunto necessário. Resolver os gates citados antes de criar RQ de produto. Em paralelo, fechar SPEC-001/002/003 e o subconjunto de SPEC-014/018 necessário ao ambiente. Criar RQ vertical de bootstrap técnico com versões compatíveis fixadas, justificativa de dependências e critérios reais; bootstrap não depende de aprovar as telas ou regras funcionais finais.
3. Criar manifests @individualidades/web, domain, contracts, database-types; Node 24/pnpm fixados, workspaces apps/* e packages/*. Verificar versões/documentação atuais antes de instalar; gerar lockfile sem edição manual.
4. Adicionar strict tsconfig comum, ESLint flat config, import boundaries e scripts. domain com lib ES sem DOM; web com DOM; contratos sem React. Não exportar APIs fictícias nem tipos DB escritos à mão.
5. Criar Vite/React com shell técnico mínimo explicitamente fora da UI final, router/providers e CSS Modules/variables; sem telas inferidas. Não instalar todas as features ou Radix primitives sem uso imediato.
6. Vitest/RTL, Playwright E2E/visual e CI. Primeiro teste significativo comprova fronteiras e inicialização; baseline visual de produto só após SPEC-017 aprovada.
7. Fixar Supabase CLI local; consultar --help e docs da versão. Executar init, revisar config.toml sem secrets, schema_paths ordenados por dependência, seed.sql somente sintético. Definir engine declarativo e prova de reset/diff antes de documentar comando definitivo.
8. SPEC-003/006/012/014/015 fechadas para o domínio afetado → schemas → migrations geradas/revisadas → reset LOCAL → pgTAP positivo/negativo → tipos gerados com aviso. Não criar schema de produto antes disso.
9. Validar imports de contracts/domain nas Edge Functions com o runtime real. Adicionar integração de funções e conferir erro/autorização sem contornar RLS.
10. Reproduzir instalação congelada, check e CI em checkout limpo sem credenciais reais. Somente então anunciar ambiente executável.

## Árvore alvo

```text
AGENTS.md README.md package.json pnpm-workspace.yaml pnpm-lock.yaml
tsconfig.base.json eslint.config.js .env.example .gitignore
apps/web/{AGENTS.md,package.json,vite.config.ts,index.html,src/{app,routes,features,shared,main.tsx}}
packages/{domain,contracts,database-types}
supabase/{AGENTS.md,config.toml,schemas,migrations,functions,tests,seed.sql}
tests/e2e
docs/{documentos temáticos,adr,spec,rq,book,sources}
references/Individualidades.pdf
scripts
```

Arquivos de runtime ausentes são deliberados nesta fase. Readmes mantêm diretórios vazios rastreáveis. Features surgirão conforme capacidade implementada; não criar dezenas de diretórios sem código.

## Contrato dos comandos

| Comando | Hoje | Destino no bootstrap |
| --- | --- | --- |
| pnpm check / check:docs | real, documentação | docs + lint + typecheck + unidade |
| pnpm dev | ausente | Vite web |
| pnpm lint / typecheck | ausentes | todos os workspaces relevantes |
| pnpm test / test:unit | ausentes | Vitest |
| pnpm test:db | ausente | pgTAP/RLS local |
| pnpm test:e2e | ausente | Playwright local |
| pnpm test:visual | ausente | baselines aprovadas e determinísticas |
| pnpm db:start / db:stop | ausentes | Supabase local |
| pnpm db:reset | ausente | reset explícito exclusivamente local |
| pnpm db:types | ausente | geração local com cabeçalho, falha sem DB |
| pnpm build | ausente | build SPA e verificações dos packages |
| pnpm run ci | ausente neste worktree | validação completa; use `pnpm run ci`, pois `pnpm ci` é comando nativo reservado pelo gerenciador para instalação congelada |

Não criar comandos que retornem sucesso sem verificar sua responsabilidade. CI futura: install --frozen-lockfile, check, build, DB/integração/E2E/visual em ambiente local. Instalação dos browsers e Docker documentada.

## Git e worktrees opcionais

```sh
git switch main
git switch -c rq/002-technical-bootstrap
# Alternativa após main existir:
git worktree add ../worktrees/rq-002 -b rq/002-technical-bootstrap main
```

Um RQ/branch/PR vertical. Worktrees não compartilham banco/portas mutáveis: separar project_id e portas locais antes de rodar em paralelo. Não exigir worktrees ou delegação nesta fase.
