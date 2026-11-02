# SPEC-004 — Contas e acesso

Scope: CORE. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

## Diretório administrativo de acesso — 2026-11-01

Por solicitação explícita, System Admin ativo pode consultar a lista de emails autorizados e seu estado geral de autorização/conta/convite por uma API server-side. A consulta não concede acesso a ficha e não expõe auditoria administrativa, motivos, metadata completa de Auth ou identidades fora da allowlist. Usuários sem cargo administrativo persistido não podem enumerar esse diretório. Ver [CORE-ACCESS-007](../BUSINESS_RULES.md) e [RQ-023](../rq/RQ-023-platform-access-directory.md).

Auth, allowlist, conta e administração são Core. Nenhum módulo cria autenticação ou bypass próprios; integração multi-RPG não reabre decisões de acesso fechadas nem conclui gates pendentes.

Status: DRAFT de schema/execução; semântica de RQ-003 fechada para implementação. Em 2026-10-27, o usuário aprovou CORE-AUDIT-001 para o recorte, o contrato CORE-AUTH-006 e o visual Auth 10–19 somente em desktop 1440×960. Probes LOCAL demonstraram provisionamento/OAuth, reconciliação, barreira pré-associação, concorrência SQL, emissão e refresh com revogação, Data API CRUD, RPC invoker e Edge consultando autorização atual com JWT ainda válido, além de captura/replay declarativos do desenho candidato. O controle positivo e negativo do adaptador Google real e os dois ordenamentos de concorrência passaram em fixture descartável com a barreira/mutex candidata. Adoção do schema/grants e validação dos handlers finais com JWT Google são critérios da execução do RQ; não se tratam como prova já aprovada. [Evidência de 2026-10-27](../sources/google-auth-negative-race-probe-2026-10-27.json).

## Objetivo

### Execução do subconjunto RQ-003 — 2026-10-27

O subconjunto CORE do RQ-003 está em implementação. As tabelas privadas, hooks Auth, grants, RPCs, operador, fluxo web e convite Edge estão descritos no [registro de execução](../core/ACCESS_READINESS.md#implementação-rq-003--registro-de-execução--2026-10-27). A SPEC completa permanece DRAFT: identidade operacional hospedada, erro de hook/timeout, integração Google com o schema final, estado DISABLED/refresh e alerta de retenção ainda requerem evidência/decisão.

Especificar autenticação, provisionamento, allowlist, estados de conta e administração para o primeiro fluxo de produto.

## Regras fechadas

- Não há cadastro público; métodos desejados são Google OAuth e email/senha ([AUTH-001](../BUSINESS_RULES.md)).
- Identidade persistente e propriedade usam `user_id`, nunca email ([AUTH-002](../BUSINESS_RULES.md)).
- Somente email previamente autorizado por administrador acessa; autorização é aplicada no servidor/Auth/RLS ([ACCESS-001](../BUSINESS_RULES.md)).
- `can_access_app`, `can_use_ai` e `is_system_admin` são capacidades independentes; nenhuma API paga é chamada diretamente pelo browser ([ACCESS-002/004](../BUSINESS_RULES.md)).
- Estados conceituais: ACTIVE, DISABLED, DELETED; desabilitar preserva dados e bloqueia acesso normal. Exclusão pelo usuário deve preferir desabilitação ([ACCOUNT-001–002](../BUSINESS_RULES.md)).
- Administração é persistida e não depende de email hardcoded no frontend ([ACCESS-003](../BUSINESS_RULES.md)).
- Provisionamento segue política híbrida de AUTH-004/005; verificação da allowlist e estado atual é server-side, com falha fechada ([ACCESS-005](../BUSINESS_RULES.md)).
- Primeiro System Admin e recuperação usam procedimento de operador fora do browser, sem elevação por ordem de cadastro ([ACCESS-006](../BUSINESS_RULES.md)).

## Fronteiras de autorização

| Decisão de autorização | Fonte de verdade | Não implica |
| --- | --- | --- |
| Identidade autenticada | identidade verificada pelo Supabase Auth, chave técnica `user_id` | permissão de entrar no app ou acesso a qualquer ficha |
| Acesso ao app | allowlist e estado da conta, verificados em fronteira confiável | membership em ficha, acesso a IA paga ou administração |
| Administração do sistema | autorização persistida e validada server-side | ownership de ficha ou contorno das regras de acesso a ficha |
| Acesso a ficha | membership/link conforme SPEC-006/007 | allowlist global ou permissão administrativa |
| Acesso a IA paga | `can_use_ai` e controles próprios antes de operação server-side | acesso geral ao app ou chamada direta pelo browser |

O cliente pode exibir o resultado dessas verificações para UX, mas não pode ser autoridade para elas. Metadados editáveis de usuário não são uma fonte de autorização. O mecanismo para disponibilizar verificações atuais ao PostgreSQL/Edge será escolhido na SPEC/RQ técnica e precisa impedir uso de claims desatualizadas.

## Estados e transições conceituais

| Estado | Comportamento explicitamente conhecido | Limite ainda aberto |
| --- | --- | --- |
| ACTIVE | Dados da conta permanecem; acesso requer allowlist válida e operações continuam sujeitas às permissões próprias. | Sessões simultâneas, expiração e fluxo de reativação detalhado. |
| DISABLED | Preserva dados e impede uso normal do app, inclusive por sessão já emitida quando a operação protegida for verificada. | Processo de desativação/reativação, efeitos em sessões, ownership e filas offline. |
| DELETED | Estado conceitual de remoção administrativa definitiva. | Retenção, cascata, ownership de fichas e snapshots; DECISION-020. |

Não inferir transição automática entre esses estados a partir de remoção da allowlist, logout, exclusão de ficha ou revogação de link. São conceitos e operações independentes; efeitos de sessão e acesso exigem regra própria.

## Fluxo a especificar

1. Administrador registra autorização para email.
2. Pessoa autentica pelo provedor permitido.
3. Camada confiável valida identidade, allowlist e estado da conta.
4. Só então fornece sessão/autorização de aplicativo.
5. Remoção da allowlist, desativação e revogação de sessões têm resultado definido no servidor.

O fluxo exige autorização validada para cada operação protegida; esconder rotas na UI não basta. O mecanismo Supabase específico é escolha técnica do RQ e precisa cumprir AUTH-004/005 e ACCESS-005.

## Contrato técnico candidato — allowlist e privilégios

Este contrato fecha o limite de segurança para o RQ, sem aprovar schema físico ou SQL nesta fase:

- A allowlist representa autorização prévia por endereço completo de email; não identifica conta, não atribui `user_id` e não concede papel de administrador. O formato físico fica para o RQ de dados.
- A chave de comparação é o email após trim nas bordas e comparação case-insensitive (AUTH-004). Pontos e sufixos `+tag` permanecem significativos. Valor vazio, ausente ou inválido nega a criação. Erro/timeout de consulta também nega a operação.
- O objeto deve ficar fora dos schemas expostos pela Data API. `anon` e `authenticated` não recebem leitura nem escrita direta. O hook de criação recebe apenas o privilégio estritamente necessário para executar a função e consultar a autorização; não recebe escrita na allowlist nem acesso amplo a tabelas de produto.
- A função do hook é executável por `supabase_auth_admin`; EXECUTE é revogado de `PUBLIC`, `anon` e `authenticated`. Se o desenho usar tabela privada, conceder ao papel do hook somente `USAGE` no schema e `SELECT` no objeto de allowlist, com RLS/restrições avaliadas junto dos grants. Nenhum grant é concedido por ser conveniente ao probe: revisar a identidade efetiva e o comportamento de RLS do papel na versão Supabase fixada pelo RQ.
- Administrar entradas exige caminho confiável que confira `is_system_admin` no servidor e permita somente as mutações justificadas pelo RQ. Cliente não recebe DML direto. Ator, histórico/auditoria e retenção da allowlist continuam submetidos a DECISION-013; esta especificação não inventa campos de auditoria.
- O hook é uma barreira de criação, não uma barreira suficiente para contas existentes. Login/refresh e toda operação protegida devem continuar verificando autorização e estado atuais conforme ACCESS-005. Falha de dependência nunca resulta em permissão.

### Verificação de email no OAuth

O payload de exemplo da documentação do hook não mostra os campos de confirmação/verificação. No código GoTrue v2.197.0 (runtime local observado), o callback OAuth mapeia o estado `Verified` do email recebido do provedor para `user_metadata.email_verified` e chama `Before User Created` antes de criar a conta; `email_confirmed_at` é definido depois da criação. Assim, `email_confirmed_at` não serve para decidir o gate de criação. O RQ deve conferir `app_metadata.provider` (valor gerado pelo Auth) e `user_metadata.email_verified` somente dentro do hook pré-criação para o provedor OAuth habilitado; para Google, valor ausente/falso nega a nova conta. Esse campo não pode ser reutilizado em RLS, autorização contínua ou decisões após a criação, pois `user_metadata` é editável. Convites por email continuam fluxo distinto e precisam permanecer permitidos somente pelo caminho administrativo já fechado. Provar em LOCAL que email não verificado é recusado antes de criar usuário/identidade; se o provedor real não permitir emitir esse caso, o evento sintético direto ao hook comprova apenas a regra do hook, não OAuth end-to-end.

O hook Supabase pode rejeitar criação server-side e a documentação mostra EXECUTE para `supabase_auth_admin` com revogação de `PUBLIC`, `anon` e `authenticated`. A fonte do GoTrue confirma o mapeamento acima para a versão observada: [callback OAuth v2.197.0](https://github.com/supabase/auth/blob/v2.197.0/internal/api/external.go), [construção do usuário/hook v2.197.0](https://github.com/supabase/auth/blob/v2.197.0/internal/api/signup.go), [modelo de usuário v2.197.0](https://github.com/supabase/auth/blob/v2.197.0/internal/models/user.go). Revalidar a versão na implementação.

## Estado dos gates de implementação

Atualização de 2026-10-27: Google real negativo e concorrência PKCE com o mutex candidato passaram em fixture descartável. A troca token foi observada após callback Google real e verificou os dois ordenamentos no banco; não prova revogação durante o callback, adoção no schema final nem autorização RLS do JWT Google após revogação. Consulte [a evidência](../sources/google-auth-negative-race-probe-2026-10-27.json). Auditoria semântica, matriz administrativa e contrato público de erro/recuperação do RQ-003 foram aprovados e estão em ACCESS_READINESS/SPEC-006/CORE-AUTH-006. Schema/grants, handlers e credencial operacional concreta são critérios da execução.

- Baseline registrada até 2026-10-26: DECISION-018/019 estão resolvidas; a evidência local era parcial. OAuth e vínculo automático com conta confirmada pré-provisionada passaram em LOCAL com `auth.enable_signup = false`. Hook/allowlist temporário permitiu criar identidade Google autorizada e rejeitou endereço não autorizado. O ensaio OAuth completo com provedor simulado recusou email não verificado/sem verificação antes de criar conta/identidade e incluiu controle positivo PKCE. Reconciliação com conta preexistente não confirmada foi ensaiada: provedor verificado preservou o usuário e removeu credenciais não confirmadas; provedor não verificado foi recusado sem alterar a conta. O hook de criação foi pulado na associação existente, e o gate de token negou sessão fora da allowlist, mas não impediu a associação anterior. Uma barreira transacional antes de INSERT/UPDATE da identidade passou em oito cenários em banco isolado. Cinco casos de concorrência SQL e a captura/replay pelo pg-delta passaram em ambientes descartáveis. Faltam adotar o desenho no schema definitivo, integrar a variante concorrente ao OAuth real, revalidar Auth/Google, testar concorrência da emissão de token/lotes e tratar erros com os grants finais. Não habilitar signup sem controle. Também faltam validação de identidade do operador e project ID, recuperação/revogação administrativa e implementação integrada dos controles de estado/sessão em operações protegidas. Probes isolados indicaram um caminho técnico para a garantia de novas sessões; a falha de permissão do verificador negou a operação, mas indisponibilidade/timeout real ainda não foi ensaiada.
- DECISION-020 — efeito de remoção definitiva da conta sobre fichas, ownership e dados compartilhados.
- DECISION-030 — dados offline locais após revogação de acesso ou remoção de membro.

Limites de APIs pagas/quota (DECISION-012) bloqueiam qualquer integração paga, mas não bloqueiam especificar autenticação básica nem os papéis independentes.

## Opções técnicas para revisar após as decisões

- Fluxo de convite: operação privilegiada `inviteUserByEmail` só em ambiente confiável ou no Dashboard. A documentação do Supabase descreve o convite como ação admin; conta ainda não confirmada é criada e o destinatário conclui o setup. Email já confirmado pode produzir erro no convite, então deve haver caminho explícito de reconciliação.
- Barreira antes da criação: Supabase documenta configuração para permitir/bloquear novos signups e o hook `Before User Created`, que pode rejeitar a criação server-side. A compatibilidade do bloqueio geral com login OAuth e com convites deve ser demonstrada em LOCAL para o fluxo escolhido; não concluir que uma configuração isolada satisfaz a allowlist.
- Identidades: a documentação do Supabase descreve associação automática quando os emails coincidem e estão verificados, além de associação manual com usuário autenticado. Não associar com base em email não verificado nem em aliases de provedor.
- Revogação: revogar refresh tokens não torna inválido imediatamente um JWT já emitido; ele permanece aceito até `exp`. Se a decisão exigir bloqueio imediato, operações/RLS sensíveis precisam verificar sessão e autorização atuais, sem confiar apenas em claims que podem estar desatualizadas.
- Normalização decidida: trim e comparação case-insensitive do endereço completo, sem canonicalização específica de provedor; pontos e sufixos `+tag` permanecem significativos (AUTH-004). Confirmar comportamento em LOCAL antes de concluir implementação.

Referências oficiais consultadas: [Users and invitations](https://supabase.com/docs/guides/auth/users#inviting-users), [Before User Created Hook](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook), [Identity Linking](https://supabase.com/docs/guides/auth/auth-identity-linking), [User sessions](https://supabase.com/docs/guides/auth/sessions).

### Revalidação das referências oficiais — 2026-10-24

- A documentação atual confirma que `inviteUserByEmail` é operação administrativa, restrita a ambiente confiável/Dashboard; email sem usuário cria conta não confirmada, mas email que já pertence a usuário confirmado resulta em erro. O RQ precisa implementar o caminho decidido de login/associação sem duplicar identidade.
- Before User Created pode rejeitar criação de usuário por endpoint HTTP ou função PostgreSQL. A integração com convite, OAuth e configuração de signup continua a exigir demonstração em LOCAL para o fluxo selecionado.
- A vinculação automática de identidades usa email coincidente; a vinculação manual é beta na documentação consultada. Não tratar correspondência textual como prova suficiente; validar o fluxo aprovado em LOCAL.
- Tokens de acesso de sessões revogadas permanecem válidos até o `exp`; por isso operações protegidas verificam autorização atual, conforme ACCESS-005.
- O changelog consultado inclui mudança futura de cifras TLS CBC para APIs HTTP em novembro de 2026 e mudança self-hosted em `/auth/v1`; nenhuma delas altera as decisões de produto. Revalidar documentação e changelog imediatamente antes da implementação.

Fontes consultadas: [Users and invitations](https://supabase.com/docs/guides/auth/users), [Before User Created Hook](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook), [Identity Linking](https://supabase.com/docs/guides/auth/auth-identity-linking), [User sessions](https://supabase.com/docs/guides/auth/sessions), [Auth changelog](https://supabase.com/changelog?tags=auth), [breaking changes](https://supabase.com/changelog?types=breaking-change).

## Evidência parcial de viabilidade local — 2026-10-25

Foi executado um probe descartável, fora do banco do produto, com Supabase CLI 2.122.0 e Auth/GoTrue v2.197.0. Uma função `Before User Created` consultou uma tabela sintética de allowlist em schema privado. O probe confirmou:

- Endereço autorizado com variação de caixa: signup 200; remover `+tag` produziu 403.
- Convite administrativo: autorizado 200; não autorizado 403; a conta convidada permaneceu não confirmada.
- Convite a usuário já confirmado: 422, exigindo caminho de login/associação sem duplicar identidade.
- `auth.email.enable_signup = false`: signup público de email retornou “Email signups are disabled”, enquanto convite administrativo autorizado continuou em 200.
- Falha ao consultar a allowlist retornou 500; não concedeu cadastro. Schema privado não ficou disponível pela Data API.
- Email com espaços externos foi rejeitado com 400 antes do hook. A camada que chama Auth precisa aplicar trim antes da requisição; o hook pode normalizar caixa e comparar o endereço completo sem remover pontos ou `+tag`.

O probe e os dados sintéticos foram removidos. Isso comprova viabilidade parcial do gate híbrido para email/senha e do hook no serviço local; não é implementação do produto nem fecha SPEC-004. Google OAuth foi ensaiado posteriormente após configurar credenciais locais; o resultado está registrado abaixo. Fontes: [Before User Created Hook](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook), [Users and invitations](https://supabase.com/docs/guides/auth/users), [Auth config](https://supabase.com/docs/guides/local-development/cli/config).

Um probe descartável anterior ensaiou o formato one-shot definido em DECISION-019, recusando alvo não confirmado, ator vazio e concessão repetida; seu contexto privilegiado não comprovou a identidade do operador, project ID incorreto ou recuperação. Em 2026-10-26, um segundo probe em projeto Supabase LOCAL separado capturou a identidade Windows do operador que executou a rotina, validou `project_id` antes da conexão e também o comparou dentro da transação. Project ID incorreto e repetição foram recusados sem grant; alvo confirmado recebeu uma única concessão ativa; revogação seguida de recuperação por operador foi concluída; a trilha registrou três eventos. A Data API não recebeu grants para o schema de fixture. O teste foi sintético, sem migration de produto, sem credencial ou projeto hospedado e sem retenção do valor de identidade do operador na evidência. Ele fecha os mecanismos do procedimento em LOCAL, mas não escolhe o schema/auditoria de produto nem prova o procedimento de operação hospedado. [Resultados e limites](../sources/admin-bootstrap-local-probe-2026-10-26.json). O desenho anterior com `SECURITY DEFINER` também permanece experimento descartado, não decisão de implementação.

Um terceiro probe em instância Supabase descartável ensaiou autorização atual em uma operação Data API com JWT já emitido. Uma policy RLS consultou estado sintético da allowlist a cada leitura: com acesso ativo, a linha protegida foi retornada (HTTP 200); após retirar acesso, a mesma sessão recebeu lista vazia (HTTP 200), enquanto `/auth/v1/user` continuou validando o token (HTTP 200). Sem controle no ponto de emissão, login por senha e refresh continuaram retornando HTTP 200; o token renovado ainda recebeu lista vazia da operação protegida.

Um quarto probe, também descartável, configurou o [Custom Access Token Hook](https://supabase.com/docs/guides/auth/auth-hooks/custom-access-token-hook) para consultar a allowlist antes de retornar claims. Login autorizado funcionou (HTTP 200); após retirar autorização, login por senha e refresh falharam no hook (HTTP 500), enquanto o JWT já emitido continuou válido em `/auth/v1/user` e o total de sessões permaneceu uma. Combinado à checagem de estado atual por RLS do terceiro probe, isso ensaia um caminho para negar emissão/renovação e bloquear operações com JWT anterior. Ainda falta avaliar a resposta 500 na integração de produto, testar OAuth/reconciliação e reproduzir o conjunto na configuração/schema final. A falha e o desenho são evidência de viabilidade local, não implementação nem arquitetura aprovada. Os projetos, schemas, sessões e dados sintéticos foram removidos.

Um quinto probe descartável validou uma falha de permissão do verificador durante uma leitura protegida: a operação autorizada retornou HTTP 200 com a linha sintética; depois de revogar o grant `SELECT` que a policy RLS usava para consultar a allowlist, a Data API respondeu HTTP 403 e não retornou linha. Isso é evidência de falha fechada para erro de privilégio; não simula indisponibilidade de rede, queda do Postgres ou timeout. Instância, conta, schema e dados sintéticos foram removidos.

Um sexto probe verificou AUTH-003 em instância local descartável com Mailpit: pedido de recuperação para email existente e inexistente retornou HTTP 200 nos dois casos; só o existente gerou mensagem. O token do link de recuperação foi verificado, a atualização da senha retornou HTTP 200, a senha anterior deixou de autenticar (HTTP 400) e a nova autenticou (HTTP 200). Isso confirma o fluxo básico do provedor e reduz enumeração na resposta do endpoint; não valida página/UX da aplicação, proteção contra abuso nem integração de frontend. Instância, mensagens, contas e dados sintéticos foram removidos. Referências: [Password-based Auth](https://supabase.com/docs/guides/auth/passwords), [verifyOtp](https://supabase.com/docs/reference/javascript/auth-verifyotp).

Um sétimo ensaio usou a configuração Google no worktree `main-integration`, Auth habilitado em Supabase LOCAL e callback temporário PKCE. As credenciais locais estavam presentes; `/auth/v1/settings` listou Google; `/authorize` retornou HTTP 302 para `accounts.google.com` com Client ID e redirect URI Supabase esperados. A primeira tentativa com usuário sem registro local retornou `access_denied` / `Signups not allowed for this instance`, confirmando que `auth.enable_signup = false` bloqueia novas identidades. Em seguida, um usuário sintético confirmado foi pré-provisionado pelo Admin API LOCAL para o email de teste sem expor seu valor. O login Google completou (troca PKCE HTTP 200), a identidade Google ficou vinculada ao mesmo `user_id` pré-provisionado, a sessão foi encerrada localmente e a conta sintética foi removida; a saída do callback confirmou sucesso e uma consulta posterior encontrou zero identidades Google recentes. Isso demonstra viabilidade do provedor e vínculo de identidade com signup fechado, mas não testa criação OAuth autorizada por allowlist nem seus casos negativos. Nenhuma configuração de signup irrestrito foi habilitada; callback e credenciais ficaram fora do Git e nenhum dado de produção foi usado. Referências: [Supabase Auth general configuration](https://supabase.com/docs/guides/auth/general-configuration), [Identity Linking](https://supabase.com/docs/guides/auth/auth-identity-linking).

Um oitavo ensaio em Supabase LOCAL usou uma tabela e função temporárias em schema privado como allowlist e o hook `Before User Created`. Com cadastro global temporariamente habilitado somente junto desse hook, a identidade Google autorizada foi criada pela primeira vez (callback OAuth HTTP 200, email verificado e usuário novo). A sessão, o usuário sintético, o hook e o schema de probe foram removidos. Depois, `auth.enable_signup = false` foi restaurado, o hook temporário foi desativado e Supabase LOCAL reiniciado; Auth e o provedor Google permaneceram configurados. Isso prova o caminho positivo de criação autorizada via hook, mas não os casos negativos via OAuth nem o comportamento com schema/grants finais do produto. Nenhuma configuração foi aplicada a produção e nenhuma credencial foi registrada no repositório.

O ensaio OAuth negativo foi concluído após corrigir dois problemas do harness temporário: remover aspas de serialização dos valores de chave impressos pelo CLI e deixar de validar no callback da aplicação o `state` interno usado pelo Supabase entre Google e Auth. Com tabela de allowlist vazia e hook `Before User Created` ativo, o callback recebeu `access_denied` / `Email is not authorized`; a consulta Admin API confirmou que a conta alvo não foi criada. As contagens posteriores encontraram zero identidades Google, usuários recentes ou sessões. O schema e a função de probe foram removidos, `auth.enable_signup = false` foi restaurado e Auth/Google permanecem configurados somente em LOCAL. Isso valida o caso negativo para email não autorizado com hook temporário; ainda falta reproduzir com schema/grants finais e testar endereço autorizado não confirmado.

### Diagnóstico local do ensaio de email não confirmado — 2026-10-26

Na primeira inspeção, os containers Supabase LOCAL estavam saudáveis e o container Auth usava GoTrue v2.197.0. O CLI 2.23.4 não lia o `config.toml` do worktree `main-integration`; em seguida, o usuário atualizou o CLI para 2.122.0 pelo Scoop. A configuração original não continha hook ativo. O teste temporário descrito abaixo confirmou a chamada real do hook; depois dele, o `config.toml` foi restaurado byte a byte, a stack local reiniciada sem apagar volumes, `auth.enable_signup = false` e `auth.email.enable_signup = false` foram restabelecidos e as variáveis `GOTRUE_HOOK*` desapareceram do container. Nenhuma configuração foi aplicada a produção.

O predicado de verificação foi ensaiado em transação descartável PostgreSQL LOCAL usando função `SECURITY INVOKER`, `search_path` vazio e grants mínimos. `has_schema_privilege`/`has_function_privilege` confirmaram `USAGE` e `EXECUTE` para `supabase_auth_admin`, sem esses privilégios para `authenticated`. Evento sintético com `app_metadata.provider=google` e `user_metadata.email_verified=true` foi aceito; `false` e campo ausente foram negados. A primeira tentativa de executar como `SET ROLE supabase_auth_admin` foi recusada pelo Postgres; a segunda validou a ACL por funções de inspeção e executou o predicado sob `postgres`, não como o papel do Auth. A transação terminou em `ROLLBACK` e consulta posterior confirmou ausência do schema de probe.

Em seguida, um ensaio integrado temporário configurou um hook `Before User Created` fail-closed, com grants para `supabase_auth_admin`, e habilitou signup só na stack LOCAL durante o teste. Uma solicitação de signup sintética enviou `user_metadata.email_verified=true`; o Auth respondeu HTTP 403 com a mensagem do hook, e a consulta encontrou zero usuários persistidos. Isso comprova que o Auth LOCAL invocou a função antes da criação e que um campo forjado pelo cliente não contornou o bloqueio. O hook de teste negava toda criação; portanto, este ensaio não comprova OAuth com email não verificado nem a ramificação `provider=google` do payload real. Após restaurar configuração e reiniciar serviços, o hook e o schema temporários foram removidos; consulta final encontrou zero usuários de probe.

### OAuth completo com provedor controlado — 2026-10-26

Foi executado um simulador HTTP compatível com o adaptador Keycloak do GoTrue v2.197.0 e uma cópia isolada do Auth na rede Docker LOCAL, sem publicar portas. O Auth original e seu `config.toml` não foram editados nem reiniciados neste ensaio. A cópia usou chave JWT sintética própria e somente a conexão do banco LOCAL existente. Um schema privado descartável continha allowlist sintética com RLS e função `SECURITY INVOKER`; o papel real do Auth recebeu somente `USAGE`, `SELECT` com policy própria e `EXECUTE` necessários.

| Caso | Resultado observado |
| --- | --- |
| Email autorizado e `email_verified=true` | Authorization code retornado, troca PKCE HTTP 200, conta confirmada e logout HTTP 204; nenhuma sessão após logout. |
| Email autorizado e `email_verified=false` | Callback retornou `access_denied` com motivo específico do hook; nenhum authorization code, usuário ou identidade. |
| Email autorizado e claim de verificação ausente | Adaptador Keycloak converteu ausência em falso; mesma recusa do hook, sem authorization code, usuário ou identidade. |
| Email fora da allowlist e verificado | Callback retornou `access_denied` por allowlist; nenhum authorization code, usuário ou identidade. |

O simulador recebeu quatro chamadas de autorização, token e userinfo. Isso exercitou o callback OAuth comum e a consulta real da allowlist pelo papel do Auth; não foi uma chamada direta ao predicado nem um hook que negava todos os casos. A conta positiva foi encerrada/removida, os containers e schema temporários foram removidos e a consulta final encontrou zero usuários/objetos de probe. O hash do `config.toml` original permaneceu igual, e o Auth original continuou saudável, com signup global/email desativados e sem hook de teste. [Evidência estruturada](../sources/oauth-unverified-probe-2026-10-26.json).

Limites: o adaptador temporário foi Keycloak com respostas controladas, não uma instalação Keycloak nem Google real. A implementação específica do adaptador Google não recebeu email não verificado neste teste; o caso de usuário local preexistente e não confirmado também não foi exercitado. A evidência fecha a viabilidade do bloqueio de nova identidade não verificada no caminho OAuth comum, preservando os gates de schema final e reconciliação. Fontes da versão: [adaptador Keycloak](https://github.com/supabase/auth/blob/v2.197.0/internal/api/provider/keycloak.go), [callback OAuth](https://github.com/supabase/auth/blob/v2.197.0/internal/api/external.go).

### Reconciliação com conta preexistente não confirmada — 2026-10-26

Cinco contas sintéticas foram criadas pelo Admin API de um Auth isolado GoTrue v2.197.0, com senha aleatória, `email_confirm=false` e metadata editável `email_verified=true`. Todas começaram não confirmadas. O mesmo simulador compatível com Keycloak percorreu OAuth/PKCE; uma allowlist privada com RLS e dois hooks temporários (`Before User Created` e `Custom Access Token`) foram usados. O hook de token inicialmente só devolvia claims, e depois passou a consultar a allowlist atual pelo `user_id` no banco. Nenhuma configuração da stack original foi editada.

| Conta/provedor | Resultado observado | Cobertura |
| --- | --- | --- |
| Conta não confirmada autorizada + provedor verificado | Mesmo `user_id`, uma única conta, email confirmado; identidade `email` não confirmada e senha antiga removidas; PKCE HTTP 200 e logout HTTP 204. | Reconciliação confirmada pelo provedor e proteção da credencial antiga. |
| Conta não confirmada autorizada + provedor não verificado | `access_denied`, sem authorization code/sessão/identidade OAuth; conta original permaneceu não confirmada, com identidade email e senha preservadas. | Metadata `email_verified=true` da conta existente não substituiu a prova do provedor. |
| Conta não confirmada fora da allowlist + provedor verificado, sem gate de token | Identidade foi associada ao mesmo usuário e PKCE emitiu sessão (HTTP 200), apesar da ausência na allowlist. Sessão foi encerrada no probe. | **Falha do desenho baseado só no hook de criação para conta existente.** |
| Mesmo cenário fora da allowlist, com gate de token | Callback retornou authorization code, mas troca PKCE recebeu HTTP 403; nenhuma sessão. Identidade já estava associada, email confirmado e senha antiga removida. | Bloqueia emissão da sessão, mas não impede nem desfaz a associação. |
| Conta autorizada + provedor verificado, com gate de token | PKCE HTTP 200, mesmo usuário, confirmação e limpeza da senha antiga; logout HTTP 204. | Controle positivo demonstra que o gate de token não negava todos os casos. |

Em todos os casos permaneceu exatamente uma conta por email; consultas finais antes da limpeza encontraram zero sessões. Para o provedor não verificado que coincide com conta existente, o [algoritmo de linking v2.197.0](https://github.com/supabase/auth/blob/v2.197.0/internal/models/linking.go) escolhe criação e esvazia `CandidateEmail.Email`; o hook recusou o candidato vazio com `probe_not_allowlisted`. Essa explicação deriva do código da versão, não de confiar na metadata do cliente. Não recuperar o email candidato vazio a partir de `user_metadata.email`.

O [hook externo v2.197.0](https://github.com/supabase/auth/blob/v2.197.0/internal/api/hooks.go) retorna sem chamar `Before User Created` quando a decisão é associar a conta existente. O teste confirma a consequência: **a dupla hook de criação + hook de token ainda não cumpre o trecho de DECISION-018 que exige allowlist antes de criar/associar identidade**. O gate de token impede sessão, mas opera depois da mutação da identidade no callback PKCE. O futuro RQ precisa demonstrar uma barreira anterior à associação; não interpretar a recusa da sessão como aceite integral de AUTH-004/005 ou relaxar a decisão de produto silenciosamente. Naquele ensaio não havia trigger de identidade; a prova posterior em banco separado, descrita abaixo, demonstrou uma alternativa transacional. Sua adoção definitiva depende do fluxo de schema/migration e dos critérios restantes do RQ, sem alterar a política de produto.

Containers, usuários, schemas, estados OAuth e auditoria exclusivos dos usuários sintéticos foram removidos. O hash do `config.toml` original foi preservado e Auth original seguiu saudável. [Evidência estruturada](../sources/oauth-reconciliation-probe-2026-10-26.json). Limites: simulador pelo adaptador Keycloak; o comportamento específico de Google precisa ser revalidado na integração final. A senha antiga removida não foi redefinida automaticamente; UX de recuperação/configuração da senha continua no RQ.

### Barreira transacional antes da associação — prova local em 2026-10-26

Uma alternativa candidata foi ensaiada em **banco PostgreSQL 17.11 separado e descartável**, sem copiar dados da aplicação nem instalar trigger nas tabelas Auth originais. GoTrue v2.197.0 inicializou o schema Auth desse banco por suas próprias migrations. O simulador OAuth compatível com Keycloak e o Auth isolado não publicaram portas. A função de autorização ficou em schema privado próprio, com `SECURITY INVOKER`, `search_path` vazio e acesso mínimo do papel Auth à allowlist protegida por RLS.

O trigger candidato foi `BEFORE INSERT OR UPDATE ON auth.identities`, limitado ao provedor do simulador. Ele exigia email completo normalizado autorizado e `NEW.identity_data.email_verified` igual ao booleano JSON `true`; falha de consulta também abortava a operação. `identity_data` vinha do adaptador do provedor no Auth, não de `user_metadata` editável. O trigger foi instalado pelo dono das tabelas no banco descartável; o procedimento com o papel real de migrations ainda precisa ser validado no RQ. Os hooks de criação e token continuaram presentes, com responsabilidades próprias.

| Cenário | Resultado observado |
| --- | --- |
| Controle sem trigger, conta existente fora da allowlist | Reproduziu a lacuna: identidade associada e conta confirmada; somente a troca PKCE foi negada pelo hook de token (HTTP 403). |
| Trigger ativo, conta não confirmada fora da allowlist | Callback recusado antes de retornar código; mesma conta, confirmação, metadata e identidade email originais; senha não foi removida. |
| Trigger ativo, conta já confirmada fora da allowlist | Mesma recusa antes do código, mantendo confirmação, metadata, identidade email e credencial anteriores. |
| Conta autorizada, trigger ativo | PKCE HTTP 200, mesmo usuário, confirmação e associação esperadas; logout HTTP 204. |
| Grant SELECT da allowlist revogado | Erro de privilégio abortou a associação; conta e identidade anteriores permaneceram; nenhum código/sessão. |
| Grant restaurado e conta autorizada | Novo controle positivo completou PKCE e logout. |
| Identidade já vinculada enquanto autorizada | PKCE e logout completaram normalmente. |
| Allowlist retirada antes do próximo login dessa identidade | Trigger de UPDATE recusou a atualização; metadata e identidade anteriores permaneceram iguais; nenhum código/sessão. |

Os sete usuários dos oito cenários permaneceram únicos. Ao fim havia zero sessões. Nos casos negados, o snapshot do Admin API (confirmação, metadata e identidades) não mudou, e a consulta ao banco confirmou que as senhas das contas email recusadas não foram removidas. O Auth registrou as exceções esperadas de autorização e permissão; no callback a apresentação foi redirect HTTP 302 com `error=server_error`, sem authorization code. Portanto, a barreira tem viabilidade para negar a gravação antes da associação, mas o RQ precisa definir tratamento de UX para esse erro genérico e diagnóstico operacional restrito.

O [changelog oficial de restrições do schema gerenciado](https://supabase.com/changelog/34270-restricting-access-on-auth-storage-and-realtime-schemas-on-april-21-2025) permite triggers em `auth.identities`, mantendo funções próprias fora de `auth`. A [documentação de usuários](https://supabase.com/docs/guides/auth/managing-user-data) alerta que objetos gerenciados podem mudar e falhas de trigger podem bloquear autenticação. Assim, esta é uma **opção técnica candidata comprovada localmente**, não schema de produto aprovado ou alteração já implantada. Antes da adoção: representar função/trigger no fluxo declarativo pg-delta; revisar migration gerada, grants e reset; testar compatibilidade da versão de Auth e do adaptador Google; provar ordenação sob revogação concorrente; integrar estado de conta e erros. A revogação deste probe foi confirmada antes do próximo callback, não simultânea a ele.

Banco, containers, contas, tokens, estados OAuth e auditoria do ensaio foram removidos ao excluir o banco descartável. Comparações confirmaram que o `config.toml`, os triggers de `auth.identities` no banco original e a configuração dos papéis do cluster permaneceram iguais. O Auth original continuou saudável. [Evidência estruturada dos oito cenários](../sources/oauth-prelink-guard-probe-2026-10-26.json).

### Concorrência de revogação e ensaio declarativo — 2026-10-26

O predicado anterior foi exercitado em PostgreSQL 17.11 com conexões `psql` concorrentes e uma tabela de identidades de fixture, em banco separado descartável. Este ensaio é de transações SQL, não de callbacks HTTP simultâneos. O controle sem mutex reproduziu uma corrida: depois de validar a allowlist, a transação de associação ficou aberta; a revogação confirmou e só então a associação também confirmou. Uma consulta simples no trigger, isoladamente, não garante a ordenação exigida.

A variante candidata usou `pg_advisory_xact_lock` por email completo normalizado, adquirido tanto pelo trigger de identidade quanto por trigger de INSERT/UPDATE/DELETE da allowlist. O hash serviu apenas como chave do mutex; a autorização continuou comparando o email completo. A função `VOLATILE` consultou a allowlist depois de obter o lock sob READ COMMITTED. Para mudança de chave, o helper ordenava as chaves dos emails antigo/novo antes de obtê-las; esse caminho não recebeu teste concorrente de lote neste ensaio. Não foi necessário conceder escrita na allowlist ao papel Auth nem usar `SECURITY DEFINER`.

| Cenário SQL | Resultado observado |
| --- | --- |
| Sem mutex | Revogação confirmou antes da associação, que ainda assim confirmou; corrida reproduzida. |
| Associação obteve mutex primeiro | Revogação aguardou lock observado em `pg_stat_activity`; associação confirmou antes da revogação. Nova associação após a revogação foi negada. Variação de caixa/espaço usou o mesmo mutex. |
| Revogação obteve mutex primeiro | Associação aguardou; depois da confirmação da revogação, releu a autorização e foi negada, sem identidade criada. |
| Espera excedeu `lock_timeout` local de 200ms | Operação foi negada sem identidade criada; 200ms é parâmetro do teste, não timeout decidido para o produto. |
| Emails distintos | Revogação do segundo email concluiu enquanto a transação do primeiro seguia aberta. |

Todos os caminhos normais de administração da allowlist precisam participar do mesmo protocolo. A variante usa trigger na tabela para abranger DML, mas não cobre `TRUNCATE`, desativação de triggers ou bypass por operador privilegiado; esses poderes não devem integrar grants de administração do aplicativo.

O código do GoTrue v2.197.0 mostra que `IssueRefreshToken` abre uma transação, insere a linha de sessão e chama `GenerateAccessToken` antes do commit. Esta chama o Custom Access Token Hook passando a mesma conexão transacional (`tx`). A ordem foi exercitada por HTTP no grant de senha e no fluxo OAuth/PKCE com o hook PostgreSQL real em banco isolado. Em ambos, quando a revogação obteve o mutex primeiro, o hook esperou, releu a allowlist após o commit e negou a emissão (HTTP 500, sem sessão); quando a emissão obteve o mutex primeiro, a revogação esperou o commit, e a sessão foi emitida (HTTP 200) antes da remoção da allowlist. O ensaio OAuth usou fixture Keycloak compatível, não Google. O caso de emissão primeiro deixa uma sessão previamente emitida, portanto não substitui a checagem de estado/autorizações atuais exigida por ACCESS-005. Um atraso artificial de quatro segundos no ensaio de senha excedeu o timeout local e falhou fechado sem sessão; os casos positivos usaram pausa de um segundo para concluir dentro do timeout. Nenhum valor de timeout de produto foi escolhido. [Evidência HTTP do grant de senha](../sources/oauth-token-issuance-race-probe-2026-10-26.json) e [OAuth/PKCE concorrente](../sources/oauth-pkce-revocation-race-probe-2026-10-26.json). Permanecem gates do RQ: compatibilidade do adaptador Google, refresh, outras isolações, escrita em lote, deadlocks, mapeamento de erro/UX, schema/grants finais e garantias completas de ACCESS-005. Referências: [advisory locks](https://www.postgresql.org/docs/17/explicit-locking.html#ADVISORY-LOCKS), [snapshots de funções VOLATILE](https://www.postgresql.org/docs/17/xfunc-volatility.html).

Em projeto temporário sem vínculo remoto, o Supabase CLI 2.122.0 com pg-delta executou `db schema declarative sync --no-apply --strict-coverage`. O estado desejado continha a função privada, allowlist/RLS/grants, o trigger dessa tabela e o trigger de INSERT/UPDATE em `auth.identities` para o provedor Google, sem redefinir a tabela gerenciada. Uma migration foi gerada e revisada: ambos os triggers, mutex e permissões presentes; nenhum CREATE/ALTER/DROP de tabela Auth ou `SECURITY DEFINER`. O segundo sync reaplicou essa migration no ambiente shadow e retornou `No schema changes found`, sem gerar outra migration. Isso demonstra captura e replay declarativos do desenho de teste; não aplica ou aprova schema de produto. O [fluxo oficial](https://supabase.com/docs/guides/local-development/declarative-database-schemas) inclui customizações de triggers gerenciados quando a função fica fora dos schemas gerenciados.

O banco e as conexões concorrentes foram removidos. O projeto shadow não deixou containers ou volumes; sua rede vazia foi removida. Consultas confirmaram ausência do schema/trigger de teste no banco original e Auth original saudável. [Evidência com resultados, fonte declarativa e SQL gerado](../sources/oauth-prelink-concurrency-migration-probe-2026-10-26.json). A fonte SQL preservada nesse JSON é evidência descartável, não fonte de verdade de `supabase/schemas/` ou migration final autorizada.

### RLS com JWT válido após revogação — 2026-10-26

Um JWT real, assinado por GoTrue v2.197.0 em Auth/banco descartáveis, foi usado para consultar uma linha de fixture com PostgreSQL RLS sob o papel `authenticated`. Com estado `ACTIVE` e email na allowlist, a linha ficou visível. O mesmo JWT ainda não expirado retornou zero linhas após mudar o estado para `DISABLED`; ao restaurar `ACTIVE` e revogar a allowlist, o mesmo token também retornou zero. A sessão Auth continuou presente, distinguindo validade criptográfica do JWT da autorização atual.

Este foi um teste SQL/RLS direto, não uma requisição PostgREST/Data API; tabelas, grants e policy eram fixtures, não schema final. O RQ precisa cobrir políticas equivalentes em cada operação de produto e fronteiras RPC/Edge, com privilégios finais e casos negativos. [Resultados e limites](../sources/access-current-state-rls-probe-2026-10-26.json).

### Matriz de cobertura das fronteiras — auditoria das evidências de 2026-10-26

| Fronteira/caso | Evidência disponível | Cobertura que ainda falta no RQ |
| --- | --- | --- |
| Signup OAuth novo | Google positivo em LOCAL em ensaio anterior; criação/negação por hook e allowlist com fixture; revisão estática do adaptador Google v2.197.0. | Negação de callback real para identidade Google não autorizada; adoção no schema/grants finais. |
| Associação a conta existente | Google real verificado foi vinculado a usuário confirmado pré-provisionado sob trigger candidato em fixture descartável. | Negação OAuth real fora da allowlist e concorrência/revogação pelo adaptador Google; schema final. |
| Emissão e renovação de sessão | Corrida de revogação testada via HTTP no grant de senha e OAuth/PKCE sintético. Em fixture nova, Custom Access Token Hook rejeitou login/refresh após revogação ou DISABLED (HTTP 500). Controle positivo Google com a barreira candidata também passou. | Concorrência pelo adaptador Google, erro operacional com contrato de produto e schema final. |
| Operação protegida com JWT antigo | PostgreSQL RLS direto e HTTP PostgREST fixture cobriram SELECT/INSERT/UPDATE/DELETE. RPC invoker e Edge que encaminha JWT também retornaram zero dados após DISABLED/revogação. | Schema/grants/policies e handlers finais; testar o comportamento de cada RPC/Edge de produto, inclusive caminhos privilegiados. |
| Grants e acesso anônimo | ACL de fixture mostrou função do hook executável por `supabase_auth_admin`, não por anon/authenticated; tabela privada sem leitura anon; após `REVOKE ALL`, tabela pública não permite SELECT/INSERT anon. RPC/Edge anônimos retornaram 401. | Revalidar ACLs geradas e defaults no schema/migration final, inclusive sequência, funções, views e objetos futuros. |
| Falha/timeout | Hook de token falhou fechado após timeout artificial local; trigger de identidade falhou fechado nos cenários de privilégio negado. | Erros/timeout por caminho e dependência, estabilidade sob retry e deadlock, logs sem segredo e resposta/UX definidos. |

Os itens da coluna final são critérios técnicos para fechar o RQ de acesso, não decisões para ampliar o escopo do produto. RLS não governa diretamente RPC nem Edge: cada fronteira deve demonstrar sua própria autorização atual e privilégio mínimo.

O probe HTTP integrado usou um projeto Supabase inteiramente descartável com portas diferentes, tabela privada de estado, Custom Access Token Hook, tabela pública de documentos sintéticos, RPC `SECURITY INVOKER` e Edge Function de passagem para a Data API. ACTIVE/allowlisted permitiu CRUD, RPC e Edge; revogar allowlist ou marcar DISABLED bloqueou leitura/escrita, RPC, Edge, login e refresh com o mesmo token ainda válido. Escritas negadas deixaram o registro intacto. A criação da tabela pública inicialmente herdou INSERT para `anon` pelos privilégios padrão da instância local; a fixture foi corrigida com revogação explícita e recriada, e a verificação final confirmou anon sem SELECT/INSERT. Isto é evidência do mecanismo e do cuidado com defaults, não schema final. [Resultados e limites](../sources/access-http-boundaries-probe-2026-10-26.json).

### Compatibilidade do adaptador Google — revisão estática 2026-10-26

Na versão GoTrue v2.197.0, o adaptador Google aceita `verified_email` e `email_verified` como booleanos e trata ambos como o mesmo indicador de verificação. Quando há `id_token`, o adaptador usa `ParseIDToken`; no caminho de compatibilidade sem ID token, chama UserInfo e transfere o indicador para o email primário. O callback OAuth comum copia `Email.Verified` para `user_metadata.email_verified` antes do hook `Before User Created`, e converte os metadados em `identity_data` ao criar ou associar identidade. Isso alinha a chave consultada pelo predicado candidato com o fluxo de dados observado no código GoTrue.

Esta revisão estática descreve fontes versionadas em 2026-10-26. Depois, em 2026-10-27, o callback negativo e os dois ordenamentos da troca PKCE foram comprovados usando código emitido após callback Google real; veja [a nova evidência](../sources/google-auth-negative-race-probe-2026-10-27.json). A corrida foi entre token exchange e revogação, não enquanto o adaptador estava em contato com o provedor. Schema final e operação protegida por RLS com esse JWT seguem pendentes.

### OAuth Google real com barreira candidata — 2026-10-26

Em projeto Supabase LOCAL descartável, o usuário concluiu manualmente OAuth com Google usando identidade autorizada e usuário Auth sintético confirmado pré-provisionado. A identidade verificada foi vinculada ao mesmo `user_id`; o callback concluiu e, após signout, não havia sessão ativa. Uma tentativa sintética de inserir identidade não autorizada foi negada pela trigger antes de persistir. A prova cobre o caminho positivo real do adaptador e a barreira candidata no banco isolado, mas não um callback OAuth negativo com outra conta Google nem revogação concorrente durante o callback. A primeira tentativa do harness usou linha Auth criada por SQL bruto e falhou devido a campos gerenciados inválidos; a linha sintética foi removida e recriada pela Admin API local antes do sucesso. Todos os usuários, identidades, sessões, objetos e volumes da fixture foram removidos. A stack local original foi reiniciada. [Resultados e limites](../sources/google-auth-prelink-integrated-probe-2026-10-26.json).

## Cenários de aceite futuros

- Email não autorizado: nenhuma sessão de aplicativo nem acesso a dados.
- Email autorizado ainda não confirmado não se torna identidade de propriedade por mera correspondência de texto.
- Login Google/email que tenta reconciliar conta preexistente só associa identidades segundo AUTH-004/005 e com prova de verificação adequada.
- Remover allowlist bloqueia novas autorizações; para operações protegidas com token já emitido, o comportamento corresponde à garantia de revogação explicitamente escolhida.
- Conta DISABLED não executa operações protegidas mesmo com sessão anterior.
- Conta ACTIVE autorizada obtém acesso segundo permissões persistidas.
- Admin é reconhecido por dado persistido confiável; mudar texto/email no cliente não concede privilégio.
- Recuperação de senha usa fluxo seguro do provedor (AUTH-003).
- Identidade/owner persiste por `user_id`, inclusive após alteração do email.
- Falha, timeout ou indisponibilidade da verificação de autorização não concede acesso por padrão; erro operacional não equivale a autorização.

## Entradas e saídas

Entradas: AUTH-001–005, ACCESS-001–006, ACCOUNT-001–002, SEC-001–009; DECISION-020/030 (somente se entrarem no escopo); ADR-004/013. Saída: fluxos, estados, revogação, modelo de ameaça e casos negativos para RLS/integração. DECISION-018/019 foram resolvidas em 2026-10-24; validar tecnicamente todas as condições em Supabase LOCAL antes de concluir a SPEC.

## Critério de conclusão

Política 018/019 implementada como procedimento reproduzível e demonstrada em LOCAL para OAuth e email/senha; identidade e autorização não dependem do browser; revogação/estado demonstrados em operações protegidas; casos positivos, negativos e falha fechada rastreados a testes. DECISION-020/030 só precisam ser encerradas se exclusão definitiva de conta ou dados offline forem incluídos. Nenhuma conta real de produção em testes. Revalidar documentação oficial do Supabase antes da implementação.
