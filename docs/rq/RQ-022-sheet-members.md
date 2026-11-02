# RQ-022 — Gestão de membros da ficha

Scope: CORE. Estado: REVIEW. Membership and invitation/share handoff are integrated in the active workspace; the worktree also contains unrelated in-progress RQ-014–021 changes.

## Objetivo

Permitir que o Owner gerencie os acessos individuais à Sheet, independentemente do RPG. Esta entrega cobre membership de contas existentes; não implementa link público, convite, transferência de Owner, saída do Owner ou operações sobre ficha na lixeira.

## Decisão parcial de autorização

Em 2026-11-01, para este recorte, o Owner ativo pode adicionar uma conta já ativa e autorizada à plataforma como Editor ou Leitor, trocar esses dois papéis e remover membros que não sejam Owner. Editor, Leitor, System Admin sem membership e usuário sem vínculo não gerenciam membros. Não é possível modificar/remover Owner nem alterar o próprio membership. A aplicação revalida identidade, estado e allowlist no servidor. Erros de email sem conta elegível são genéricos.

Esta delimitação fecha somente autoridade para gerir Editor/Leitor (parcial de DECISION-003); não fecha autoridade de link público nem gestão de Owners. O Owner só adiciona contas já autorizadas e ativas. O convite administrativo para autorizar uma conta na plataforma é um fluxo separado de RQ-003; membership não cria nem convida contas e não há busca de diretório ou exposição global de emails.

## Critérios

- Owner pode listar a composição da membership da Sheet ACTIVE e ver email/papel de cada membro.
- Owner pode adicionar conta existente e elegível como EDITOR ou VIEWER, alterar papel entre esses dois e remover membro não-Owner.
- Tentativas por outros papéis, sem conta ativa/allowlist, em ficha indisponível, ou dirigidas a Owner são recusadas server-side sem enumerar contas.
- Mutações de membership são serializadas por Sheet e não permitem DML direto pelo browser.
- A UI do Core oferece diálogo de compartilhamento com leitura de membros, adição, mudança de papel e confirmação inline de remoção. O diálogo explica que um convite de plataforma precisa ser aceito e concluído antes de adicionar a pessoa; o convite não cria membership automaticamente.
- O diálogo de compartilhamento informa que contas novas precisam ser convidadas pela Administração antes de receber membership na ficha.

## Fora do escopo / gates

- Links públicos, aceite de convites de compartilhamento e política de allowlist versus link: SPEC-007 e DECISION-017. Convites administrativos da plataforma permanecem no fluxo separado de RQ-003.
- Adicionar, remover, transferir ou sair como Owner: DECISION-001/002.
- Gerenciar membership por Editor: permanece negado neste recorte; não generaliza para links.
- Membership e histórico de Sheet não são alterados por regra de sistema RPG.

## Verificação LOCAL

Migration declarativa gerada, revisada e aplicada apenas ao Supabase LOCAL sem reset em 2026-11-01; as permissões `CREATE` foram concedidas temporariamente e revogadas após transferir funções ao papel interno `sheet_api`. Tipos DB foram regenerados do banco local; o adaptador local mantém nulabilidade de argumentos mutuamente exclusivos que o gerador tipa como strings obrigatórias. `pnpm test:rq003:auth` confirmou no Mailpit local o convite real da Edge Function, o token de confirmação e a sessão autorizada. `node scripts/test-rq022-sheet-members-local.mjs` passou na fixture isolada: tela de convite negada a Owner sem papel administrativo; System Admin envia o formulário sem ganhar membership implícita; usuário sem vínculo, System Admin sem vínculo e ficha indisponível são negados; Owner adiciona Editor, muda para Leitor e remove; Editor/Leitor não conseguem listar ou alterar membership e não veem Compartilhar; a remoção revoga acesso; allowlist revogada invalida sessão antiga e impede reentrada; Owner não altera/remove seu próprio membership; adições, mudanças de papel e remoções concorrentes completam sem membership duplicada ou perdida. A fixture foi removida; dados locais de uso preservados. Uma tentativa da suíte maior `pnpm test:rq005` parou numa asserção não relacionada em `training_formatting.test.sql` (teste 4: contagem desconhecida de compras); esta falha fica registrada separadamente do escopo RQ-022. Nenhum ambiente remoto foi alvo. Links, gestão/transferência de Owner e outros recortes seguem os gates listados acima.
