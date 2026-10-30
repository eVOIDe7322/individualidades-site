# SPEC-019 — Deployment e operação

Scope: CORE. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Deploy continua uma SPA e backend Supabase; módulos compilados com o produto. Nada de microserviços, microfrontend ou plugin runtime. Bootstrap existente precisa de revisão de adequação antes de declarar arquitetura multi-RPG verificada.

Status: DRAFT — limites e gates conhecidos; hosting e runbook de produção ainda não aprovados.

## Objetivo

Definir condições reproduzíveis e seguras para desenvolver em LOCAL e publicar a SPA no ambiente PRODUCTION com Supabase Cloud, sem acoplar o build estático a um fornecedor de hosting antes de decisão/ADR. Esta SPEC organiza requisitos e provas; não autoriza deploy nem determina infraestrutura operacional ainda não decidida.

## Entradas

- [BOOTSTRAP_PLAN](../BOOTSTRAP_PLAN.md) e comandos realmente implementados no `package.json`.
- [ARCHITECTURE](../ARCHITECTURE.md), [SECURITY](../SECURITY.md), SPEC-014, SPEC-016 e SPEC-018.
- Decisões de produto sobre ambientes, deploy e Supabase; [OPEN_DECISIONS](../OPEN_DECISIONS.md).
- ADR de hosting após DECISION-010 ser resolvida. ADR-004 fixa Supabase como backend, não como provedor do frontend.

## Ambientes e limites

### LOCAL

- Node 24 e pnpm fixado no `package.json`; instalação reproduzível a partir do lockfile versionado.
- Supabase CLI/projeto local, banco isolado, migrations e seeds sintéticos; nenhum segredo real de produção.
- `db:reset`, geração de dados e suites automatizadas apontam somente a LOCAL. Comandos devem falhar de forma segura se detectar URL/project ref de produção.
- Cada RQ registra pré-requisitos de Docker, browser e serviços simulados. Worktrees paralelos isolam project ID, portas e dados mutáveis.

### PRODUCTION

- Supabase Cloud é o backend inicial; frontend ainda é uma SPA estática portável sem seleção de hosting.
- Segredos de produção ficam em armazenamento de secrets do fornecedor/ambiente confiável e em configuração Supabase apropriada; nunca no bundle, repositório, logs ou variáveis `VITE_*`.
- Dados e contas de produção nunca são fixtures. Testes automatizados, resets, seeds sintéticos e ensaios de migration não apontam para produção.
- Redirect URLs de OAuth, origem/CORS, domínios de aplicação e callbacks só são configurados após decisão de domínio/hosting e validação de segurança.

STAGING não é requisito inicial. Pode ser proposto em RQ/ADR quando risco operacional justificar; não tratar LOCAL como prova completa de comportamento do provedor de hosting.

## Pipeline e release gates

O futuro pipeline de release deve executar, no mínimo:

1. checkout limpo, runtime/package manager fixados e instalação congelada;
2. check documental, lint, typecheck, build e testes aplicáveis segundo SPEC-018;
3. testes de DB/RLS, Edge, E2E e visual nos ambientes locais dedicados quando aplicáveis;
4. inspeção do artefato estático para garantir ausência de service role, credenciais administrativas e chaves privadas/de APIs pagas;
5. criação do artefato uma vez, com origem rastreada a commit e versões; deploy apenas após gate/review definidos em RQ/ADR;
6. pós-deploy: smoke apropriado sem mutação destrutiva, verificação de versão/saúde e registro de resultado.

Nenhum comando deve declarar sucesso sem verificar sua responsabilidade. Scripts planejados no BOOTSTRAP_PLAN só passam a existir quando implementados e exercitados; não documentar CI como existente antes disso. No bootstrap, `pnpm check` verificava a fundação técnica; na execução atual de RQ-003, `pnpm check`, `pnpm test:e2e`, `pnpm test:edge` e os testes locais de Auth/DB também estão implementados e exercitados. Essas verificações não autorizam deploy nem provam comportamento hospedado.

## Banco e migrations

- Schemas declarativos são estado esperado; migrations versionadas são histórico. Mudança aprovada deve ter diff/migration revisado e reproduzido primeiro em LOCAL.
- Antes de RQ operacional de produção, definir sequência de deploy frontend/banco, compatibilidade entre versões, tratamento de falha e procedimento de reversão. Migrations destrutivas ou irreversíveis exigem etapa explícita e plano de recuperação; não presumir rollback automático de dados.
- O pipeline não deve resetar produção nem carregar seed de teste. Produção recebe somente operação autorizada e auditável; identidade/credenciais do deploy usam privilégio mínimo.
- Tipos de banco são gerados a partir do schema local aprovado, nunca editados manualmente. Build deve detectar drift relevante entre código, tipos, schemas e migrations conforme ferramentas escolhidas no bootstrap.

## Secrets, acesso e observabilidade

- `SUPABASE_SERVICE_ROLE_KEY` e credenciais de provedor ficam restritas a ambiente server-side; nunca em client, artifact, logs ou exemplos com valor real.
- Edge Functions e integrações pagas mantêm autenticação/autorização/quota conforme SEC-001–009 e controles aplicáveis. Produção deve permitir rotação/revogação conforme provedor e política aprovados.
- Logs operacionais não devem incluir senhas, tokens de sessão/link, payloads privados ou secrets. Retenção, telemetria, alertas e acesso de operadores devem ser definidos antes de operação com dados reais.
- Backup, restauração e recuperação de desastre precisam de objetivos/retensão aprovados antes de se afirmar capacidade de recuperação. Histórico de ficha de 30 dias não é backup do banco.

## Rollback e resposta a falha

O runbook futuro especifica gatilhos de rollback, autoridade para executá-lo, passos para voltar a versão estática anterior, compatibilidade do schema e comportamento quando frontend e banco não puderem voltar juntos. Restauração de dados é procedimento separado de rollback de código e depende de política de backup aprovada. Não executar rollback ou deploy nesta etapa.

## Rastreabilidade requerida pelo RQ de deploy

O RQ que introduzir deploy deve registrar:

- provider, domínio, regiões, limites/quotas relevantes e ADR aprovada;
- environments/project refs e origens permitidas, sem incluir valores secretos;
- gatilhos, responsáveis, gates, artefato/commit e evidência de deploy;
- migrations incluídas, ordem/compatibilidade e recovery plan;
- secrets requeridos por nome/finalidade, origem segura, rotação e revogação;
- logs/health checks, alertas, retenção e acesso administrativo;
- smoke pós-deploy e rollback provado em ambiente não produtivo quando possível.

## Pendências e gates

- DECISION-010: provedor/domínio de hosting frontend; bloqueia configuração/deploy de produção e ADR específica.
- DECISION-023: sessão protegida/cookie entre SPA e Edge; bloqueia escolha de domínio/CORS/cookie para compartilhamento persistente.
- DECISION-039: backup, retenção e recuperação de produção.
- DECISION-040: autoridade e gates de release.
- DECISION-041: telemetria, alertas, acesso e retenção operacional.
- SPEC-014/018: controles de segurança e suites aplicáveis ao release.
- Esses itens operacionais precisam ser decididos antes dos marcos indicados; não há valores, fornecedores ou responsáveis aprovados nesta SPEC.
- STAGING permanece opcional e sem decisão de provisionamento.

## Critério de conclusão

Para o RQ afetado: ambiente e provider selecionados por decisão/ADR aplicável; build reproduzível em checkout limpo; pipeline executa checks/testes obrigatórios sem alcançar produção; secrets e permissões validados; migration/deploy compatíveis com recuperação documentada; smoke e rollback testados em ambiente apropriado; evidências vinculadas ao commit. Esta SPEC permanece DRAFT enquanto hosting e os requisitos operacionais necessários à capacidade não forem aprovados.
