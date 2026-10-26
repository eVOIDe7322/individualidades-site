# SPEC-010 — Conteúdo personalizado

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

CustomContent tem owner_id e system_id; inserção exige mesmo sistema da Sheet e gera SheetContentSnapshot isolado. Modelo/validação/editores do conteúdo específico pertencem ao módulo; biblioteca genérica filtra sistema sem ampliar acesso.

Status: DRAFT — fronteiras de privacidade e snapshot explícitas; atualização entre origem/instância e autoria ainda pendentes.

## Objetivo

Especificar o ciclo de conteúdo criado pela pessoa usuária em biblioteca privada e sua inclusão como instância isolada em ficha compartilhada, sem vazar a biblioteca de origem ou propagar alterações silenciosamente.

## Conceitos e fronteiras

| Conceito | Definição operacional | Regra |
| --- | --- | --- |
| Definição privada | Conteúdo personalizado criado por uma pessoa e pertencente exclusivamente à identidade persistente (`user_id`) criadora. | CONTENT-002 |
| Biblioteca privada | Conjunto de definições privadas que somente a pessoa criadora pode listar/consultar por acesso normal. | CONTENT-002; SECURITY-007 |
| Instância na ficha | Snapshot independente criado quando uma definição privada é adicionada a uma ficha. | CONTENT-003 |
| Membro da ficha | Pode ver e editar a instância conforme permissão da ficha; não ganha acesso à definição nem à biblioteca do criador. | CONTENT-003/005; SPEC-006 |
| Editor de conteúdo | UI/validação base reaproveitável quando fizer sentido; contexto seleciona destino e autorização. | CONTENT-005 |

Origem privada e instância na ficha são recursos com fronteiras de autorização distintas. A instância carrega os dados necessários para seu uso na ficha, não uma permissão ou JOIN que resolva a definição privada a cada consulta. O produto ainda não define qual proveniência mínima deve ser retida para identificação, auditoria ou atualização futura.

## Operações e invariantes

| Operação | Resultado/invariante | Ator conhecido | Lacuna que não pode ser inferida |
| --- | --- | --- | --- |
| Criar definição privada | Registrar conteúdo sob o criador autenticado; `owner_id` deve corresponder a `auth.uid()` no banco | Criador | Categorias/campos disponíveis dependem de SPEC-009/011 e dos RQs |
| Listar/consultar biblioteca | Retornar somente definições da própria pessoa; SELECT alheio e anônimo negado | Criador | Exceção administrativa não está aprovada |
| Editar definição privada | Alterar somente origem própria; não altera instâncias existentes silenciosamente | Criador | Histórico/versionamento da biblioteca e conflito de edição não especificados |
| Excluir definição privada | Exclusão da origem não deve ser confundida com apagar instâncias já contidas nas fichas | Criador, para origem própria | Retenção, restauração e vínculo de origem após exclusão ainda não especificados |
| Adicionar a ficha | Criar instância/snapshot no escopo da ficha; validar permissão de edição da ficha no servidor | Membro com permissão de edição | Categorias suportadas e detalhes de autoria/proveniência pendem de RQ/SPEC-006/012 |
| Ler instância | Visível a quem tem leitura da ficha; não consultar biblioteca privada do criador | Membro/link conforme política da ficha | Visibilidade via link depende de DECISION-017 |
| Editar instância | Mudança pertence ao contexto da ficha e não escreve de volta na origem privada | Membro com permissão de edição da ficha | Autoria e resolução de conflito seguem SPEC-012/013 |
| Atualizar instância a partir da origem | Não há operação implícita | Ainda não definido | DECISION-037: autoridade, escopo, diff/overwrite e rastreio |

## Fluxo conceitual

1. Pessoa autenticada cria/edita conteúdo na sua biblioteca privada.
2. Ao adicionar a uma ficha, o servidor valida identidade, autorização atual e permissão de edição da ficha.
3. A operação grava uma instância independente dentro da ficha e sua autoria/proveniência definidas para a capacidade.
4. Membros acessam a instância pela autorização da ficha; consultas não atravessam para a biblioteca de origem.
5. Alterações na origem não propagam. Qualquer atualização futura da instância exige ação explícita e política aprovada.

Não define formato físico, se snapshot é JSON ou relacional, operação atômica/RPC, campos obrigatórios ou se origem permanece referenciada; isso aguarda SPEC-003/012/015/016 e o RQ correspondente.

## Matriz de privacidade mínima

| Ator/ação | Biblioteca privada própria | Biblioteca privada alheia | Instância da ficha com acesso de leitura | Instância sem acesso à ficha |
| --- | --- | --- | --- | --- |
| Criador | Ler/editar/excluir própria, sujeito à especificação da operação | N | Conforme acesso à ficha | N |
| Outro usuário | N sobre a origem alheia | N | Ler conforme membership/link aprovado | N |
| Anônimo sem concessão | N | N | N | N |
| System Admin | Sem exceção automática; política explícita necessária | Sem exceção automática | Conforme operação administrativa explícita | N |

Acesso à ficha não transforma vínculo à instância em acesso à biblioteca. Uma query ou view que retorne campos da definição alheia por JOIN indireto viola CONTENT-002, ainda que a UI oculte a fonte.

## Entradas

CONTENT-002–005; SECURITY-001/002/003/007/009/012; [CONTENT_MODEL](../CONTENT_MODEL.md); [PERMISSIONS](../PERMISSIONS.md); SPEC-006/009/011/012/013/014/015/016; comentários Penpot relevantes e proveniência em [SOURCES](../SOURCES.md).

## Casos de aceite futuros

- Criador lista, lê e altera somente conteúdo da própria biblioteca; outros usuários e anônimos não listam, consultam nem alteram a origem.
- Tentativa de falsificar `owner_id` no cliente não transfere autoria.
- Adicionar à ficha cria instância visível aos membros com permissão, sem retorno dos dados da biblioteca privada em SELECT/JOIN/RPC/Edge.
- Editar instância não modifica a origem; editar origem não modifica instâncias existentes.
- Remover associação/acesso à ficha impede leitura posterior da instância conforme política de autorização, sem alegar apagamento de dados já baixados.
- Administração não recebe leitura da biblioteca alheia sem regra explícita.
- Testes negativos cobrem acesso cruzado, IDOR, UPDATE/DELETE forjados, sessão anônima e consulta indireta por associação à ficha.

## Dependências e critério de conclusão

Dependências: SPEC-006/009/011/012/013/014/015/016. Para cada categoria do RQ, fechar os dados da instância, proveniência mínima, operações e autoria; comprovar isolação por RLS e casos negativos; distinguir origem e instância em contratos/UI; definir tratamento de exclusão da origem que afete a capacidade. DECISION-037 precisa ser fechada somente se o RQ incluir atualização explícita entre origem e instância; a capacidade básica não pode implementá-la por inferência.
