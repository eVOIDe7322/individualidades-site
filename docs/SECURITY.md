# Segurança

Scope: CROSS-CUTTING. Auth, allowlist, estado, sessões, administração e autorização geral são CORE; validação interna de dados RPG complementa a camada central. Integridade entre sistema de ficha/template/conteúdo é obrigatória, inclusive em consultas, snapshots e comandos offline. Livro não define mecanismos de segurança da plataforma.

Fonte: Produto §35 para SEC-001–009. Demais controles são diretrizes técnicas propostas para SPEC-014; não ampliam permissões administrativas de produto.

| ID | Regra mínima aceita |
| --- | --- |
| SEC-001 | Autorização nunca depende somente do frontend. |
| SEC-002 | Dados privados devem utilizar RLS. |
| SEC-003 | owner_id deve ser validado no banco; nas fichas, validar relação de membros em vez de owner único. |
| SEC-004 | Senhas nunca são armazenadas em plaintext. |
| SEC-005 | Tokens persistentes devem ser revogáveis. |
| SEC-006 | Service Role Key nunca chega ao browser. |
| SEC-007 | Biblioteca privada não pode ser retornada a outro usuário sem regra explícita. |
| SEC-008 | APIs pagas nunca são chamadas diretamente pelo cliente. |
| SEC-009 | Operações privilegiadas passam por validação server-side. |

## Controles propostos

| ID | Controle | Verificação futura |
| --- | --- | --- |
| SEC-010 | Conta ACTIVE + allowlist válida conferidas em operações protegidas, inclusive com sessão anterior à revogação. | Conta desabilitada com JWT ainda válido não lê/escreve |
| SEC-011 | user_metadata editável não decide autorização; claims antigas não sustentam sozinhas revogação imediata. | Tentativa de autoelevação e token antigo |
| SEC-012 | RLS e grants explícitos em tabelas expostas; UPDATE valida linha antiga e nova. | IDOR, troca de dono, INSERT forjado, SELECT necessário |
| SEC-013 | Privilégio mínimo em RPC/views/functions; revisar search_path, EXECUTE, SECURITY DEFINER e acesso por anon. | Invocação direta e auditoria de privilégios |
| SEC-014 | Logs não contêm senhas, secrets ou tokens de sessão de links. | Revisão de erros, logs e telemetry |
| SEC-015 | Filas/cache locais separados por identidade; revogação impede sincronização não autorizada. | Troca de conta/offline/replay |
| SEC-016 | Exclusão e operações compostas são autorizadas novamente no servidor e auditadas atomicamente. | Nome forjado, caller sem papel, retry |
| SEC-017 | Quotas/rate limit e contabilidade de chamadas pagas ocorrem antes do provedor. | Sem permissão/quota não chama API externa |
| SEC-018 | Migrations/seeds/testes usam LOCAL; não resetar produção. | Guardas de ambiente e CI sem secrets produtivos |
| SEC-019 | Tokens de link com escopo/expiração/revogação e proteção contra tentativa de senha. | Revogado/expirado/senha errada falham |
| SEC-020 | Texto livre não vira HTML executável ou comando de regra; renderização segura. | Conteúdo hostil e XSS |

SEC-010–020 são controles técnicos propostos para especificação/teste, não permissões adicionais de produto. Aplicar conforme risco e escopo do RQ, sem omitir os requisitos aceitos SEC-001–009.

## Auth e allowlist

Before User Created Hook é candidato para barrar criação não autorizada; não basta para bloquear conta existente. O probe OAuth de reconciliação em [SPEC-004](spec/SPEC-004.md#reconciliação-com-conta-preexistente-não-confirmada--2026-10-26) demonstrou que associação a conta existente pula esse hook. Custom Access Token Hook pode negar a sessão no PKCE (HTTP 403 no probe), mas a identidade já foi associada no callback. Uma [barreira transacional candidata](spec/SPEC-004.md#barreira-transacional-antes-da-associação--prova-local-em-2026-10-26) com trigger antes de INSERT/UPDATE em `auth.identities` negou essa gravação em banco descartável separado, preservando a conta anterior inclusive em erro de privilégio. A função ficou em schema privado próprio, com invoker/grants mínimos; nenhum trigger foi instalado no banco Auth original. A disputa HTTP entre emissão e revogação foi exercitada com o hook PostgreSQL e mutex compartilhado tanto no grant de senha quanto no fluxo OAuth/PKCE com fixture Keycloak compatível: revogação primeiro negou sem sessão; emissão primeiro foi confirmada antes da revogação. O cenário excedendo o timeout local falhou fechado; UX/mapeamento do HTTP 500 e timeout de produto não foram decididos. Adoção exige fluxo declarativo/migration, compatibilidade específica Google e Auth gerenciado. Operações Data API, RPC e Edge devem respeitar allowlist e estado atual sem confiar só em claim desatualizada. Fluxo de email/senha, vínculo OAuth e normalização de email precisam de SPEC-004. [Evidência concorrente senha](sources/oauth-token-issuance-race-probe-2026-10-26.json) e [OAuth/PKCE](sources/oauth-pkce-revocation-race-probe-2026-10-26.json).
Não habilitar cadastro público para simplificar bootstrap. RQ-003 implementa provisionamento por allowlist, estado atual e operator-only bootstrap local. O procedimento hospedado e a identidade operacional individual continuam pendentes; não executar operação de produção com o papel compartilhado `postgres`.

A [variante concorrente da barreira](spec/SPEC-004.md#concorrência-de-revogação-e-ensaio-declarativo--2026-10-26) demonstrou, sob READ COMMITTED, mutex por email tanto na identidade quanto nas alterações da allowlist. Associação/revogação respeitaram a ordem de confirmação, e timeout negou a operação. A consulta após o lock deve usar snapshot atual (`VOLATILE` no probe). Todos os escritores normais precisam obedecer ao protocolo; captura e replay dos triggers por pg-delta também passaram em projeto shadow descartável. Emissão/revogação via senha e OAuth/PKCE também passou em fixture descartável; compatibilidade Google, operações em lote e validação de implantação final continuam pendentes. A prova não amplia grants de escrita do Auth nem autoriza alteração do schema de produto nesta fase.

Supabase Auth usa access tokens JWT curtos e refresh tokens. Revogar refresh token impede renovação futura, mas token já emitido pode continuar válido até expirar; verificar sessão atual em operações sensíveis se uma janela de acesso residual não for aceitável. Não usar user_metadata para papéis; conferir origem e atualidade de claims. As referências consultadas e opções estão em [SPEC-014](spec/SPEC-014.md), [SPEC-004](spec/SPEC-004.md) e [SOURCES](SOURCES.md).

Em fixture isolada, RLS negou uma linha protegida ao mesmo JWT ainda válido após mudança do estado para DISABLED ou remoção da allowlist; sessão e token continuavam existentes. O probe executou SQL diretamente como papel `authenticated`, sem PostgREST, e não altera a necessidade de policies equivalentes no schema final de produto. [Evidência](sources/access-current-state-rls-probe-2026-10-26.json).

O probe seguinte ampliou a evidência em instância descartável: PostgREST executou SELECT/INSERT/UPDATE/DELETE, RPC `SECURITY INVOKER` e uma Edge Function encaminhando o JWT à Data API. Revogação e DISABLED bloquearam todas essas operações com token ainda válido; login e refresh falharam fechados. A prova usa fixtures e não cobre handlers privilegiados nem objetos finais. [Evidência HTTP](sources/access-http-boundaries-probe-2026-10-26.json). RLS não impõe diretamente autorização a uma RPC que bypassa a policy nem a uma Edge Function que use service role; esses caminhos requerem controles próprios.

Data API exige revisão conjunta de grants e RLS: grants limitam acesso a objetos/operações; RLS limita linhas. RLS não cobre diretamente funções RPC; views, `SECURITY DEFINER`, `EXECUTE`, `search_path` e privilégios default precisam de auditoria própria. Exposição de schema é parte da superfície de ataque; novos objetos não devem herdar grants permissivos sem revisão. Validar estes detalhes contra a versão/configuração do Supabase usada pelo RQ; não copiar exemplos SQL desta documentação para produção.

## Evidência técnica de bootstrap

RQ-002 validou os wrappers db:reset/db:types: project_id conhecido, ausência de vínculo remoto e URL loopback na porta local, sempre --local. Esses controles foram preservados no RQ-004; não foram executados novos resets ou SQL. Configuração versionada desabilita Auth, mas containers retomados podem conservar configuração de probes anteriores; arquivo não prova configuração efetiva.

RQ-004 mantém scan de bundle sem source maps e sem marcadores de chaves administrativas/pagas. A prova Edge monta fontes de teste e dependências somente para leitura, com --network=none, sem portas publicadas, secrets ou acesso a dados. Não substitui segurança de endpoint, Auth ou RLS de produto.

## Limites e ameaça

Principais riscos: IDOR entre fichas, leitura da biblioteca alheia via snapshot/JOIN, owner removido indevidamente, link permanente após revogação, replay offline, sobrescrita concorrente e secrets em VITE_*. A matriz PERMISSIONS e testes negativos são pré-condição para RLS.
Dados já baixados para o dispositivo não podem ser apagados remotamente por garantia; proteção local, expiração/limpeza e comportamento com storage indisponível ficam em DECISION-030/038. Remoção definitiva de conta com fichas de múltiplos owners, backups e retenção legal exigem política; não apagar cascatas por inferência.

## Controles implementados em RQ-003 — limite local

O schema atual `app_private` usa RLS forçado e grants mínimos para hooks Auth; o schema não é exposto à Data API. Auth permite criação global para suportar OAuth; email/password permanece habilitado para login e convite, SMS fica desativado. Hooks/guards restringem novas contas à allowlist; Google exige identidade verificada. A aplicação não expõe fluxo de cadastro. O Auth consulta allowlist/estado nos hooks de criação e token. RPCs consultam autorização atual. A Edge Function de convite autentica caller, valida o papel System Admin persistido e mantém a service key no servidor. `supabase/tests/access.test.sql` verifica grants/default privileges, RLS CRUD, revogação com JWT antigo, DISABLED e auditoria. O login OAuth local foi confirmado pelo usuário. A repetição da integração Auth ainda falha com HTTP 502 no endpoint Edge de convite; veja [ACCESS_READINESS](core/ACCESS_READINESS.md#implementação-rq-003--registro-de-execução--2026-10-27).

## Publicação de habilidades oficiais — RQ-008

RPCs novas exigem current_user_is_system_admin vigente, com allowlist/conta ativas e papel persistido. Funções privadas são owned por sheet_api (NOLOGIN/NOBYPASSRLS), com search_path vazio; wrappers públicos são invoker e negam anon/service_role. UPDATE é concedido só nas colunas definition/version/updated_at de conteúdo; policy exige origem oficial e System Admin. O endpoint limita tipos a basic_ability/ability e sistema Individualidades. Recibos/auditoria forçam RLS, sem UPDATE/DELETE pelo runtime. Edição de conteúdo privado e acesso implícito a Sheet são negados.
