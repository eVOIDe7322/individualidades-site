# SPEC-001 — Escopo do primeiro fluxo de produto

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

O fluxo candidato agora combina plataforma genérica e primeiro módulo. Nível, campanha e sete atributos são somente de Individualidades; dashboard identifica/filtra sistemas. Acrescentar system_id à seleção/criação e preservar origem completa.

Status: DRAFT — proposta para revisão; não aprova implementação ou release.

## Objetivo

Definir um primeiro fluxo vertical pequeno para orientar as próximas especificações. O limite de release continua pendente; este recorte serve para especificar a espinha dorsal do produto e o bootstrap, sem compromisso de que constitua o produto mínimo final.

## Mapa de capacidades do produto

Esta tabela distingue requisitos de produto já registrados da proposta de primeiro fluxo. “Fora da proposta” não significa removido do produto. “A especificar” significa que os invariantes conhecidos permanecem válidos, mas faltam comportamento, permissões ou critérios para um RQ. A coluna de primeiro fluxo é uma hipótese de trabalho, não aprovação de MVP.

| Capacidade | Regras / fonte | SPEC responsável | Relação com a proposta de primeiro fluxo | Estado / gate |
| --- | --- | --- | --- | --- |
| Identidade, autenticação e allowlist | AUTH-001–003; ACCESS-001; Produto §§10–11 | SPEC-004 | Candidata, condicionada | DECISION-018/019; sem cadastro público |
| Estados de conta e administração | ACCOUNT-001–002; ACCESS-002–004; Produto §§12–14 | SPEC-004/014 | A administração completa fica fora; estado da conta afeta acesso | DECISION-020; quotas pagas em DECISION-012 |
| Fichas, membros e papéis | CHAR-001–004; Produto §§15–16 | SPEC-005/006 | Consulta/edição mínima candidata; gestão completa fora | DECISION-034 e matriz de permissões |
| Compartilhamento entre membros | CORE-SHARE-005/006; Produto §§17–18 | SPEC-006 | Membership de contas ativas autorizadas; links fora do escopo atual | DECISION-017; reabrir somente por nova decisão de produto |
| Templates e criação de fichas | TEMPLATE-001–003; Produto §§19–20 | SPEC-008 | Candidata, condicionada | DECISION-022; migração futura em DECISION-006 |
| Lixeira, restauração e exclusão permanente | TRASH-001–004; Produto §§21–22 | SPEC-005/006 | Fora da proposta | DECISION-001/002 e DECISION-013 para auditoria |
| Catálogo oficial | CONTENT-001/005; Produto §23 | SPEC-009 | Catálogo integral fora da proposta | Conteúdo e publicação derivados de SPEC-011; DECISION-021 |
| Biblioteca privada e instâncias em ficha | CONTENT-002–005; Produto §§24–26 | SPEC-010 | Fora da proposta | RLS e snapshot por ficha obrigatórios; versão em DECISION-021 |
| Regras do RPG e conteúdo da ficha | CALC-001–002; Produto §§27–29; fontes do livro em `docs/book/` | SPEC-003/011/017 | Somente campos já identificados no Penpot são candidatos; execução de regras de mesa fora | Classificação e automação dependem de fonte, comentário e ficha CALC |
| Autosave, offline e concorrência | SAVE-001–004; Produto §§30–34 | SPEC-013 | Requisito do produto; contrato não fechado para persistência | DECISION-007/009; DECISION-030 |
| Histórico e revisões | VERSION-001–003; Produto §§32–33 | SPEC-012 | Preservação de autoria necessária; UX completa fora da proposta | DECISION-008; eixos de versão não podem ser confundidos |
| Segurança e operações privilegiadas | SEC-001–009; Produto §§12, 18, 24, 35–36 | SPEC-014/016 | Transversal a toda capacidade incluída | Enforcement server-side, RLS e testes negativos |
| Design e responsividade | DESIGN-001–004; Penpot e `docs/PENPOT_NOTES.md` | SPEC-017 | Apenas frames/comportamentos referenciados; não inferir telas | Aprovação e viewports em DECISION-015/016; comentários pertinentes preservados |
| Estratégia de testes e operação | Produto §§37–55; `docs/TEST_STRATEGY.md` | SPEC-018/019 | Gates de implementação/release | Hosting em DECISION-010; staging opcional |
| Portabilidade de dados | Produto §60; DECISION-014 | SPEC futura, a priorizar | Não avaliada na proposta | Formatos e escopo ainda sem decisão |

As fontes de produto citadas são o contexto inicial (§§1–66), representado em `docs/PRODUCT.md`, `docs/BUSINESS_RULES.md`, `docs/SECURITY.md` e `docs/OPEN_DECISIONS.md`. Referências de mecânica devem apontar também para BOOK-IDs e páginas em `docs/book/` à medida que SPEC-011 avança; esta SPEC não certifica cobertura integral do livro.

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

Compartilhamento por link, gestão completa de membros, lixeira e restauração, exclusão permanente, biblioteca de conteúdo personalizado, catálogo completo do livro, execução de regras de mesa e integração com APIs pagas. Links estão fora do escopo atual do produto (DECISION-017); as demais capacidades continuam requisitos a especificar conforme seus gates.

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
- Todas as capacidades conhecidas do produto estão localizadas numa SPEC responsável ou explicitamente marcadas como ainda não priorizadas.
- O mapa não converte capacidades fora do primeiro fluxo em requisitos cancelados, nem converte a proposta em decisão de release.
- Pendências bloqueadoras estão ligadas aos SPECs/RQs afetados, sem resolução implícita.
- Produto confirma ou revisa explicitamente o limite do primeiro release antes de chamá-lo de MVP.
- O RQ de cada capacidade só é escrito quando não houver decisão aberta que altere seu comportamento.
- Nenhum cálculo é classificado como automático sem indicação explícita de design/especificação e ficha CALC validada.

## Não-objetivos desta SPEC

Não escolher provedor de hosting, modelo físico de tabelas, arquitetura de tela final, inventário integral de conteúdo, fórmula ou política de produto ainda pendente.
