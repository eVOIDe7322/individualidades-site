# Integração dos ajustes em main — 2026-10-29/30

Scope: CROSS-CUTTING. Autorização explícita do usuário: reunir todos os ajustes realizados e levá-los à branch main. Integração local; não autoriza push, deploy ou alteração de projeto Supabase remoto.

## Conteúdo

- Arquitetura/documentação multi-RPG e bootstrap (ADR-018, RQ-004).
- Acesso controlado e operação local (RQ-003), incluindo OAuth, revogação e monitor de retenção; limites hospedados permanecem documentados.
- Criação por Template, ficha interativa, perícias, autosave/revisões/histórico e catálogos privados/oficiais (RQ-005/006/007).
- Administração de habilidades, enfoques, expressões nas descrições e organização editorial de habilidades/talentos/treinamentos (RQ-008 a RQ-013).
- Livro atual, fontes históricas, arquivos de fonte tipográfica e respectivas licenças, testes e evidências necessários à reprodução.

## Preservação

Os arquivos de acesso já incorporados por snapshot em RQ-005 foram comparados com o checkout original. Alterações posteriores da ficha prevalecem sobre versões anteriores do mesmo arquivo; mudanças documentais independentes são conciliadas. A configuração OAuth local pendente da worktree main foi preservada no stash `fd724d86e3eabfa6b0b1e1932228aa1978cb603f`, identificado como `main-local-oauth-before-platform-integration-2026-10-30`. A configuração atual já contém Auth/Google habilitados e referências às mesmas variáveis de ambiente; não é necessário reaplicar a configuração antiga de portas. Credenciais .env, caches, logs e artefatos temporários não são versionados.

## RQ-023 — Diretório de acesso à plataforma (2026-11-02)

O diretório administrativo de acessos autorizados e estados de convite/conta foi integrado localmente em `main`. O escopo cobre UI Admin, contrato Core, RPC restrita, Edge Function, documentação e testes; não executa operação hospedada, push ou deploy.

Na integração, passaram `pnpm run ci` (docs, fronteiras, lint, tipos, 63 testes web, 84 testes Node, build, varredura e smoke E2E) e, após registrar a suíte RQ-023 no conjunto unitário, `pnpm test:unit` (63 testes web e 89 testes Node). `pnpm test:rq023:edge` passou 5 cenários de autorização e falha fechada. A suíte local `pnpm test:rq023` havia passado previamente em 2026-11-02, conforme evidência registrada no RQ; não foi repetida nesta integração para evitar alterar a stack Supabase local principal.

A tentativa de replay em fixture isolada não concluiu porque a inicialização do banco terminou inesperadamente; a fixture foi parada e limpa. Portanto, este passe não afirma replay isolado de migration/RLS. Nenhum dado da stack local principal foi alterado.

## Histórico consolidado

- `d5b6ba5`: snapshot completo de acesso controlado e operação local do checkout original.
- `5efa126`: snapshot completo da plataforma, ficha, catálogos, textos estruturados e documentação atual.
- `98d66d5`: conciliação do histórico de acesso com as alterações posteriores da ficha.
- `e667d73`: incorporação do histórico da especificação multi-RPG, preservando decisões posteriores e removendo entradas duplicadas de scripts no package.json.

Todas as branches existentes são ancestrais do resultado consolidado. A atualização de main usa fast-forward após os checks; o checkout principal passa a usar main, enquanto as worktrees de desenvolvimento permanecem preservadas.

## Validação e resultado

Em fixture isolada, passaram o replay das migrations, 176 asserções pgTAP, cenários de autorização/concorrência/Data API e 13 jornadas Chromium. A fixture foi removida e a stack local original preservada. [Evidência de integração](sources/main-integration-validation-2026-10-29.json).

A prova Edge executou no runtime isolado `v1.77.8`, sem rede ou portas publicadas: contratos Core/módulo, estado inicial, progressão XP e rejeição de proprietário forjado passaram. A varredura de 419 arquivos elegíveis não encontrou padrões de credenciais reais.

As etapas de `pnpm check` passaram: documentação, fronteiras AST, lint, tipos, 47 testes web, 66 testes Node, build e varredura do bundle. O build mantém o aviso não bloqueante de chunk acima de 500 kB.

Na primeira execução de `pnpm run ci`, o smoke passou, mas quatro jornadas dependentes da fixture também foram selecionadas pela configuração padrão e falharam pela ausência deliberada da fixture. A seleção foi corrigida em playwright.config.ts: o comando padrão mantém o smoke (1 teste), enquanto playwright.rq005.config.ts mantém as 13 jornadas isoladas, já aprovadas na execução acima. Ambas as listagens foram conferidas; `pnpm test:e2e` passou após a correção. A suíte de produto não foi executada contra dados reais.

As evidências individuais dos RQs permanecem históricas; integração não promove critérios pendentes a DONE nem cria baseline visual aprovada. Nenhum reset da base de uso, push ou deploy faz parte desta integração. O servidor local foi iniciado e GET /login retornou HTTP 200 em http://127.0.0.1:5173.

## RQ-027 ? atualiza??o do livro Individualidades V0.9 (2026-11-06)

A branch rq/027-book-v09-refresh atualizou os cat?logos oficiais, habilidades b?sicas e enfoques, Modifica??es, documenta??o e proveni?ncia para o PDF recebido em 2026-11-05 (SHA-256 2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57). O refresh do cat?logo validou 319 defini??es. As migrations declarativa e de conte?do foram aplicadas ao Supabase LOCAL sem resetar os volumes; nenhum banco hospedado foi alterado. Tipos DB foram regenerados localmente. Build e su?tes de teste n?o foram executados nesta integra??o. O servidor pnpm dev:local ficou ativo em http://127.0.0.1:5173 para teste do usu?rio.