# SPEC-004 — Contas e acesso

Status: DRAFT — regras base explícitas; fluxo operacional bloqueado por decisões abertas.

## Objetivo

Especificar autenticação, provisionamento, allowlist, estados de conta e administração para o primeiro fluxo de produto.

## Regras fechadas

- Não há cadastro público; métodos desejados são Google OAuth e email/senha ([AUTH-001](../BUSINESS_RULES.md)).
- Identidade persistente e propriedade usam `user_id`, nunca email ([AUTH-002](../BUSINESS_RULES.md)).
- Somente email previamente autorizado por administrador acessa; autorização é aplicada no servidor/Auth/RLS ([ACCESS-001](../BUSINESS_RULES.md)).
- `can_access_app`, `can_use_ai` e `is_system_admin` são capacidades independentes; nenhuma API paga é chamada diretamente pelo browser ([ACCESS-002/004](../BUSINESS_RULES.md)).
- Estados conceituais: ACTIVE, DISABLED, DELETED; desabilitar preserva dados e bloqueia acesso normal. Exclusão pelo usuário deve preferir desabilitação ([ACCOUNT-001–004](../BUSINESS_RULES.md)).
- Administração é persistida e não depende de email hardcoded no frontend ([ACCESS-003](../BUSINESS_RULES.md)).

## Fluxo a especificar

1. Administrador registra autorização para email.
2. Pessoa autentica pelo provedor permitido.
3. Camada confiável valida identidade, allowlist e estado da conta.
4. Só então fornece sessão/autorização de aplicativo.
5. Remoção da allowlist, desativação e revogação de sessões têm resultado definido no servidor.

O fluxo não escolhe mecanismo Supabase específico. A autorização precisa ser validada para cada operação protegida; esconder rotas na UI não basta.

## Decisões pendentes que bloqueiam implementação

- DECISION-018 — provisionamento e reconciliação da identidade após OAuth/email.
- DECISION-019 — bootstrap do primeiro admin.
- Fechar interação entre allowlist, conta pré-existente no provedor e remoção posterior da autorização.

## Opções técnicas para revisar após as decisões

- Fluxo de convite: operação privilegiada `inviteUserByEmail` só em ambiente confiável ou no Dashboard. A documentação do Supabase descreve o convite como ação admin; conta ainda não confirmada é criada e o destinatário conclui o setup. Email já confirmado pode produzir erro no convite, então deve haver caminho explícito de reconciliação.
- Barreira antes da criação: Supabase oferece opção de desabilitar novos signups e um `Before User Created` hook. O hook pode rejeitar criação fora da allowlist. Escolher entre convite/hook ou combinação depende da decisão de produto; testar Google e email/senha em LOCAL.
- Identidades: a documentação do Supabase descreve associação automática quando os emails coincidem e estão verificados, além de associação manual com usuário autenticado. Não associar com base em email não verificado nem em aliases de provedor.
- Revogação: revogar refresh tokens não torna inválido imediatamente um JWT já emitido; ele permanece aceito até `exp`. Se a decisão exigir bloqueio imediato, operações/RLS sensíveis precisam verificar sessão e autorização atuais, sem confiar apenas em claims que podem estar desatualizadas.
- Normalização: comparar políticas de trim, caixa e canonicalização. Não remover pontos ou sufixos `+tag` de provedores. O valor exato usado para correspondência deve ser igual no cadastro da allowlist e na identidade verificada.

Referências oficiais consultadas: [Users and invitations](https://supabase.com/docs/guides/auth/users#inviting-users), [Before User Created Hook](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook), [Identity Linking](https://supabase.com/docs/guides/auth/auth-identity-linking), [User sessions](https://supabase.com/docs/guides/auth/sessions).

## Cenários de aceite futuros

- Email não autorizado: nenhuma sessão de aplicativo nem acesso a dados.
- Conta DISABLED não executa operações protegidas mesmo com sessão anterior.
- Conta ACTIVE autorizada obtém acesso segundo permissões persistidas.
- Admin é reconhecido por dado persistido confiável; mudar texto/email no cliente não concede privilégio.
- Recuperação de senha usa fluxo seguro do provedor (AUTH-003).
- Identidade/owner persiste por `user_id`, inclusive após alteração do email.

## Entradas e saídas

Entradas: AUTH-001–003, ACCESS-001–004, ACCOUNT-001–004, SEC-001–009; DECISION-018/019; ADR-004/013. Saída: fluxos, estados, revogação, modelo de ameaça e casos negativos para RLS/integração.

## Critério de conclusão

Decisões 018/019 encerradas; fluxo demonstrável em LOCAL; identidade e autorização não dependem do browser; cenários positivos e negativos rastreados a testes. Nenhuma conta real de produção em testes.
