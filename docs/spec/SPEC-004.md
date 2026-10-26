# SPEC-004 — Contas e acesso

Status: DRAFT — política de provisionamento e bootstrap administrativo fechada; falta especificar/testar o fluxo executável em LOCAL.

## Objetivo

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

## Pendências que bloqueiam implementação

- DECISION-018/019 estão resolvidas; falta demonstrar os fluxos e o procedimento administrativo em Supabase LOCAL.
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
