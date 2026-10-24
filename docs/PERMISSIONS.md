# Permissões

Status: matriz **parcial**; não implementar RLS complexa antes de fechar SPEC-006. A, N e ? significam autorizado, negado e DECISION-REQUIRED. A autorização considera conta/allowlist, vínculo, estado e ação; coluna A não dispensa essas precondições.

## Ficha ACTIVE

| Papel | SELECT | INSERT ficha | UPDATE conteúdo | DELETE lógico/permanente | Gerir membros/links |
| --- | --- | --- | --- | --- | --- |
| OWNER | A | Apenas via template autorizado | A | A | ? |
| EDITOR | A | Apenas via template autorizado | A | N | ? |
| VIEWER | A | Apenas via template autorizado | N | N | N |
| Sessão de link/anônimo | ? | N | ? | N | N |
| System Admin sem membership | ? | ? | ? | A no painel conforme política | ? |

Criar ficha é capacidade de usuário autorizado com template, não privilégio derivado do papel numa outra ficha. Papéis iniciais/convite e proteção do último owner ainda pendentes.
Não impor novas diferenças OWNER/EDITOR. “Colaboração normal” não define quem remove owner ou muda permissões.

## Entidades privadas

| Entidade / ator | SELECT | INSERT | UPDATE | DELETE |
| --- | --- | --- | --- | --- |
| Biblioteca privada / criador | A | A com user_id próprio | A sem transferir dono indevidamente | A |
| Biblioteca privada / outro usuário | N | N no escopo alheio | N | N |
| Biblioteca privada / anônimo | N | N | N | N |
| Biblioteca privada / admin | ? sem exceção implícita | ? | ? | ? |
| Snapshot da ficha / membro | Conforme SELECT ficha | Conforme edição ficha | Conforme edição ficha | Conforme edição ficha |
| Histórico / membro | ? | Gerado por operação autorizada | ? | Retenção/política |
| Allowlist / não admin | N para listar outros | N | N | N |
| Conteúdo oficial / não admin | Política catálogo pendente | N | N | N |

Dados privados não recebem exceção de leitura administrativa por inferência. Admin pode administrar conteúdo oficial e contas conforme SPEC-004/009/014.
Ficha TRASHED, restauração, leitura de histórico, convites, links e autoria após desativação exigem matriz própria.
Toda tabela futura privada terá grants e RLS SELECT/INSERT/UPDATE/DELETE com cenários positivos e negativos. Constraints e operações privilegiadas também devem impedir mudança indevida de user_id, membership e revisão.
