# Plataforma de fichas RPG

Plataforma multi-RPG: Individualidades é o primeiro módulo oficial. A separação aprovada Core Platform / RPG Systems está em [ADR-018](docs/adr/ADR-018-multi-rpg-platform-architecture.md). Consulte o [relatório de adaptação](docs/MULTI_RPG_ADAPTATION.md) e o [prompt de bootstrap revisado](docs/BOOTSTRAP_AI_FIRST_PROMPT.md), aplicado no RQ-004.

Direção visual e UX: [Core Platform / App Shell](docs/CORE_UX_DESIGN_ARCHITECTURE.md), com acesso à nova página Penpot, 50 boards em revisão e separação da ficha de Individualidades preservada.

Plataforma web multi-RPG, inicialmente com suporte oficial a Individualidades, para criar fichas a partir de templates versionados de cada sistema, editar, armazenar, compartilhar, manter histórico e restaurar fichas da lixeira. Acesso restrito por allowlist.

**Estado atual: implementação local multi-RPG, com recortes RQ-003 a RQ-023 em diferentes estados de revisão.** Acesso controlado, criação por Template, edição persistida, catálogos, módulos de Individualidades e capacidades Core seguem os estados e evidências do [índice de RQs](docs/rq/README.md); não trate a numeração como aceite global. Requisitos hospedados de acesso continuam em [ACCESS_READINESS](docs/core/ACCESS_READINESS.md). As seções de progresso abaixo conservam o histórico da implementação. Integração em main não constitui deploy.

## Executar o app atual

Com Docker Desktop em execução e as dependências instaladas, execute na raiz do checkout atualizado:

```powershell
pnpm db:start
pnpm dev:local
```

`pnpm dev:local` também inicia o runtime local de Edge Functions necessário para convites e outras ações administrativas.

Abra http://127.0.0.1:5173/login. A configuração atual usa Supabase LOCAL na porta 55341; credenciais Google permanecem no .env ignorado pelo Git. Se usar uma worktree sem .env, forneça o arquivo do checkout original ao iniciar o Supabase, conforme o registro de ambiente abaixo. Não execute reset para iniciar o app. Integração e limites em [INTEGRATION_MAIN](docs/INTEGRATION_MAIN.md).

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

## Progresso do RQ-005 — 2026-10-28

A branch `rq/005-create-sheet-from-template` contém domínio/contratos para a criação inicial e nível por XP, com fonte atual de Individualidades preservada e defaults vazios confirmados. A base de acesso foi incorporada por snapshot rastreado. O fluxo de criação persistida, catálogo autorizado, lista/grid e renderer de leitura com cinco páginas estão implementados e testados localmente; veja [RQ-005](docs/rq/RQ-005-create-sheet-from-template.md). Edição da ficha, compartilhamento, histórico e autosave ficam fora deste recorte. `pnpm test:rq005` executa banco/API/navegador em fixture descartável isolada; não reseta o banco de uso local.

### Ambiente local desta worktree

O Windows reservou a faixa 54269–54368 durante a retomada. O mesmo projeto/volume individualidades-site foi preservado e reiniciado com API em http://127.0.0.1:55341, banco 55342 e Studio em http://127.0.0.1:55343. A URL do app permanece http://127.0.0.1:5173/login. O Google precisa permitir http://127.0.0.1:55341/auth/v1/callback, mantendo o callback antigo para ambientes que ainda o usam.

Nesta worktree, use pnpm dev:local para obter somente a chave pública do status local e abrir o app; nenhuma chave administrativa entra no browser. Se precisar iniciar os containers novamente, use a configuração desta worktree; as variáveis OAuth continuam no .env do checkout original, sem cópia de segredo: node --env-file=../../.env node_modules/supabase/dist/supabase.js start. Nunca reinicie pela configuração antiga enquanto o Windows reservar essas portas.

scripts/prepare-rq005-local-template.mjs EMAIL prepara uma fixture de Template vazio e grant explícito para uma conta local já confirmada/ativa/autorizada. Não é endpoint de autoria/publicação e não cria uma Sheet. Foi executado para a conta local de teste já aprovada. As três migrations do recorte foram aplicadas via migration up --local sem resetar usuários, Vault ou outros dados.

## Ficha interativa — RQ-006

A branch rq/006-sheet-editing amplia o recorte anterior: 23 perícias reais, campos editáveis por Owner/Editor, gravação por revisão, retry idempotente, detecção de conflito e consulta de histórico. O renderer simplificado foi substituído por estrutura baseada nas medidas dos frames atuais. Estados em branco mantêm valores iniciais e escolhas pendentes. Registros manuais pertencem à ficha; catálogos oficiais completos, biblioteca privada, efeitos automáticos por prosa e construtor avançado de Técnicas não estão implicitamente implementados.

O app ativo em http://127.0.0.1:5173 usa esta worktree. Para abrir este código no VS Code a partir do checkout original: code .worktrees/spec-005-sheet-creation.

## RQ-007 — seletores e conteúdo

Catálogos do livro e fluxos de seleção/criação privada implementados localmente na branch rq/007-content-catalogs. Ver [RQ-007](docs/rq/RQ-007-content-catalogs.md) e [contrato do módulo](docs/systems/individualidades/CONTENT_CATALOGS.md). pnpm test:rq007 usa fixture isolada; não reseta o banco de uso. Aplicação em http://127.0.0.1:5173/sheets, API local 55341.

## RQ-008 — habilidades oficiais

System Admin pode editar habilidades básicas/escolhíveis de Individualidades em http://127.0.0.1:5173/admin/official-abilities, sem precisar de acesso à Sheet. Publicações versionadas atualizam fichas vinculadas; conteúdo privado permanece independente. [RQ-008](docs/rq/RQ-008-official-abilities.md).
