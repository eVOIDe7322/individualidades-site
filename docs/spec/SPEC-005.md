# SPEC-005 — Sheets

Scope: CORE. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Sheet é arquivo genérico com system_id/template_id/template_version e tipo definido pelo módulo. Seções abaixo sobre personagem, campanha, nível ou atributos descrevem somente Individualidades. Dashboard genérico não presume personagem ou nível.

Status: DRAFT — autoria inicial e políticas conceituais de proveniência/armazenamento definidas; estados, campos, autorização completa e protocolo de gravação ainda limitam implementação.

## Objetivo

Definir o ciclo de uma ficha como arquivo versionado, criado somente a partir de template e acessível conforme associação e papel.

## Ciclo no primeiro fluxo proposto

`template version selecionada → ficha ACTIVE criada → membros autorizados consultam/alteram campos permitidos → alterações persistidas com revisão e autoria`.

`ACTIVE` e `TRASHED` são estados principais; não há arquivamento (CHAR-005). Lixeira, restauração, expiração de 30 dias e exclusão permanente pertencem à especificação posterior do ciclo completo.

## Ciclo de vida conhecido

O ciclo abaixo registra transições de produto explicitamente mencionadas. A autorização detalhada de cada comando e os efeitos sobre links/membros permanecem em SPEC-006/007; não se deve tomar a tabela como matriz RLS aprovada.

| Estado atual | Comando/condição | Resultado conhecido | Regra / pendência |
| --- | --- | --- | --- |
| inexistente | Criar a partir de uma versão de template | Ficha ACTIVE vinculada à versão selecionada e com Owner(s) iniciais | TEMPLATE-001/002/004; CHAR-006; DECISION-024/036 |
| ACTIVE | Editar campo permitido | Mudança vinculada à autoria e revisão | CHAR-002, SAVE-002/004, VERSION-001; campos em SPEC-011/017 |
| ACTIVE | Exclusão comum | TRASHED, com `trashed_at`, `trash_expires_at` e `trashed_by`; expira após 30 dias | TRASH-001; acesso durante a lixeira em DECISION-004/005 |
| TRASHED antes da expiração | Restaurar | Retorna ao uso ativo | TRASH-002; autoridade e efeitos sobre links/membros ainda pendentes |
| ACTIVE ou TRASHED, conforme autoridade | Exclusão permanente | Remoção definitiva; registrar ator, horário e origem | TRASH-003/004; confirmação por nome e política de auditoria |
| TRASHED após expiração | Retenção de 30 dias encerrada | Exclusão permanente pelo ciclo automático de retenção | TRASH-001; detalhes de execução e preservação de auditoria em SPEC-014/015 |

O livro descreve o personagem como conteúdo RPG, enquanto o produto trata a ficha como arquivo colaborativo. Um arquivo contém a representação de um personagem compartilhada entre suas abas; isso não obriga que arquivo e personagem sejam uma única entidade física ou que cada aba seja uma entidade distinta.

## Comandos e limites conhecidos

| Comando conceitual | Invariante | O que ainda não fica decidido aqui |
| --- | --- | --- |
| Criar ficha | A origem é versão elegível e imutável de template; criação normal atribui Owner ao solicitante (CHAR-006) | Transação física e estado inicial tipado do módulo no RQ |
| Ler ficha | A pessoa precisa de uma concessão válida; membros sem papel ou usuários não autorizados não leem | Regras de link/anonymous e como a lixeira afeta leitura |
| Atualizar ficha | Só EDITOR/OWNER podem editar; gravação detecta revisão obsoleta e atribui ator | Campos finais, resolução de conflito, granularidade da revisão e protocolo de save |
| Mover para lixeira | OWNER pode excluir conforme regra de papel; exclusão comum tem retenção de 30 dias | Autoridade em ficha partilhada, acesso dos demais, estado de links e tratamento offline |
| Restaurar | Ficha pode ser restaurada antes de expirar | Quem restaura e como reativar links/membros |
| Excluir permanentemente | OWNER pode solicitar; admin pode operar pelo painel conforme regras administrativas; exigir confirmação digitando o nome apresentado em CAPS e registrar evento | Quem pode excluir estando TRASHED, validação Unicode/normalização, tombstone/auditoria e eventual recuperação |

Admin não se torna membro/OWNER por executar operação administrativa. “Pode operar” não equivale a uma concessão de leitura geral; uma operação privilegiada precisa de autorização server-side específica e auditável.

## Invariantes

- Uma ficha pode ter mais de um OWNER; não modelar `owner_id` único como toda a autorização (CHAR-001).
- OWNER edita e pode excluir; EDITOR edita e não pode excluir; VIEWER só visualiza (CHAR-002). Não acrescentar diferenças não especificadas (CHAR-003).
- Operação administrativa não torna automaticamente o admin OWNER (CHAR-004).
- A ficha guarda `template_id` e `template_version`; publicação posterior não altera ficha existente (TEMPLATE-002/003).
- Para Individualidades com `sheet_type = character`, a composição inicializa o nome do personagem pelo nome da Sheet; após criação, os nomes são independentes (CORE-SHEET-008 / DECISION-061).
- Mudanças têm autor e revisão; edição concorrente deve detectar revisão divergente, sem sobrescrever estado cegamente (SAVE-002/004, VERSION-001/002).
- Dados privados adicionados à ficha viram snapshot/instância; isso não concede acesso à biblioteca privada de origem (CONTENT-002/003).
- Nome e campanha são editáveis e compartilhados entre abas (PENPOT-001/002). Não reintroduzir Identidade/Objetivo de versões antigas.
- `TRASHED` é estado de ciclo de vida, não arquivamento; expiração por retenção e exclusão permanente são conceitos distintos da exclusão comum (CHAR-005, TRASH-001/003/004).
- A origem privada de conteúdo não é parte da autorização da ficha: a ficha guarda sua própria instância (CONTENT-003/004).

## Decisões ainda abertas

- DECISION-001/002/003: múltiplos Owners, saída/remoção do último Owner e autoridades de gestão de membros.
- DECISION-024: resolvida para os designs existentes; novos estados/capacidades exigem aprovação própria.
- DECISION-036: política conceitual resolvida; implementação de retenção e integridade fica no RQ de dados.
- DECISION-057: estratégia híbrida aprovada; agregados concretos e validações ainda dependem do RQ.
- DECISION-026: campo Objetivo em conflito entre fonte mecânica e comentário de remoção.
- DECISION-030: sincronização offline depois de revogação.
- DECISION-004/005: acesso, restauração e estado de links enquanto a ficha está TRASHED.
- DECISION-006: migração explícita entre versões de template, se vier a existir.
- DECISION-008: granularidade/retenção precisa do histórico de revisões.
- DECISION-013/031: auditoria de operações e normalização da confirmação destrutiva por nome.

## Cenários de aceite futuros

- Ficha só pode ser criada a partir de uma versão de template disponível e aprovada.
- Criação preserva a referência da versão selecionada mesmo após nova publicação.
- Operação administrativa não insere automaticamente o admin como OWNER nem concede leitura geral.
- Versão escolhida permanece registrada após novas publicações.
- Alteração aceita registra ator e revisão conforme protocolo de SPEC-012/013.
- Revisão desatualizada não substitui silenciosamente alteração concorrente.
- Usuário sem vínculo não descobre nem lê a ficha; editor não exclui; viewer não altera.
- Exclusão comum de ACTIVE encaminha ao estado TRASHED, preserva os metadados de retenção exigidos e não é chamada de arquivamento.
- Restauração antes da expiração retorna a ficha ao estado ativo apenas conforme a autoridade definida em SPEC-006.
- Conteúdo privado associado à ficha permanece uma instância isolada; consultar a ficha não permite consultar a biblioteca privada original.
- Exclusão permanente exige a confirmação exata definida para o nome exibido e registra executor, timestamp e origem; detalhes de normalização ficam bloqueados por DECISION-031.

## Limites

Esta SPEC é conceitual; não escolhe tabela/JSON, coluna ou RPC. Campos mecânicos, obrigatoriedade, validação e cálculos dependem do mapeamento do livro e comentários Penpot pertinentes. Ver [DOMAIN_MODEL](../DOMAIN_MODEL.md), [CONTENT_MODEL](../CONTENT_MODEL.md) e SPEC-011/015.

## Critério de conclusão

Modelo de estados e comandos fechado para a capacidade do RQ, com transições, atores, metadados e casos negativos rastreados; matriz de permissões concluída em SPEC-006; campos dentro do escopo verificados contra livro/Penpot; decisões bloqueadoras encerradas. Nenhum SQL/RLS deriva apenas deste mapa conceitual.

Operações administrativas em nome de terceiro exigem Owner(s) alvo explícitos (CHAR-006); permanecem fora do fluxo normal de criação do RQ-005. Isso não concede autoria ou acesso a Templates ao System Admin.
