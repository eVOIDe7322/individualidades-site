# Prontidão do acesso controlado

Scope: CORE. Atualizado em 2026-10-27. **RQ-003 IN PROGRESS — gates locais fechados.** O usuário aprovou o fechamento semântico de auditoria, visual Auth 10–19 somente para desktop 1440×960 e o contrato comportamental público de erro/recuperação. OAuth Google e a Data API foram validados localmente; os dois hooks falharam fechados sob timeout e o monitor entregou alerta sintético ao Discord local (HTTP 204). Restam somente requisitos operacionais hospedados: identidade individual do operador e webhook no projeto real.

## Gates e evidência necessária

| Gate | Estado comprovado | Próxima evidência exigida |
| --- | --- | --- |
| Imports/runtime | RQ-004: AST, contratos mínimos, build, smoke e Edge passaram | Revisão da integração técnica; não repetir como prova de Auth |
| Google autorizado | Na configuração final LOCAL, Auth aceitou callback Google, criou usuário allowlisted/verificado, vinculou identidade e emitiu sessão (HTTP 200); após correção de corrida, usuário confirmou login pela UI | Evidência suficiente para este fluxo local; não automatizar login com conta Google real |
| Google não autorizado | Callback Google real sem allowlist recusado; zero code, usuário, identidade ou sessão na fixture | Fechado para a barreira candidata nesta fixture; repetir contra o schema final no RQ |
| Revogação concorrente | Dois ordenamentos Google OAuth/PKCE com dois waiters observados; revogação-primeiro negou emissão e emissão-primeiro confirmou antes da revogação | Revalidar no RQ após adotar schema final; testar operação protegida com JWT após revogação |
| Primeiro administrador | Mecânica local do operador passou | Adotar somente depois da decisão de auditoria e do schema aprovado; runbook hospedado separado |
| UX de autenticação | Frames 10–19 aprovados visualmente apenas para desktop 1440×960 (10–13 por confirmação em 2026-10-27; 14–19 em PENPOT-195) | Comportamento além das regras aceitas, acessibilidade/teclado, outros viewports e implementação continuam fora do aceite visual |
| Auditoria | Semântica RQ-003 aprovada em 2026-10-27: mutações concluídas, envelope minimizado, atomicidade na mesma base, 90 dias, operador externo autenticado | Demais recortes de DECISION-013 continuam abertos; credencial/grants/scheduler são desenho técnico da execução |
| Dados/permissões | Dicionário semântico de auditoria e matriz administrativa RQ-003 fechados; sem schema físico | Desenho de tabelas/grants/default privileges/RLS e migrations será critério da execução, antes de aplicar/resetar SQL |
| Erro/recuperação | CORE-AUTH-006 e contratos PENPOT-193/194 aprovados em 2026-10-27 | Revalidar contra a versão/configuração Auth usada na implementação; não inventar timeout ou política de senha |

Fontes: [RQ-003](../rq/RQ-003-controlled-access.md), [SPEC-004](../spec/SPEC-004.md), [SPEC-006](../spec/SPEC-006.md), [SPEC-015](../spec/SPEC-015.md), [decisões](../OPEN_DECISIONS.md). Gates de implementação não devem exigir a própria implementação como pré-condição: antes de READY, fechar o desenho de dados e permissões; migration/reset/tipos e testes do schema final pertencem à execução do RQ.

## Revisão viva do Penpot

[Página Core Platform / App Shell](https://design.penpot.app/#/workspace?team-id=8af72ccb-2daf-802c-8008-d373475639b9&file-id=db879e1e-2a0e-810a-8008-d4337802dd47&page-id=ef0556d9-3493-80a9-8008-d9db5e373f65&layout=layers). Os novos boards ficam abaixo dos anteriores, em y=10400 e y=11600. Nenhum original foi movido ou redesenhado.

Foram relidos PENPOT-181/182/191/192: direção e tokens são propostas; viewports aguardam aprovação; acesso não autorizado é pós-autenticação, falhas públicas não enumeram contas, cliques do protótipo não autenticam. Não houve conflito que exigisse substituir comentários.

| Estado | Board | Intenção/limite |
| --- | --- | --- |
| Login | 10 — ef0556d9-3493-80a9-8008-d9dc871280c0 | Google ou senha; sem cadastro público |
| Acesso não autorizado | 11 — ef0556d9-3493-80a9-8008-d9dc885282ca | Somente depois de identidade validada, sem detalhes da allowlist |
| Solicitar recuperação | 12 — ef0556d9-3493-80a9-8008-d9dc8923a912 | Resposta pública uniforme |
| Recuperação solicitada | 13 — ef0556d9-3493-80a9-8008-d9dc89fa000e | Não confirma cadastro ou entrega |
| Falha de login | 14 — 82b062ca-47dd-805e-8008-da02086085aa | Mensagem genérica; retorno à entrada |
| Verificação em curso | 15 — 82b062ca-47dd-805e-8008-da0208d24ab5 | Não declarar sucesso antes da confirmação |
| Retorno rejeitado | 16 — 82b062ca-47dd-805e-8008-da020929606a | Sem mostrar state, código, token ou erro interno |
| Definir nova senha | 17 — 82b062ca-47dd-805e-8008-da02098124a4 | Contexto de recuperação validado pelo provedor; não é signup |
| Link indisponível | 18 — 82b062ca-47dd-805e-8008-da020a2b674f | Não distinguir token inválido, expirado ou reutilizado; permite novo pedido |
| Senha atualizada | 19 — 82b062ca-47dd-805e-8008-da020a977f5e | Sucesso confirmado; retorno à entrada é proposta UX |

No registro inicial de 2026-10-26, os estados 10–13 estavam em REVIEW. Em 2026-10-27, o usuário aprovou visualmente os estados 10–19 somente para desktop 1440×960; 14–19 estão registrados em PENPOT-195 e o aceite 10–13 em [PENPOT_NOTES](PENPOT_NOTES.md). Os comentários comportamentais PENPOT-193/194 continuam vigentes e não validam backend. Exports dos estados 14–19 e verificação geométrica não encontraram overflow; acessibilidade, teclado, tablet/mobile e outros viewports não foram aprovados. [Evidência datada](../sources/access-design-readiness-2026-10-26.json).

Cobertura: 56 boards Core; oito páginas preservadas. Os 50 boards anteriores mantêm nomes/geometria; as 192 threads anteriores mantêm texto/estado/vínculo. Dois comentários novos registram exceções: PENPOT-193/194. A checagem de preservação de boards não compara todas as propriedades internas e não equivale a validação visual integral.

## Contrato UX e limite de aprovação

1. Falhas públicas são genéricas, sem enumerar conta, estado ou allowlist; “acesso não autorizado” só após identidade validada.
2. Callback OAuth ausente, cancelado, com state inválido ou rejeitado termina sem sessão; não expor parâmetros/códigos e não repetir automaticamente; nova tentativa inicia fluxo novo.
3. Pedido de recuperação tem reconhecimento uniforme e não confirma entrega.
4. Contexto de recuperação precisa ser validado pelo provedor; inválido/expirado/reutilizado falha fechado, sucesso só após confirmação do provedor.
5. Voltar invalida contexto local e ignora resposta obsoleta; não promete cancelar operação que já chegou ao servidor.
Esses cinco comportamentos foram aprovados pelo usuário em 2026-10-27 e registrados como CORE-AUTH-006. Aprovação não fixa cópia literal, duração numérica de timeout, política de senha ou efeito sobre outras sessões; seguir a configuração documentada do provedor, com falha fechada. A proposta de acessibilidade (labels persistentes, foco visível, resultado anunciado e foco no título do novo estado) permanece critério de implementação/revisão, não decisão de produto nova.

### Contrato comportamental aprovado para PENPOT-193/194

1. Falha de credencial, conta inexistente/desativada, email fora da allowlist, timeout ou indisponibilidade exibem resultado público genérico que não revela a condição nem a existência da conta. A tela “acesso não autorizado” só é usada após identidade validada, conforme PENPOT-192.
2. Callback OAuth ausente, cancelado, com state inválido ou rejeitado termina sem sessão utilizável, não expõe parâmetros/códigos/tokens/erro interno e não repete automaticamente a troca ou associação. Tentar novamente inicia uma autorização nova.
3. Pedido de recuperação sempre mostra o mesmo reconhecimento, independente do endereço, sem afirmar que conta existe ou email foi entregue.
4. Formulário de nova senha só fica disponível após validação do contexto pelo provedor; contexto inválido/expirado/reutilizado falha fechado. O app informa sucesso somente após confirmação do provedor. Campo “confirmar senha” verifica igualdade no cliente, mas o provedor é autoridade para aceitar a senha.
5. Voltar invalida o contexto local e ignora respostas obsoletas; a UI não promete cancelar operação que já chegou ao servidor. Senha e tokens nunca são repetidos em mensagens/logs.
6. A duração de timeout, regras de composição/tamanho de senha e efeito sobre outras sessões continuam conforme configuração documentada do provedor no momento da execução; este aceite não inventa valores de produto. O app falha fechado e usa a mensagem genérica quando o provedor não responde.

O usuário aprovou este contrato em 2026-10-27. Ele não aprova novos frames, cópia literal, políticas de senha, tempo fixo de timeout ou revogação de todas as sessões. Validações visuais restantes e testes acessíveis pertencem aos critérios da execução.

Frames Auth 14–19 cobrem falha de login, retorno em curso/rejeitado e estados básicos de recuperação, mas não representam cada validação inline, erro de rede/sessão ou aceite de convite. Esses detalhes visuais adicionais não fazem parte do aceite RQ-003 desktop já dado e não devem ser inferidos de frames não desenhados; ampliar a cobertura exige um RQ/design próprio. Duração de timeout, política de senha e efeito sobre outras sessões não são inventados; a proposta comportamental acima os deixa na configuração documentada do provedor.

## Auditoria do recorte — DECISION-013

**Registro histórico de 2026-10-26:** o usuário escolheu “90 dias; somente operador autorizado” para mudanças de allowlist, convites, estado da conta e concessões administrativas, com ator/data/motivo e sem credenciais. Em 2026-10-27, o usuário aprovou o envelope semântico, limites de atomicidade, expiração/remoção confiável e operador externo descritos em [Fechamento aprovado do recorte](#fechamento-aprovado-do-recorte-rq-003--2026-10-27). DECISION-013 continua aberta para auditoria de ficha, demais eventos e logs de infraestrutura.

- O dicionário abaixo é semântico, sem nomes de tabelas ou tipos SQL. A decisão aprovada não cria tabela, job físico ou log viewer; seus limites são consolidados no fechamento aprovado, que prevalece sobre esta proposta histórica.

Período/acesso/eventos do recorte são agora regra aceita; envelope detalhado, transação, limpeza e mecanismo de identificação do operador ainda precisam de revisão antes do schema. Não fechar toda DECISION-013 com esta escolha limitada.

### Dicionário semântico para revisão, sem estratégia física

| Dado | Finalidade/fonte | Proteção e limite |
| --- | --- | --- |
| Evento/instante | Identificar e ordenar a mutação; CORE-AUDIT-001 | ID e UTC do servidor; formato físico a decidir |
| Operação | Mutação administrativa concluída no escopo | Sem enum RPG; sem conteúdo de ficha |
| Ator | System Admin ou operador externo autorizado | Principal verificado, nunca campo de formulário/`user_metadata` |
| Alvo | Conta ou autorização atingida | Referência opaca; resolver dado pessoal só sob acesso autorizado |
| Motivo | Justificativa da mutação; obrigatório | Minimizado e sem credenciais |
| Resultado | Confirmar mutação registrada | Somente resultado concluído; tentativa negada fica fora da trilha |
| Prazo de retenção | 90 dias do evento | Expirar/remover por processo confiável; mecanismo físico a decidir |

Leitura da trilha não é concedida a anon, usuário comum, Editor/Owner de ficha ou System Admin. Operador externo autenticado lê em contexto confiável; a aplicação produz eventos no caminho confiável e não concede DML arbitrário ao browser. Formato físico, credencial operacional concreta, grants e scheduler ficam para o desenho de execução.

## Resultados dos ensaios Google — 2026-10-27

Fixture Supabase LOCAL descartável google-oauth-probe-20261027, Auth v2.197.0, CLI 2.122.0 e PostgreSQL major 17. O adaptador Google real foi exercitado no callback; a guarda auth.identities exigiu identity_data.email_verified=true e allowlist. O hook de token e o trigger de DML da allowlist compartilharam mutex advisory transacional.

- **Identidade não autorizada:** callback retornou erro sem authorization code; auth.users, auth.identities e auth.sessions permaneceram vazias.
- **Identidade autorizada:** callback real produziu identidade Google verificada. Troca PKCE emitiu token (HTTP 200); logout retornou 204 e não deixou sessão.
- **Revogação primeiro:** dois waiters foram observados no mutex. A revogação confirmou antes da troca PKCE; Auth negou emissão (HTTP 500), sem sessão.
- **Emissão primeiro:** dois waiters foram observados no mutex. A troca PKCE confirmou (HTTP 200), depois a revogação confirmou; havia uma sessão antes do logout (204), e zero depois.

O ordenamento revogação-primeiro falhou dentro do hook e reverteu a troca; o mesmo código PKCE continuou utilizável e foi repetido depois de reintroduzir a allowlist temporária para medir emissão-primeiro. Um ensaio manual anterior excedeu o timeout local antes de enfileirar o segundo waiter e foi excluído. A evidência registra ambos os fatos, as contagens e a limpeza: [Google negativo e corrida](../sources/google-auth-negative-race-probe-2026-10-27.json).

Containers/volumes da fixture foram removidos. O banco original foi retomado no volume preservado; config.toml foi restaurado byte a byte, o .env temporário removido, Auth original confirmou Google habilitado e signup desabilitado, e nenhuma conta/sessão/schema de prova ficou no projeto original. A prova não usou schema/migration de produto nem repetiu a verificação de operação RLS com o JWT Google após revogação; essa cobertura continua sendo gate separado do schema final.
## Ordem recomendada

Aplicar CORE-AUDIT-001 ao desenho técnico, fechar o envelope/limpeza/mecanismo do operador, aprovar estados visuais base e variantes, e fechar o dicionário e a matriz de dados/permissões. Google negativo e concorrência estão comprovados somente na fixture candidata; revalidar a implementação quando o schema final for adotado. Só então promover RQ-003 a READY. A execução do RQ implementará schema, migration, hooks e UI aprovados, seguida de testes negativos/reset/tipos. Nenhuma dependência de mecânicas Individualidades é necessária.

## Fechamento aprovado do recorte RQ-003 — 2026-10-27

O usuário aprovou explicitamente os itens semânticos abaixo em 2026-10-27. Eles operacionalizam CORE-AUDIT-001 e o recorte ACCESS-003/006; não escolhem schema, tabelas, grants, scheduler ou provedor de credencial. DECISION-013 permanece parcialmente aberta fora deste RQ.

### Permissões para as operações do recorte

| Operação | Autoridade aprovada | Negado por padrão |
| --- | --- | --- |
| Gerir allowlist, convites e estado ACTIVE/DISABLED | System Admin persistido e autenticado, validado no servidor | Viewer/Editor/Owner de Sheet, usuário sem papel admin e navegador sem sessão |
| Conceder/revogar/recuperar primeiro System Admin | Operador externo ao app, por procedimento one-shot dirigido a `user_id` confirmado, com guarda de projeto/ambiente | Cadastro inicial, identidade por email isolada, chamada do browser e System Admin atuando como leitor de auditoria |
| Ler a trilha CORE-AUDIT-001 | Operador autorizado em contexto confiável fora do browser, identificado por principal verificável e limitado ao ambiente | System Admin, usuário do app, membro de Sheet, anon e chamada da Data API |
| Escrever evento de auditoria | Caminho confiável que executa a mudança administrativa | DML direto do browser e payload de evento fornecido pelo cliente |

### Envelope e ciclo de vida aprovados

- Registrar somente mutações administrativas concluídas no escopo aceito: mudança de allowlist, convite, ACTIVE/DISABLED e concessão/revogação/recuperação administrativa. Tentativas negadas e falhas de login ficam fora desta trilha e continuam em DECISION-041; não criar um segundo log como parte deste RQ.
- Cada evento contém identificador, instante UTC gerado pelo servidor, operação, ator confiável, referência opaca do alvo, motivo informado e resultado da mutação. Motivo é obrigatório conforme a decisão já aceita. Não copiar estado completo, email quando houver identificador interno, payload de provedor, stack trace, segredo, credencial, token, código OAuth, cookie ou URL de retorno.
- Para alteração persistida no mesmo banco, mudança e evento confirmatório são atômicos: se não for possível gravar a auditoria, a mutação não confirma. Operações que dependem de serviço externo não devem ser descritas como atomicidade distribuída; especificar idempotência/resultado confirmado no contrato daquela operação antes de sua implementação.
- Evento expira ao completar 90 dias. Uma tarefa confiável deve remover expirados e emitir sinal operacional restrito caso a limpeza falhe; a limpeza não deve depender de leitura humana nem de acesso do browser. Agendador e mecanismo de alerta ficam para o desenho físico/ops do RQ.
- Principal do operador não é aceito por campo livre nem por `user_metadata`; sua autenticação deve vir de credencial confiável não exposta ao browser, e a ação deve registrar o principal verificado. Escolher o provedor/forma de credencial operacional durante o desenho de execução, sem inserir serviço novo no produto por antecipação.

### UX base aprovada — limite visual

Frames 10–13 foram inspecionados na página Core: login (Google e email/senha, sem cadastro público), acesso não autorizado pós-identidade validada, pedido de recuperação e confirmação neutra que não revela se uma conta existe. O usuário aprovou visualmente esses frames em 2026-10-27 somente para 1440×960; o aceite complementa o de 14–19 em PENPOT-195. Comentário PENPOT-192 define exceções de comportamento; PENPOT-193/194 continuam vigentes. A aprovação não cobre integração, comportamento/cópia além das regras já aceitas, tablet, teclado ou acessibilidade não demonstrada. O comentário vivo não pôde ser adicionado nesta sessão por suspensão da aba Penpot; a aprovação está registrada em [PENPOT_NOTES](PENPOT_NOTES.md).

Com os aceites, o recorte semântico de auditoria, matriz administrativa, UX de erro/recuperação e visual desktop Auth está fechado para RQ-003. RQ-003 estava READY antes da execução. Grant físico, scheduler, identidade/credencial operacional concreta, adoção no schema e testes com handlers/JWT Google eram DoD da implementação; fixtures não são promovidas a schema de produto. Responsividade e acessibilidade fora do viewport aprovado permanecem limites explícitos.

## Implementação RQ-003 — registro de execução — 2026-10-27

O trabalho está na branch `rq/003-controlled-access`, criada a partir do bootstrap multi-RPG. Arquivos principais: `supabase/schemas/access.sql`, migrations incrementais em `supabase/migrations/`; `apps/web/src/features/authentication/`; `supabase/functions/admin-invite/`; `supabase/tests/access.test.sql`; `scripts/test-rq003-auth-local.mjs`.

- O Core usa tabelas privadas `authorized_emails`, `account_access` e `access_audit_events`; não criou dados específicos de Individualidades.
- Auth habilita criação global para permitir OAuth; provedor email/senha permanece ativo e SMS fica desativado. `before_user_created`, a guarda de identidade e o trigger de provisionamento restringem novas contas à allowlist; Google exige email verificado. A aplicação não oferece fluxo/ação de cadastro.
- A Data API não expõe automaticamente novos objetos; objetos privados têm RLS forçado e grants explícitos. RPC administrativo exige System Admin atual. O endpoint `admin-invite` mantém service key no Edge Runtime e recusa anon/usuário comum.
- Auditoria registra ator de aplicação como `user_id` e operador como `session_user` autenticado pelo PostgreSQL; não aceita identidade do operador em campo livre. A função operacional valida guarda textual de projeto, alvo confirmado, contexto e motivo, e rejeita concessão administrativa repetida.
- Retenção usa `expires_at` de 90 dias e job diário pg_cron às 03:15 UTC. O monitor Cron/`pg_net` está implementado localmente; a URL foi armazenada no Vault LOCAL e o teste direto do webhook foi aceito pelo Discord (HTTP 204). A configuração hospedada continua pendente.
- `supabase/tests/access.test.sql` passou 47/47. `pnpm test:rq003:auth` passou 9/9 verificações LOCAL, incluindo timeout induzido por lock dos hooks `before_user_created` e `custom_access_token`; signup não cria usuário, login não emite sessão, e os testes de convite/admin/conta permanecem aprovados. Para evitar o 502 intermitente do lifecycle do CLI, o Edge foi iniciado em sessão separada e a suíte apontada a ele.
- `pnpm test:rq003:retention-alert` passou: um registro de falha sintética do job de retenção foi detectado pelo monitor, a mensagem sem dados pessoais foi entregue via Vault/pg_net e o Discord confirmou HTTP 204. O script remove a linha Cron sintética e restaura o estado anterior do monitor.
- O JWT obtido de uma sessão local emitida pelo provedor Google foi validado pela Auth. Na Data API, o controle positivo leu uma linha antes da revogação; após revogar a allowlist, SELECT retornou zero linhas, INSERT foi rejeitado, UPDATE/DELETE não alteraram a linha. O acesso local foi reautorizado ao final e a limpeza automática foi verificada: nenhuma tabela/linha/evento sintético permaneceu. A conta agora permanece na allowlist LOCAL para desenvolvimento; nenhuma mudança remota. [Evidência](../sources/google-data-api-revocation-probe-2026-10-27.json).
- Reset do banco local foi aplicado e o stack está ativo. O script de integração remove usuários, allowlist e eventos sintéticos ao terminar.
- `pnpm check` passou após os ajustes (docs, fronteiras, lint, tipos, 4 testes unitários, 30 de arquitetura e build); `pnpm test:e2e` passou 1/1. O build mantém somente o aviso de bundle acima de 500 KB. `pnpm test:edge` havia passado na revalidação de RQ-004 nesta mesma data; a integração RQ-003 também executou a função Edge real.

### Limites e pendências da execução

- OAuth Google no schema final LOCAL concluiu callback, emitiu sessão e foi confirmado pelo usuário na UI após o callback passar a aguardar `INITIAL_SESSION`/`SIGNED_IN`.
- A integração HTTP cobre login email/senha, convite, chamada com JWT antigo após DISABLED, refresh negado e rejeição de JWT de admin após revogação de papel. Timeouts dos dois hooks foram induzidos com lock PostgreSQL local e falharam sem criar usuário/sessão. O teste Google/Data API cobriu SELECT/INSERT/UPDATE/DELETE com o mesmo JWT antes/depois da revogação.
- `session_user` identifica o papel de conexão PostgreSQL. No Supabase local o ator é `postgres`; a operação hospedada precisa de credenciais individuais/role mapping para atribuição humana verificável. O SQL não atribui identidade humana por campo livre.
- O job `monitor-access-audit-retention` verifica o estado da limpeza a cada cinco minutos, entrega alertas via pg_net/Discord sem dados pessoais e retenta até três vezes. pgTAP local valida agendamento, privilégio mínimo e falha explícita sem configuração; `pnpm test:rq003:retention-alert` comprovou o caminho sintético completo com HTTP 204.
- Canal escolhido para alerta proativo: Discord privado. O grupo `access_operator` e sua leitura RLS/EXECUTE restrita foram adicionados ao schema; pgTAP passou 47/47. A configuração local respondeu HTTP 204. Um login PostgreSQL individual ainda não foi provisionado/testado em hosted. Ver [ACCESS_OPERATIONS](ACCESS_OPERATIONS.md).
- O convite altera allowlist e envia email em dois serviços. Se o envio ou a gravação posterior do evento falhar, a resposta é genérica e o administrador deve inspecionar antes de repetir; atomicidade distribuída não é afirmada.
- A validação visual automatizada contra Penpot e acessibilidade/teclado não foram realizadas. O aceite visual continua limitado a 1440×960.

Próximo passo: preparar a identidade individual do operador e guardar um webhook próprio somente quando houver projeto hospedado e autorização explícita para operar nele. O RQ-003 local fechou seus gates: pgTAP 47/47, integração Auth/Edge 9/9, Data API Google revogada (6 checks) e alerta fim a fim HTTP 204. Nenhuma migration foi aplicada a projeto remoto.

O monitor e o grupo PostgreSQL de operador estão no schema/migrations locais; Discord e identidade hospedada estão descritos em [ACCESS_OPERATIONS](ACCESS_OPERATIONS.md). O webhook novo foi gravado no Vault LOCAL pelo script PowerShell e aceito em teste HTTP 204. O webhook anterior foi exposto e deve ser revogado se isso ainda não foi feito. A entrega hospedada requer guardar um webhook novo no Vault do projeto; este workspace não tem `project-ref` hospedado configurado e nenhuma alteração remota foi feita.
