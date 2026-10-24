# SPEC-001 — Escopo do primeiro fluxo de produto

Status: DRAFT — proposta para revisão; não aprova implementação ou release.

## Objetivo

Definir um primeiro fluxo vertical pequeno para orientar as próximas especificações. O limite de release continua pendente; este recorte serve para especificar a espinha dorsal do produto e o bootstrap, sem compromisso de que constitua o produto mínimo final.

## Recorte proposto

### Capacidades incluídas na especificação

1. Acesso de pessoas previamente autorizadas, sem cadastro público, por Google OAuth ou email/senha (AUTH-001, ACCESS-001).
2. Seleção de uma versão de template oficial para criar uma ficha; preservar `template_id` e `template_version`; não migrar fichas silenciosamente (TEMPLATE-001–003).
3. Consultar fichas ativas às quais a pessoa tem acesso e editar os campos cujo comportamento e origem estejam fechados.
4. Usar o nome do personagem e a campanha como textos editáveis e compartilhados entre abas (PENPOT-001/002).
5. Tratar o nível atual como entrada numérica editável conforme PENPOT-003.
6. Tratar as sete características como entradas manuais editáveis apenas no escopo indicado por PENPOT-003/008; automação de valores derivados permanece condicionada a SPEC de domínio e decisões de arredondamento.
7. Preservar autoria, associação de membros e revisão concorrente nas alterações (CHAR-001–004, SAVE-001–004, VERSION-001–003).

### Fora do primeiro fluxo proposto

Compartilhamento por link, gestão completa de membros, lixeira e restauração, exclusão permanente, biblioteca de conteúdo personalizado, catálogo completo do livro, execução de regras de mesa e integração com APIs pagas. Essas capacidades permanecem requisitos do produto e serão especificadas em seus próprios SPECs; ficam fora deste primeiro recorte para evitar apresentá-las como já especificadas.

Autosave e fila offline não são descartados do produto. O contrato e a política de conflito precisam ser especificados antes de qualquer RQ que persista edição de ficha; ver SPEC-013 e DECISION-030.

## Entradas

Contexto de produto §§10–20, 29–35 e 63–66; BUSINESS_RULES; OPEN_DECISIONS; comentários Penpot citados acima; SPEC-002/003/004/005/006/008/012/013/014/015/017/018. Proveniência em SOURCES.md.

## Saídas

- Escopo proposto por capacidade, com exclusões e gates.
- Lista de RQs de implementação somente depois das decisões bloqueadoras e dos SPECs relacionados estarem fechados.
- Referências rastreáveis entre requisito, regra, comentário Penpot, SPEC e testes futuros.

## Dependências

SPEC-002, SPEC-003, SPEC-004, SPEC-005, SPEC-006, SPEC-008, SPEC-012, SPEC-013, SPEC-014, SPEC-015, SPEC-017 e SPEC-018.

## Gates antes de implementar o fluxo

- DECISION-018: vínculo seguro entre identidade autenticada e autorização prévia.
- DECISION-019: provisionamento do primeiro administrador.
- DECISION-022: autoridade para aprovar/publicar template oficial e atribuir responsáveis.
- DECISION-034: papel(éis) OWNER inicial(is) ao criar ficha; admin executor não ganha ownership implícito.
- DECISION-026: conflito entre o Objetivo do livro e a remoção indicada pelo comentário Penpot; não recriar o campo nem mudar a regra silenciosamente.
- DECISION-030 e SPEC-013: revogação de acesso em presença de fila offline e comportamento de conflito.
- Confirmar requisitos funcionais dos campos de atributos antes de transformar anotação de design em cálculo automático.

## Critérios de conclusão

- Cada capacidade proposta tem regra, fonte e comportamento incluído/excluído identificados.
- Pendências bloqueadoras estão ligadas aos SPECs/RQs afetados, sem resolução implícita.
- Produto confirma ou revisa explicitamente o limite do primeiro release antes de chamá-lo de MVP.
- O RQ de cada capacidade só é escrito quando não houver decisão aberta que altere seu comportamento.
- Nenhum cálculo é classificado como automático sem indicação explícita de design/especificação e ficha CALC validada.

## Não-objetivos desta SPEC

Não escolher provedor de hosting, modelo físico de tabelas, arquitetura de tela final, inventário integral de conteúdo, fórmula ou política de produto ainda pendente.
