# Procedimento local de operador de acesso

Scope: CORE / RQ-003. Este procedimento serve somente ao Supabase LOCAL de desenvolvimento. Ele não é um runbook hospedado e não autoriza mudança em projeto remoto.

## Guardas

- Use apenas a branch `rq/003-controlled-access` e o projeto local `individualidades-site`.
- Antes de operar, confirme que o CLI mostra o endpoint em `127.0.0.1:54321` e que não existe project-ref vinculado. Os scripts `pnpm db:reset`, `pnpm db:types` e `pnpm test:rq003:auth` usam a guarda local do repositório.
- Execute os comandos com `supabase db query --local`. Não use `--linked`, `--db-url` ou credenciais de projeto hospedado.
- O papel autenticado de banco é registrado em `access_audit_events.actor_ref` como `session_user`. No ambiente local o valor é `postgres`; ele identifica a sessão de banco, não uma pessoa real.

## Primeiro System Admin

1. Autorize o email completo com motivo e confirmação contextual. O email é normalizado apenas por trim/caixa; pontos e `+tag` permanecem significativos.

   ```sql
   select app_private.operator_authorize_email(
     'person@example.test', true, 'admin bootstrap approved',
     'individualidades-site', 'AUTHORIZE person@example.test'
   );
   ```

2. Envie um convite pelo Auth local, fora do browser da aplicação, e aguarde a criação da conta confirmada. Use o Supabase Studio/caixa de email de teste local. O cadastro público da aplicação permanece fechado.

3. Registre o convite confirmado com a mesma allowlist. Esta chamada ocorre depois do serviço Auth; ela não finge atomicidade distribuída.

   ```sql
   select app_private.operator_record_invitation_sent(
     '<ALLOWLIST_ID>'::uuid, 'admin bootstrap invite sent',
     'individualidades-site',
     'RECORD INVITATION SENT FOR <ALLOWLIST_ID>'
   );
   ```

4. Obtenha o `user_id` da conta local confirmada e confira que corresponde à pessoa esperada:

   ```sql
   select id, email, email_confirmed_at
   from auth.users
   where lower(btrim(email)) = 'person@example.test';
   ```

5. Conceda o papel ao `user_id` conferido. A função rejeita alvo ausente/não confirmado, projeto inesperado ou concessão repetida.

   ```sql
   select app_private.operator_set_system_admin(
     '<CONFIRMED_USER_ID>'::uuid, true, 'first admin approved',
     'individualidades-site',
     'GRANT SYSTEM ADMIN TO <CONFIRMED_USER_ID>'
   );
   ```

6. Confirme a trilha de auditoria e o papel persistido antes de usar a aplicação. A concessão e seu evento são gravados na mesma transação.

## Revogação e recuperação local

Use `operator_set_system_admin(user_id, false, reason, project_id, 'REVOKE SYSTEM ADMIN FROM <user_id>')` para revogar. Uma recuperação é uma nova concessão explícita, com motivo e confirmação correspondentes. A função não aceita `operator_principal` digitado; o ator é o `session_user` da conexão autenticada.

Para revogar o acesso global, use `operator_authorize_email(email, false, reason, 'individualidades-site', 'REVOKE <normalized-email>')`. Essa ação bloqueia emissão/refresh e consultas protegidas conforme o estado atual; não exclui os dados da conta.

## Limite para ambiente hospedado

Não executar este procedimento em hospedagem. A migration exige a string de projeto, mas a função SQL não consegue provar sozinha o project-ref do servidor remoto. O schema agora fornece o grupo `access_operator`, com leitura RLS da trilha e execução limitada às funções de operador. No projeto hospedado, crie um login PostgreSQL separado para cada operador e associe-o a esse grupo; nunca compartilhe `postgres`. `session_user` registrará o nome do login individual. O local continua aparecendo como `postgres`, pois o reset/teste CLI usa essa conexão. Antes de habilitar a operação hospedada, provar o login individual e conferir o project-ref de destino; convite externo e registro posterior continuam sem atomicidade distribuída. O alerta Discord está conectado e provado no ambiente LOCAL; o webhook do projeto hospedado continua pendente, conforme [ACCESS_OPERATIONS](ACCESS_OPERATIONS.md).
