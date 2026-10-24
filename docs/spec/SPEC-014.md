# SPEC-014 — Segurança

Status: DRAFT geral — recorte de segurança do RQ-002 especificado; segurança de produto e RLS continuam pendentes por capacidade.

## Objetivo

Definir fronteiras de confiança, ameaças, controles e evidências de segurança antes de schema, Auth, RLS, RPC ou Edge Functions.

## Escopo desta SPEC

- Bootstrap documental/técnico local: repositório sem credenciais, aplicação ainda sem dados de produto, ambiente local isolado.
- Primeiro fluxo proposto: usuário autorizado, template oficial, ficha e seus membros.
- Fronteiras futuras de conteúdo privado, compartilhamento, offline e operações privilegiadas, quando suas SPECs forem fechadas.

Esta SPEC não define tabela, política SQL, claim JWT, implementação de Auth Hook ou segredo. Diretrizes e SEC-001–020 estão em [SECURITY](../SECURITY.md); decisões de produto permanecem em [OPEN_DECISIONS](../OPEN_DECISIONS.md).

## Modelo inicial de ameaça

| Ativo | Atores/ameaças principais | Controle esperado |
| --- | --- | --- |
| Identidade, conta e allowlist | signup não autorizado; conta desabilitada com sessão antiga; associação indevida por email | enforcement server-side; vínculo a user_id; decisão 018 e testes negativos |
| Fichas e revisões | IDOR, usuário removido, payload de autoria/Owner forjado, replay | membership/RLS, revision checking, ator obtido da identidade autenticada |
| Templates oficiais | publicação/retirada por usuário sem autoridade; alteração retroativa | autoridade persistida e versão imutável; decisão 022 |
| Biblioteca privada e snapshots | leitura por JOIN, lookup direto ou API; vazamento por snapshot | isolamento da origem privada, RLS e testes de outro usuário |
| Credenciais e tokens | service role no bundle, log de token, secret em Git/CI | segredo apenas em ambiente confiável; rotação e redaction |
| Estado local offline | replay após troca de usuário, logout ou revogação; dispositivo compartilhado | fila separada por identidade; política DECISION-009/030; bloquear operação sem autorização atual |
| PDF/design/docs | conteúdo livre executado como HTML/código ou regra falsa por comentário de protótipo | renderização segura; preservar proveniência; texto do livro não vira código sem regra aprovada |

## Fronteiras de confiança

- Browser, query string, texto de formulário, user_metadata e arquivos locais são entradas não confiáveis.
- Email de allowlist só autoriza após autenticação e correspondência conforme DECISION-018; não é chave persistente de propriedade.
- Supabase Auth autentica; autorização de app, estado da conta, membership da ficha e papel de admin são capacidades distintas.
- Data API/RPC deve ser protegida por RLS/grants quando exposta; Edge Functions validam identidade e autorização antes de usar capacidade privilegiada.
- Service role/secret key não chega ao frontend. Nenhuma API paga é chamada diretamente do browser.
- Admin não é membro/Owner por implicação. Cada operação administrativa precisa de regra e auditoria explícitas.
- Cache IndexedDB é dado no dispositivo do usuário; não é fonte de autorização e não pode forçar sincronização após revogação.

## Segurança específica de Supabase a validar antes de implementar

- Não basear autorização em user_metadata; é editável pelo usuário. Claims persistidas em tokens também podem ficar antigas até refresh.
- Revogar refresh tokens não invalida imediatamente o JWT já emitido. Se o produto exigir bloqueio imediato, especificar checks atuais para operações sensíveis ou aceitar uma janela documentada.
- Acesso a tabela exposta pela Data API exige grants e RLS coerentes; RLS regula linhas, não substitui a verificação de exposição/grants.
- View, RPC e função privilegiada precisam de revisão de invoker/definer, search_path, EXECUTE e exposição a anon/authenticated.

Referências oficiais: [Supabase security](https://supabase.com/docs/guides/security), [User management](https://supabase.com/docs/guides/auth/managing-user-data), [User sessions](https://supabase.com/docs/guides/auth/sessions), [RLS](https://supabase.com/docs/guides/database/postgres/row-level-security) e [Data API security](https://supabase.com/docs/guides/api/securing-your-api).

## Critérios para RQ de bootstrap técnico

- Usar somente dados sintéticos locais; nenhum acesso remoto a produção ou credencial de produção em CI.
- .env.example contém nomes/documentação de variáveis, não valores secretos; .gitignore bloqueia arquivos locais de segredo.
- Browser recebe somente chaves destinadas a cliente; scanner/revisão do bundle não encontra service-role key, token administrativo ou chave paga.
- Local Supabase pode iniciar/resetar só sob comando explicitamente local; não criar schema ou política de produto durante bootstrap.
- Sem allowlist/Auth real, não alegar conta segura; bootstrap de frontend pode usar shell vazio ou dados mock somente se identificados como tal.
- Migrations, seeds e testes só atuam no ambiente LOCAL; guarda de ambiente falha em target não local.

### Fechamento limitado para RQ-002

Este recorte é suficiente para especificar o shell técnico sem usuário, dados de produto ou segredo: instalação/compilação, checagem de bundle, ambiente local e guarda contra target remoto. Não fecha Auth, allowlist, revogação de sessões, autorização admin, grants, RLS, política de produção ou tratamento de fila offline. Essas áreas ficam fora do RQ-002 e continuam exigindo SPECs/decisões próprias.

## Critério de conclusão

Inventário por ativo/ator/operação fechado para cada RQ; matriz em SPEC-006 sem lacunas nas ações afetadas; controles ligados a risco e teste; dependências de auth, revogação e RLS documentadas; comportamento Supabase conferido contra versão/config usada. Toda exceção recebe justificativa explícita. Nenhum schema de produto antes do modelo/permissões.
