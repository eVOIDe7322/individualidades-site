# Operação de acesso — configuração hospedada

Scope: CORE / RQ-003. A identidade individual e o canal Discord foram preparados no schema local. O monitor está implementado e testado localmente; este documento não configura nem acessa um projeto hospedado.

## Identidade individual do operador

Usar uma conta PostgreSQL `LOGIN` individual por operador, sem compartilhar o usuário `postgres`. Cada conta individual herda somente o grupo sem `LOGIN` `access_operator`; esse grupo recebe `EXECUTE` apenas nas funções de operação aprovadas e `SELECT` do histórico, protegido por RLS. A concessão do grupo é a autorização; `session_user` é registrado como principal individual. `current_user` dentro de `SECURITY DEFINER` identifica o dono da função, não a pessoa que iniciou a conexão.

O operador deve usar conexão TLS e autenticação individual. Credencial fica no gerenciador corporativo/pessoal de senhas; concessão, rotação e remoção são feitas por pessoa, nunca com senha compartilhada. Operações exigem `user_id` confirmado, `project-ref` esperado, motivo e confirmação contextual. O projeto ainda não tem `project-ref` hospedado configurado; portanto não criar login remoto nem executar SQL remoto agora.

O grupo `access_operator`, seus grants e a policy RLS já estão no schema declarativo/migration local. O teste local confirmou que a tabela de auditoria não é legível por `anon`/`authenticated` e que o grupo não pode inserir eventos diretamente. Antes de ativar em hospedagem: revisar `SECURITY DEFINER`, grants, RLS e `search_path`; criar uma conta LOGIN por operador e conceder associação a `access_operator`; validar que um login sem o grupo é negado e que o evento registra o login individual; adicionar o `project-ref` real ao procedimento. A integração local roda como `postgres`, então verifica grants/RLS, mas não simula uma conexão com login individual.

## Alerta de falha da retenção

Canal escolhido: **Discord**, por webhook. O job de limpeza roda diariamente às 03:15 UTC. O monitor verifica a cada cinco minutos se a execução mais recente falhou ou se nenhuma execução ocorreu por mais de 26 horas; na primeira inicialização, aguarda 26 horas antes de alertar ausência. Ele usa `pg_net` para enviar um POST assíncrono e consulta a resposta nos ciclos seguintes. Retenta até três vezes; esgotadas as tentativas, a própria execução do monitor falha e aparece no histórico Cron. A mensagem inclui apenas o tipo da falha e o identificador da execução; não inclui email, token, motivo de auditoria ou conteúdo. Configurar um canal Discord privado e limitar o acesso ao webhook ao grupo operador.

O histórico nativo do Cron em `cron.job_run_details` é a fonte de diagnóstico; ele não substitui uma notificação proativa. O monitor deve detectar execução `failed` e ausência da execução esperada, e repetir entrega com idempotência. Credenciais ou falha no envio precisam aparecer como falha operacional monitorável. Um webhook genérico permite escolher email, Slack ou Discord sem acoplar o schema ao fornecedor.

O monitor busca a URL no Vault pelo nome `discord_access_audit_webhook`. No Supabase LOCAL deste repositório, o Studio não expõe o menu Vault; use `.\scripts\set-local-discord-webhook.ps1` no PowerShell, a partir da raiz do repo. O script confirma `project_id`, ausência de vínculo remoto e conexão ao container local, mascara a entrada e grava diretamente no Vault local sem mostrar ou guardar a URL em arquivo. No Dashboard de um projeto hospedado, abra **Database → Vault** e adicione a URL nova com esse nome. Não use a URL compartilhada anteriormente: revogue-a no Discord e crie outra. Não cole URL de webhook em chat, Git ou código. O teste `pnpm test:rq003:retention-alert` injeta uma falha Cron sintética local, confirma entrega via Vault/pg_net/Discord (HTTP 204), remove a linha temporária e restaura o estado anterior do monitor.

## Evidência local e limites

- LOCAL prova as regras e funções com dados sintéticos; não prova identidade/entrega hospedada.
- O dashboard Cron registra execuções em `cron.job_run_details` e permite inspecionar histórico. A entrega ao Discord fica confirmada no estado interno somente depois de uma resposta HTTP 2xx; o teste fim a fim local foi confirmado com HTTP 204.
- O runbook hospedado precisa receber o `project-ref` real e a URL nova do webhook Discord configurada diretamente no Vault antes da ativação.
- Não executar `db push`, `--linked`, SQL remoto ou configuração de secrets até existir projeto hospedado e os valores reais serem configurados pelo operador.

## Referências técnicas

- [Supabase Cron: execução e histórico](https://supabase.com/docs/guides/cron): cada execução e status são registrados em `cron.job_run_details`.
- [Supabase pg_net](https://supabase.com/docs/guides/database/extensions/pg_net): Cron pode chamar endpoints HTTP; a chamada é assíncrona.
- [Supabase Postgres Roles](https://supabase.com/docs/guides/database/postgres/roles): separar usuários individuais com `LOGIN` e grupos sem `LOGIN`.
- [Conexão ao Postgres](https://supabase.com/docs/guides/database/connecting-to-postgres): usar TLS e selecionar conexão direta ou pooler conforme rede e modo de conexão.
