# Roadmap de alto nível

## Estado atual em `main` — 2026-11-02

`main` contém os recortes locais RQ-003 a RQ-024. Consulte o [índice de RQs](rq/README.md) para o estado e as evidências de cada recorte; integração local não representa validação hospedada ou deploy. RQ-014 a RQ-022 foram integrados no commit `82cb3a9`, RQ-023 em seguida e RQ-024 no commit `7a4d654`.

**RQ-025 está em REVIEW isolado** na branch `rq/025-template-authoring`: autoria tipada do conteúdo inicial de Individualidades, revisão restaurável, prévia e integração com a criação de Sheet. O Core conserva identidade, autor, grants e ciclo de versão; a aplicação continua local e não altera produção. Editor e jornada integrada passaram em fixture; comparação visual ao vivo permanece pendente da conexão MCP.

**RQ-024 integrado localmente em `main` (`7a4d654`), permanece em REVIEW:** gestão autoral de acesso e versões de Template, conforme [SPEC-008](spec/SPEC-008.md) e [RQ-024](rq/RQ-024-template-access-versioning.md). A fixture LOCAL descartável passou em 206 asserções pgTAP, E2E focado, typecheck, lint, build, fronteiras, documentação e Security Advisor; veja [evidência](sources/rq024-template-management-validation.json). A bateria Chromium ampla teve cinco falhas em jornadas de outros RQs, registradas no RQ-024. DECISION-062/068–073, envelope de auditoria e aceite visual desktop 1440×960 estão fechados. Este recorte copia payloads sem edição; editores serão RQs próprios por sistema. Compartilhamento por link foi removido do escopo atual por DECISION-017; serviço hospedado segue os gates de [ACCESS_READINESS](core/ACCESS_READINESS.md).

Candidatos, **não RQs funcionais fechados**. Nenhum número reserva sequência equivalente aos RQs externos do Penpot. Cada entrega será vertical e menor conforme SPEC; não dividir artificialmente frontend/backend.

| Épico | Capacidade provável | Gates e saídas esperadas |
| --- | --- | --- |
| EPIC-BOOTSTRAP | [RQ-002 técnico concluído](rq/RQ-002-technical-bootstrap.md), integrado em `main` (`9b83dcc`) | Bootstrap disponível sem UI final; CI reproduzido em Windows |
| EPIC-ACCESS | Login restrito, allowlist, estado e bootstrap administrativo; RQ depende da conclusão técnica de SPEC-004 | Recorte inicial candidato: criar/entrar em conta autorizada, validar allowlist e estado no servidor, procedimento controlado para primeiro admin e recuperação. Não incluir gestão de fichas/membros, exclusão definitiva da conta, compartilhamento ou fila offline sem ampliar o escopo e fechar seus gates. DECISION-018/019 foram fechadas em 2026-10-24. Probes descartáveis em LOCAL cobriram parte do fluxo email/senha e a semântica one-shot de bootstrap. Google OAuth, vínculo pré-provisionado, criação autorizada e rejeição de endereço não autorizado passaram com hook/allowlist temporários. Um hook fail-closed temporário também foi invocado pelo Auth LOCAL: signup sintético com `email_verified=true` forjado recebeu HTTP 403 e não criou usuário; o predicado separado aceitou Google verificado e rejeitou falso/ausente. OAuth completo com simulador do provedor passou: controle positivo com PKCE e recusa de email não verificado, verificação ausente ou endereço fora da allowlist. Reconciliação preservou a conta e removeu senha não confirmada quando o provedor verificou o email; provedor não verificado deixou a conta intacta. Porém, conta existente fora da allowlist pulou o hook de criação. Gate de token negou sessão, mas não a associação anterior; trigger candidato antes de INSERT/UPDATE passou em oito cenários em banco isolado, incluindo falha fechada e identidade revogada. Concorrência SQL por email, timeout e captura/replay pelo pg-delta também passaram em projeto descartável. A mecânica do primeiro admin agora passou em LOCAL descartável, incluindo project ID incorreto, concessão única, revogação, recuperação e auditoria. Faltam adoção no schema definitivo, compatibilidade Google real com a barreira/mutex, UX de erro e validação final; emissão/revogação concorrente foi demonstrada via senha e OAuth/PKCE com fixture Keycloak compatível. RLS fixture confirmou que JWT ainda válido perde acesso após DISABLED ou revogação; permanecem integração das policies no schema final e aprovação visual. Evidências e limites estão em [SPEC-004](spec/SPEC-004.md). Criar RQ vertical após os gates técnicos e o recorte pertinente de SPEC-004/006 serem demonstrados. DECISION-020 só bloqueia se exclusão definitiva entrar; DECISION-030 só bloqueia se o RQ alterar comportamento offline. |

## Gate histórico de prontidão do RQ-005 — 2026-10-28

O próximo recorte é CROSS-CUTTING: criar Sheet a partir de Template oficial. Consulte [SHEET_CREATION_READINESS](core/SHEET_CREATION_READINESS.md) e [RQ-005](rq/RQ-005-create-sheet-from-template.md). DECISION-036/057/061 e a aprovação visual atual estão resolvidas. Gates restantes para READY: recorte do catálogo e criação em SPEC-006/008; estado inicial tipado e proveniência em SPEC-011/015; transação, idempotência e casos negativos em SPEC-016; handoff visual/aplicabilidade de acessibilidade em SPEC-017. Não criar schema nem implementar enquanto o RQ estiver DRAFT.

Estado consolidado posterior: [prontidão de acesso](core/ACCESS_READINESS.md). Auditoria administrativa do recorte tem decisão de 90 dias e leitor operador autorizado (CORE-AUDIT-001); detalhe técnico e demais auditorias continuam pendentes. Penpot tem seis estados Auth adicionais aprovados somente para desktop 1440×960 (PENPOT-195); estados base e cobertura visual restante seguem pendentes. Os ensaios Google negativo/concorrente continuam sem conclusão.

EPIC-ACCESS é uma capacidade candidata, não autorização para escolher uma das opções em aberto. Antes de criar o RQ, registrar evidência de cada item aplicável:

| Gate | Evidência de prontidão | Bloqueia o recorte inicial? |
| --- | --- | --- |
| Provisionamento e identidade (DECISION-018) | Política híbrida definida em AUTH-004/005 e ACCESS-005. Parcial em LOCAL: caixa, `+tag`, convite e signup restrito. Google OAuth, vínculo com usuário confirmado pré-provisionado, criação autorizada e rejeição de endereço não autorizado por hook/allowlist temporário passaram. Hook fail-closed integrado temporariamente: Auth negou signup sintético com metadata forjada (HTTP 403), sem usuário persistido; schema/configuração temporários foram removidos e configuração local original restaurada. Predicado isolado aceitou `email_verified=true` para Google e negou falso/ausente. Ensaio posterior percorreu OAuth completo em Auth isolado com simulador compatível com Keycloak: controle positivo PKCE e recusa de email não verificado/sem claim ou fora da allowlist, sem usuários/identidades nos casos negativos. Os recursos temporários foram removidos e a stack original preservada. O adaptador Google não foi usado nesse caso negativo. Reconciliação com conta não confirmada foi ensaiada: mesmo usuário e limpeza da senha antiga para provedor verificado, recusa sem alteração para provedor não verificado. Conta existente fora da allowlist conseguiu sessão sem gate de token; com ele, PKCE recebeu HTTP 403 sem sessão, porém a identidade já estava associada. Prova posterior validou trigger candidato antes de INSERT/UPDATE em banco separado: bloqueios preservaram conta/identidade e negaram código/sessão; controles autorizados funcionaram, inclusive após restauração de grant. Cinco casos SQL de concorrência e geração/replay declarativos sem diferenças passaram em ambientes descartáveis. Permanecem integração OAuth dos locks, concorrência de token/lotes, adoção no schema/migration final, compatibilidade Auth/Google e UX de server_error. Probe RLS negou operação protegida para JWT existente/renovado. Sem hook, login/refresh seguiram 200; com Custom Access Token Hook, login/refresh após revogação falharam 500 e o JWT antigo permaneceu válido. Falta reproduzir o caminho integrado em configuração final, tratar erro de UX e trim/espaço no fluxo de produto | Sim — gate técnico |
| Primeiro System Admin (DECISION-019) | Probe LOCAL descartável capturou principal Windows do operador, recusou project ID incorreto antes de mutação, concedeu a conta confirmada, recusou repetição, revogou e recuperou com três eventos auditados. Mecânica local validada; não cobre schema final nem operação hospedada, que não foi alvo de teste | Gate local fechado; schema/adoção no RQ |
| Recuperação de senha (AUTH-003) | Em LOCAL/Mailpit, endpoints para endereço existente e inexistente retornaram HTTP 200; só a conta existente recebeu email; token de recuperação permitiu trocar a senha, invalidando a antiga | Parcial — falta fluxo e evidência de integração/UX do produto |
| Matriz de acesso (SPEC-006) | Ações do RQ limitadas a autenticação, acesso ao app e bootstrap administrativo têm atores autorizados/negados explícitos; admin não recebe ownership por implicação | Sim |
| Falha e revogação | Hook de criação falhou fechado; Custom Access Token Hook rejeitou login/refresh após retirada; RLS consultando estado atual negou leitura com JWT antigo; retirar o grant do verificador resultou em HTTP 403 sem linha. Falta timeout/indisponibilidade real no fluxo integrado e tratamento seguro/usável de erros | Sim |
| Desativação/exclusão (DECISION-020) | Definir efeito sobre ownership, dados e compartilhamentos | Não, se o RQ cobrir somente ACTIVE/DISABLED e excluir remoção definitiva |
| Dados offline (DECISION-030) | Definir limpeza/rejeição de fila após revogação, troca de conta ou remoção de membro | Não, se o RQ não persistir nem sincronizar edições offline |
| Template, Owner inicial e ficha | TEMPLATE-004/CHAR-006 resolvidas; aprovação visual (DECISION-024) e representação de versão (DECISION-036) fechadas no RQ de criação | Não para autenticação isolada; sim antes de incluir criação de ficha |

O resultado é um gate verificável para decompor o RQ sem incluir capacidades apenas por estarem próximas no produto. O RQ deve manter suas exclusões explícitas e vincular cada gate não aplicável à decisão que o desbloqueará em capacidade posterior.

Atualização de evidências em 2026-10-26: projeto Supabase descartável confirmou via HTTP que login/refresh falham após revogação ou DISABLED; o mesmo JWT ainda válido perdeu SELECT/INSERT/UPDATE/DELETE pela Data API, RPC invoker e Edge encaminhando a consulta. Grants anon foram revogados explicitamente após detectar herança de INSERT em tabela pública. [Detalhes](sources/access-http-boundaries-probe-2026-10-26.json). RQ-003 está escrito como rascunho não pronto; verificação do operador/projeto, visual de acesso completo e schema final continuam gates. Google negativo real e concorrência passaram depois, em fixture descartável.

Atualização complementar de 2026-10-26: o controle positivo do adaptador Google real com a barreira pré-vínculo candidata passou em fixture LOCAL descartável, vinculando identidade verificada ao mesmo usuário sintético pré-provisionado; sessão e fixture foram removidas. Isso fecha somente o controle positivo. Schema/grants finais e UX visual completa seguem pendentes; os seis estados adicionais foram aprovados somente em desktop 1440×960. Google negativo e corrida concorrente passaram em fixture descartável. Runbook hospedado segue pendente. [Evidência](sources/google-auth-prelink-integrated-probe-2026-10-26.json).

| EPIC-TEMPLATES | Template oficial versionado e criação da ficha | SPEC-005/006/008/012; origem e owners iniciais fechados |
| EPIC-SHEET | Casca fiel e campos de ficha; persistência revisionada/offline | SPEC-005/012/013/017; CALCs específicos reconciliados; acesso seguro |
| EPIC-CONTENT | Biblioteca privada, oficial, editores e snapshots | SPEC-009/010/011; privacidade/RLS e sem propagação silenciosa |
| EPIC-ABILITIES | Base/Individualidade e recursos | SPEC-003/011/017; manual vs automático validado |
| EPIC-OPTIONS | Talentos, especialização, Estilos e habilidades | Catálogos verificados, escolhas/requisitos e escopo de automáticos fechados |
| EPIC-TECHNIQUES | Registro em etapas e orçamento de construção | Domínio Técnica validado, limites e fórmulas aprovados; não usar exemplos como regras |
| EPIC-SHARING | Membership de fichas por contas ativas autorizadas | SPEC-006; SPEC-007 está fora do escopo atual (DECISION-017) |

RQ-022 implementa o recorte ativo de compartilhamento: Owner gere membership de Editor/Leitor em contas existentes. Convite administrativo para acesso à plataforma fica no RQ-003; ele não cria membership em fichas. Links públicos/privados e sessões derivadas estão fora do escopo atual (DECISION-017); gestão de Owner continua sujeita às decisões abertas.
| EPIC-HISTORY | Histórico, restauração, lixeira e exclusão | SPEC-005/012/014; auditoria/retenção/permissões fechadas |
| EPIC-RELEASE | Hardening visual/segurança e produção | SPEC-018/019, hosting por ADR, checks reproduzíveis e rollback |

IA paga, export/import e migração de template ficam fora dos primeiros RQs até especificação explícita. Admin de conteúdo usa os mesmos editores quando fizer sentido, não uma segunda implementação visual.

## Adequação multi-RPG antes do próximo bootstrap

1. Concluir revisão documental Core/módulos (esta entrega); ADR-018 aceita, regras legadas mapeadas e pendências rastreadas.
2. Preparar RQ técnico de adequação a partir do prompt-mãe, comparando main/RQ-002 com o novo contrato; não reexecutar o bootstrap anterior cegamente.
3. Implementar apenas fronteiras/tooling autorizados pelo RQ técnico; funcionalidades dependem de RQs READY posteriores.
4. Fechar armazenamento/compatibilidade/administração de sistemas conforme DECISION-057–059 quando a capacidade exigir; nome comercial/namespace em DECISION-060.
5. Especificar acesso CORE e depois criação por sistema/template, com UI de Individualidades isolada. Separar design do shell da ficha; ausência de login não impede trabalho arquitetural independente.



Atualização de 2026-10-27: callback Google real sem allowlist foi negado sem usuário/identidade/sessão; os dois ordenamentos de token PKCE e revogação usaram o adaptador Google real, com dois waiters observados. Fixture e volumes removidos; stack local original restaurada no volume preservado. Isso fecha o gate técnico candidato, não a adoção de schema/migration, grants, RLS integrada ou UX. [Evidência](sources/google-auth-negative-race-probe-2026-10-27.json).

## Atualização RQ-005 — 2026-10-28

RQ-005 READY após confirmação do primeiro Template vazio, reconciliação da edição de 122 páginas e fechamento de catálogo/autoridade, estado inicial, compatibilidade e criação atômica/idempotente. Iniciar domínio/contratos e nível por XP; integrar RQ-003 antes de banco/UI. A fonte antiga e as evidências anteriores não são reescritas.

Progresso do RQ-005 nesta execução: domínio/contratos e CALC-122 entregues; dependência Auth incorporada por snapshot rastreado. Próximo trabalho é persistir e testar criação atômica, depois conectar o fluxo visual. As etapas pendentes não são bloqueios de aprovação visual.

## Execução posterior — ficha interativa

RQ-006 responde à solicitação explícita de fidelidade e interatividade após o primeiro fluxo de criação. Preserva a plataforma multi-RPG e as fronteiras; implementa edição manual, perícias e revisão com validação de servidor. Catálogos, efeitos condicionais, bibliotecas privadas e construção avançada mantêm gates próprios.

## RQ-007 — catálogos e modais

Seletores conectados a 277 opções da edição atual, criação privada com retorno ao catálogo, snapshots independentes e referência oficial atualizável estão REVIEW. Qualidade/Defeito e etapas de Técnica possuem persistência tipada. A suíte local passou; ver [RQ-007](rq/RQ-007-content-catalogs.md). Publicação administrativa, gestão completa da biblioteca e automação avançada mantêm recortes próprios.

## RQ-008 — publicação administrativa

Edição por System Admin das básicas/escolhíveis está REVIEW com publicação versionada, atualização em duas fichas/jogadores e testes negativos. Consulta/edição não depende de membership. Demais tipos de conteúdo, UI de versões anteriores, criação/exclusão e painel administrativo completo continuam fora do recorte. [RQ-008](rq/RQ-008-official-abilities.md).

## Estado de integração — 2026-10-29

A implementação local consolidada contém RQ-003 a RQ-013, mantendo limites hospedados e critérios ainda abertos nos respectivos documentos. Registros anteriores de READY/IN PROGRESS representam suas datas; não significam ausência do código entregue. Ver [INTEGRATION_MAIN](INTEGRATION_MAIN.md).
