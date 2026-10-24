# SPEC-006 — Permissões

Status: DRAFT — matriz conceitual parcial; células sem decisão não autorizam implementação.

## Objetivo

Definir autorização por recurso e operação, com enforcement confiável e testes negativos.

## Matriz conceitual do primeiro fluxo

| Recurso/operação | Usuário com acesso ao app, ainda sem vínculo na ficha | Owner | Editor | Viewer | Anônimo/não autorizado | System Admin |
| --- | --- | --- | --- | --- | --- |
| Consultar ficha ACTIVE | negado sem associação | permitido | permitido | permitido | negado | conforme ação administrativa autorizada |
| Alterar campos da ficha | negado sem associação | permitido | permitido | negado | negado | sem acesso automático por papel de membro |
| Excluir ficha | negado sem associação | permitido conforme CHAR-002 | negado | negado | negado | conforme política administrativa futura |
| Criar ficha a partir de template | permitido após DECISION-022/034 e validação de `can_access_app` | não aplicável antes da criação | não aplicável antes da criação | não aplicável antes da criação | negado | somente sob operação administrativa especificada; sem ownership implícito |
| Gerir membros/compartilhar | negado sem associação | pendente: DECISION-001–003 | não definido | negado | negado | ação administrativa ainda a especificar |

“Pendente” é deliberado: permissões não previstas não são inferidas. A criação usa autorização de app porque o ator ainda não tem papel naquela ficha; só depois da criação aplicam-se papéis de membro. A operação só poderá ser implementada após definir template elegível e Owner(s) inicial(is). DECISION-001–003 continuam governando mudanças posteriores de membership.

## Requisitos transversais

- Toda permissão relevante é validada server-side; RLS protege dados privados (SEC-001–003).
- `owner_id` deve ser validado no banco onde aplicável; admin não vira automaticamente Owner.
- Conteúdo privado do criador não fica acessível por associação à ficha (CONTENT-001/002).
- Cenários negativos são obrigatórios para membro inexistente, usuário anônimo, conta desabilitada e acesso cruzado entre usuários.

## Entradas

CHAR-001–004, ACCESS-001–003, CONTENT-001/002, SEC-001–009; decisões 001–005 e 018/019/022; SPEC-004/005/010/014.

## Critério de conclusão

Para cada entidade/ação do RQ alvo, nenhuma célula relevante permanece pendente; políticas e testes de acesso permitido e negado são revisáveis; operações administrativas têm autoridade explícita.
