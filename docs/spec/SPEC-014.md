# SPEC-014 — Segurança

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Auth, RLS geral, sessões, auditoria e segredos são Core. Integridade entre sistema/template/conteúdo e validação específica server-side complementam a proteção; filtro de UI não autoriza acesso. Casos negativos devem cobrir sistema cruzado.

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

## Classes de controle

| Classe | Status | Como usar nesta SPEC |
| --- | --- | --- |
| SEC-001–009 | Regras mínimas aceitas pelo contexto do produto | Requisitos obrigatórios. Implementação precisa evidência; não podem ser relaxados por conveniência. |
| SEC-010–020 | Controles propostos em SECURITY.md | Baseline técnica para avaliação; virar requisito de capacidade quando aprovado no SPEC/RQ correspondente. Não inventar política de produto a partir deles. |
| Decisões abertas | DECISION-REQUIRED em OPEN_DECISIONS | Bloqueiam apenas operações/capacidades cujo comportamento afetam. Recomendações não autorizam implementação. |

Nenhuma política RLS ou permissão admin é especificada aqui. Para cada RQ, a matriz de SPEC-006 precisa estar fechada nas ações que ele altera; teste de segurança verifica grant, RLS, função/view/API e acesso derivado, não apenas a interface.

## Fronteiras de confiança

- Browser, query string, texto de formulário, user_metadata e arquivos locais são entradas não confiáveis.
- Email de allowlist só autoriza após autenticação e correspondência conforme DECISION-018; não é chave persistente de propriedade.
- Supabase Auth autentica; autorização de app, estado da conta, membership da ficha e papel de admin são capacidades distintas.
- Data API/RPC deve ser protegida por RLS/grants quando exposta; Edge Functions validam identidade e autorização antes de usar capacidade privilegiada.
- Service role/secret key não chega ao frontend. Nenhuma API paga é chamada diretamente do browser.
- Admin não é membro/Owner por implicação. Cada operação administrativa precisa de regra e auditoria explícitas.
- Cache IndexedDB é dado no dispositivo do usuário; não é fonte de autorização e não pode forçar sincronização após revogação.

## Matriz de controles e evidência por capacidade

| Capacidade | Ameaças/testes negativos mínimos | Evidência de conclusão |
| --- | --- | --- |
| Auth, allowlist e conta | usuário sem allowlist; email não verificado; conta DISABLED com token antigo; papel/claim adulterado | Auth Hook/fluxo testado em LOCAL, operação Data API/RPC/Edge negada e decisão de janela de revogação documentada |
| Fichas e membership | usuário sem vínculo; Viewer tentando UPDATE; Editor tentando DELETE; troca de ficha/user_id; admin sem membership | matriz SPEC-006 aplicada em pgTAP/integração; teste de leitura e escrita cruzada |
| Template e conteúdo oficial | usuário não admin tenta publicar; cliente forja autor/estado/versão; retirar versão usada por ficha existente | autorização server-side, proveniência e integridade de versão testadas |
| Conteúdo privado e snapshot | segundo usuário consulta biblioteca por ID, SELECT, JOIN, RPC, Edge, busca ou snapshot | RLS e API com cenários positivos/negativos; snapshot lido sem revelar origem privada |
| Compartilhamento | link inexistente, expirado, revogado, senha incorreta, tentativa repetida, membro removido; ficha em lixeira | validação server-side, sessão escopada, revogação, limites e logs sem segredo |
| Autosave/offline | token antigo, alteração de identidade, fila replay, revisão obsoleta, storage indisponível | casos de dois clientes, retry/idempotência, fila durável sob DECISION-038 e autorização revalidada |
| Admin/operação privilegiada | usuário comum chama endpoint/RPC; ator forja papel, origem ou alvo; repetição de operação destrutiva | validação server-side, escopo mínimo e registro de auditoria sem dados sensíveis |
| Ambiente/entrega | pipeline tenta atingir produção; chave privada no bundle/log/commit | guardas locais, build scan e configuração CI sem credencial real; nenhuma suíte de teste aponta a produção |

Testes devem verificar falhas seguras e mensagens que não exponham se um recurso privado existe quando isso puder revelar dados. Os níveis exatos (unitário, pgTAP, integração, E2E) são definidos por SPEC-018 e RQ.

## Segurança específica de Supabase a validar antes de implementar

- Autorizar com dois controles em objetos acessíveis pela Data API: grants permitem que o papel acesse objeto/operação; RLS limita as linhas. Ambos devem ser revisados para tabela, view e função exposta. A ausência de RLS em tabela exposta e alcançável por grants pode expor linhas; RLS não substitui grants.
- RLS não é aplicada automaticamente a funções RPC. Restringir `EXECUTE`, validar autorização no corpo da função e revisar `SECURITY DEFINER`; views precisam ser verificadas por possível bypass e configuradas com contexto invoker quando apropriado.
- Não basear autorização em `user_metadata`; é editável pelo usuário. Claims persistidas em tokens também podem ficar antigas até refresh.
- Revogar refresh tokens não invalida imediatamente o JWT já emitido. Se o produto exigir bloqueio imediato, especificar checks atuais para operações sensíveis ou aceitar uma janela documentada.
- Esquemas e objetos expostos precisam de allowlist técnica clara; default privileges não devem conceder acesso inadvertido a novos objetos.
- View, RPC e função privilegiada precisam de revisão de invoker/definer, `search_path`, `EXECUTE` e exposição a `anon`/`authenticated`. Helper usado por RLS também precisa grants adequados para que a policy funcione.

Referências oficiais consultadas em 2026-10-24: [Supabase security](https://supabase.com/docs/guides/security), [User management](https://supabase.com/docs/guides/auth/managing-user-data), [User sessions](https://supabase.com/docs/guides/auth/sessions), [RLS](https://supabase.com/docs/guides/database/postgres/row-level-security), [Data API security](https://supabase.com/docs/guides/api/securing-your-api) e [Views](https://supabase.com/docs/guides/database/views). Revalidar versão/plano/configuração antes de copiar mecanismos para o produto.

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

Para cada RQ: inventário de ativos/atores/operações e abuse cases concluído; matriz SPEC-006 sem lacuna nas ações afetadas; SEC-IDs classificados como requisito ou controle proposto; grants/RLS/Views/RPC/Edge avaliados na superfície real; casos negativos e evidências de LOCAL definidos; segredos e logs verificados; dependências de Auth/revogação/IndexedDB documentadas; comportamento Supabase conferido contra versão/config usada. Toda exceção recebe justificativa explícita. Nenhum schema de produto antes do domínio/permissões.
