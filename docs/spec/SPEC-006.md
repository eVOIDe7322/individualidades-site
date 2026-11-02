# SPEC-006 — Permissões

Scope: CORE. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Membership/permissões pertencem ao Core e valem para toda Sheet, independentemente de RPG. Regras específicas podem restringir dados internos sem substituir autorização central; system_id não concede acesso.

Status: DRAFT — matriz conceitual parcial; células sem decisão não autorizam implementação.

## Objetivo

Definir autorização por recurso e operação, com enforcement confiável e testes negativos.

## Matriz conceitual do primeiro fluxo

### Auditoria administrativa de acesso

CORE-AUDIT-001 limita a leitura da trilha do RQ-003 a operador externo autenticado em contexto confiável; nenhum papel de ficha ou System Admin ganha leitura por implicação. Em 2026-10-27 foram aprovados envelope semântico, eventos de mutações concluídas, atomicidade quando alteração e evento estão no mesmo banco, remoção aos 90 dias e ausência de DML do browser. Mecanismo físico da credencial e grants são entregáveis técnicos do RQ. Ver [recorte e limites](../core/ACCESS_READINESS.md).

| Operação administrativa no RQ-003 | Usuário autenticado sem papel | System Admin persistido | Operador externo autenticado | Anônimo/browser não confiável |
| --- | --- | --- | --- | --- |
| Gerir allowlist, convites e estado ACTIVE/DISABLED | negado | permitido no servidor | sem acesso pelo papel de operador de auditoria | negado |
| Conceder/revogar/recuperar primeiro System Admin | negado | negado pelo próprio papel | permitido por procedimento one-shot, user_id existente confirmado e guarda de projeto/ambiente | negado |
| Ler eventos CORE-AUDIT-001 | negado | negado | permitido, limitado ao ambiente autorizado | negado |
| Inserir/alterar/apagar eventos diretamente | negado | negado | somente pelo caminho confiável da operação; sem DML arbitrário | negado |

Esta matriz é específica do RQ-003. Não concede a System Admin acesso automático a Sheets, bibliotecas privadas ou membership; não resolve a matriz mais ampla de DECISION-001–005/017 nem os demais itens de auditoria da DECISION-013.

Todas as permissões de ficha pressupõem identidade autenticada e acesso ao app/estado da conta válidos. Uma sessão válida de compartilhamento é ator distinto de anônimo sem concessão; sua política permanece em SPEC-007/DECISION-017.

| Recurso/operação em ficha ACTIVE | Usuário autorizado no app, sem vínculo | Owner | Editor | Viewer | Sem vínculo/sessão válida | System Admin sem membership |
| --- | --- | --- | --- | --- | --- |
| Consultar ficha ACTIVE | negado sem associação | permitido | permitido | permitido | negado | conforme ação administrativa autorizada |
| Alterar campos da ficha | negado sem associação | permitido | permitido | negado | negado | sem acesso automático por papel de membro |
| Ler instância ativa de condição | negado sem associação | permitido | permitido | permitido | negado sem concessão; link válido segue grant/DECISION-017 | sem leitura automática |
| Acrescentar/editar/encerrar instância ativa de condição | negado sem associação | permitido | permitido | negado | negado sem concessão; permissão de escrita por link ainda pendente | sem escrita automática |
| Excluir ficha | negado sem associação | permitido conforme CHAR-002 | negado | negado | negado | conforme política administrativa futura |
| Criar ficha a partir de template | permitido após validação server-side de conta ACTIVE, `can_access_app`, concessão explícita ao Template e versão disponível/compatível; cria Owner para o solicitante | não aplicável antes da criação | não aplicável antes da criação | não aplicável antes da criação | negado | somente sob ação administrativa especificada e com Owner(s) alvo explícitos; admin não recebe membership (CHAR-006) |
| Gerir membership Editor/Viewer | negado sem associação | permitido: listar membros e adicionar/trocar/remover contas ativas e autorizadas, sem alterar Owner ou o próprio vínculo (RQ-022) | negado | negado | negado | CORE-SHARE-005; links e Owner permanecem pendentes |
| Gerir link de compartilhamento | negado sem associação | DECISION-REQUIRED | DECISION-REQUIRED | negado | negado | SPEC-007; DECISION-003/017 |

“Pendente” é deliberado: permissões não previstas não são inferidas. A criação usa autorização de app porque o ator ainda não tem papel naquela ficha; só depois da criação aplicam-se papéis de membro. Template elegível e Owner(s) iniciais são definidos por TEMPLATE-004/CHAR-006. RQ-022 fecha apenas a gestão de Editor/Viewer por Owner; DECISION-001/002 sobre Owners e DECISION-017 sobre links continuam governando os demais fluxos.

Instâncias ativas de condição são dados da ficha e herdam SELECT/UPDATE do papel em CHAR-002; suas operações preservam outros registros (COND-001/002; UX-005). Uma definição privada da qual a instância se originou permanece sob a autorização da biblioteca do criador (CONTENT-002/003; SEC-007). Ler a instância não concede acesso à definição privada original nem à biblioteca privada. Permissões de link e catálogo oficial seguem SPEC-007/009, sem fechamento nesta matriz.

## Matriz para recursos e estados ainda não fechados

| Recurso/operação | Owner | Editor | Viewer | Sessão de link válida | System Admin sem membership | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| Consultar ficha TRASHED | ? | ? | ? | ? | ação administrativa a especificar | DECISION-004/005 |
| Restaurar ficha TRASHED | ? | ? | N | ? | conforme operação administrativa explícita | DECISION-004/005 |
| Alterar ficha TRASHED | ? | ? | N | ? | sem acesso geral implícito | DECISION-004/005 |
| Excluir permanentemente | A como capacidade Owner, sujeito ao fluxo de confirmação | N | N | N | conforme administração explícita | TRASH-003/004; auditoria em DECISION-013/031 |
| Gerir outro Owner/membros | ? | ? | N | N | ? | DECISION-001–003 |
| Ler biblioteca privada alheia | N | N | N | N | ? sem exceção explícita | CONTENT-002; SECURITY |
| Ler instância de conteúdo na ficha | conforme acesso de leitura à ficha | conforme acesso de leitura à ficha | conforme acesso de leitura à ficha | conforme regra do link | só com autorização administrativa explícita | CONTENT-003; SPEC-007 |
| Ler histórico/revisões da ficha | A | A | N | A somente quando o papel efetivo do link for Editor ou Owner; caso contrário N; elegibilidade do link continua em SPEC-007 | N sem membership ou autorização administrativa explícita | CORE-HISTORY-004; VERSION-002/003; SPEC-012 |
| Criar/publicar conteúdo oficial fora do ciclo de Template | N como privilégio de ficha | N como privilégio de ficha | N | N | conforme governança do conteúdo oficial | DECISION-021; SPEC-009 |
| Criar/gerir versões de Template | N sem autoria | N sem autoria | N sem autoria | N | N sem autoria implícita | somente autor designado do Template; DECISION-062 |

`A` e `N` só devem ser usados quando suportados por regra fechada. `?` significa DECISION-REQUIRED e bloqueia a operação/capacidade correspondente; “conforme autorização explícita” não cria privilégio padrão nem esclarece elegibilidade.

## Requisitos transversais

- Toda permissão relevante é validada server-side; RLS protege dados privados (SEC-001–003).
- `owner_id` deve ser validado no banco onde aplicável; admin não vira automaticamente Owner.
- Conteúdo privado do criador não fica acessível por associação à ficha (CONTENT-002/003).
- Cenários negativos são obrigatórios para membro inexistente, usuário anônimo, conta desabilitada e acesso cruzado entre usuários.
- Cada gravação valida o ator e a revisão atual no servidor; uma sessão anteriormente válida não supera revogação/estado atual (SEC-010/015; DECISION-030).

## Entradas

CHAR-001–005, ACCESS-001–003, CONTENT-001–003, TRASH-001–004, SEC-001–016; decisões 001–005, 013, 017–020, 022, 030, 034; SPEC-004/005/007/010/012/014.

## Critério de conclusão

Para cada entidade/ação do RQ alvo, nenhuma célula relevante permanece pendente; políticas e testes de acesso permitido e negado são revisáveis; operações administrativas têm autoridade explícita; link válido, sessão revogada, ficha TRASHED e snapshot privado têm casos separados. A matriz pode continuar parcial para capacidades fora do RQ, sem que `?` seja interpretado como acesso permitido.

## Recorte RQ-005 fechado

A matriz de catálogo e criação está em [SHEET_CREATION_CONTRACT](../core/SHEET_CREATION_CONTRACT.md). A concessão de uso é explícita mesmo para autor/System Admin; membership em uma Sheet não concede Template. Retirada/revogação de uso bloqueia criação nova, preservando o acesso já autorizado à Sheet existente. Gestão autoral, transferência e compartilhamento ficam fora do recorte.
