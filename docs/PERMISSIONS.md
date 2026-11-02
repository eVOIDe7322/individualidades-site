# Permissões

Scope: CORE para membership, papéis e compartilhamento. As mesmas permissões operam por sheet_id em qualquer RpgSystem; system_id não concede acesso. Dados internos de módulo podem adicionar restrições, nunca substituir autorização central. Casos com condições ou catálogo de Individualidades são aplicações específicas.

Status: matriz **parcial**; não implementar RLS complexa antes de fechar SPEC-006. A, N e ? significam autorizado, negado e DECISION-REQUIRED. A autorização considera identidade, estado da conta, allowlist quando aplicável, vínculo/concessão, estado do recurso e ação; A não dispensa essas precondições. `?` nunca autoriza acesso por padrão.

## Ficha ACTIVE

| Papel | SELECT | INSERT ficha | UPDATE conteúdo | DELETE lógico/permanente | Gerir membros/links |
| --- | --- | --- | --- | --- | --- |
| OWNER | A | Apenas via template autorizado | A | A | A para membership Editor/Viewer de conta ativa (RQ-022); Owner e links continuam pendentes |
| EDITOR | A | Apenas via template autorizado | A | N | N neste recorte; autoridade sobre links pendente |
| VIEWER | A | Apenas via template autorizado | N | N | N |
| Sessão de link/anônimo | ? | N | ? | N | N |
| System Admin sem membership | ? | ? | ? | A no painel conforme política | ? |

Para ficha ACTIVE, a leitura/edição/exclusão das células definidas por CHAR-002 aplicam-se somente a membros autorizados. A criação via template é uma operação separada, autorizada pelo acesso ao app e regras TEMPLATE; não é derivada de papel em outra ficha. Uma sessão válida de link é distinta de usuário anônimo sem concessão e fica pendente de DECISION-017/SPEC-007.

### Condições ativas

- Ler uma instância ativa de condição na ficha segue SELECT da ficha: OWNER, EDITOR e VIEWER autorizados; pessoa sem vínculo/concessão não lê.
- Acrescentar, editar ou encerrar/remover uma instância segue UPDATE da ficha: OWNER e EDITOR autorizados; VIEWER negado. Cada operação preserva as outras instâncias (COND-001/002; CHAR-002; UX-005).
- Uma sessão de link válida ainda depende do grant e escopo definidos em DECISION-017/SPEC-007; não presumir se pode ler ou alterar condição.
- Uma definição de condição customizada na biblioteca privada segue as permissões do criador, não as da ficha. Inserir essa definição em ficha compartilhada gera uma instância/snapshot no escopo da ficha; o membro não obtém acesso à biblioteca de origem (CONTENT-002/003; COND-001).
- Definições oficiais seguem a política geral de catálogo oficial; a leitura por usuário não admin continua pendente em SPEC-009. Não inferir que o usuário possa editar/publicar a definição por poder aplicar uma instância.

Criar ficha é capacidade de usuário autorizado com template, não privilégio derivado do papel numa outra ficha. Membership inicial vem do fluxo de criação; convite ainda não existe. RQ-022 permite somente ao Owner gerir memberships Editor/Viewer de contas ativas. Gestão/saída de Owner e compartilhamento por link continuam pendentes (DECISION-001/002/017).

## Entidades privadas

| Entidade / ator | SELECT | INSERT | UPDATE | DELETE |
| --- | --- | --- | --- | --- |
| Biblioteca privada / criador | A | A com user_id próprio | A sem transferir dono indevidamente | A |
| Biblioteca privada / outro usuário | N | N no escopo alheio | N | N |
| Biblioteca privada / anônimo | N | N | N | N |
| Biblioteca privada / admin | ? sem exceção implícita | ? | ? | ? |
| Snapshot da ficha / membro | Conforme SELECT ficha | Conforme edição ficha | Conforme edição ficha | Conforme edição ficha |
| Instância de condição ativa / membro | Conforme SELECT ficha | Conforme edição ficha | Conforme edição ficha | Conforme edição ficha |
| Definição privada de condição / criador | A | A com user_id próprio | A sem transferir dono indevidamente | A |
| Definição privada de condição / outro usuário | N | N | N | N |
| Histórico / membro | ? | Gerado por operação autorizada | ? | Retenção/política |
| Allowlist / não admin | N para listar outros | N | N | N |
| Diretório de acesso / System Admin ativo | A, somente projeção mínima do estado de autorização/conta/convite | N | N | N |
| Conteúdo oficial / não admin | Política catálogo pendente | N | N | N |

Dados privados não recebem exceção de leitura administrativa por inferência. Admin pode administrar conteúdo oficial e contas conforme SPEC-004/009/014.
Ficha TRASHED, restauração, leitura de histórico, convites, links e autoria após desativação exigem matriz própria. Para biblioteca privada alheia, o acesso é N para qualquer pessoa sem regra explícita; admin não recebe exceção automática. A instância na ficha segue o acesso à própria ficha e não expõe sua biblioteca de origem (CONTENT-002/003).
Toda tabela futura privada terá grants e RLS SELECT/INSERT/UPDATE/DELETE com cenários positivos e negativos. Constraints e operações privilegiadas também devem impedir mudança indevida de user_id, membership e revisão.

## RQ-008 — habilidades oficiais

| Ator | Catálogo administrativo e publicação | Fichas e biblioteca privada |
| --- | --- | --- |
| System Admin ativo e autorizado | Consulta e publica versões de habilidades básicas/escolhíveis de Individualidades sem ter Sheet | Sem acesso implícito a fichas ou bibliotecas alheias |
| Owner/Editor sem System Admin | Não publica conteúdo oficial | Permissões de Sheet preservadas |
| Viewer, anônimo, cargo revogado, conta/allowlist inativa | Não publica | Regras vigentes permanecem |

O servidor consulta o cargo persistido e revalida após locks. user_metadata não concede o cargo. Não há atribuição automática de System Admin nesta mudança.
