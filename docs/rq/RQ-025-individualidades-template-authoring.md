# RQ-025 — Autoria de conteúdo para Templates de Individualidades

## Status

REVIEW — 2026-11-02. Backend e interface implementados na branch `rq/025-template-authoring`, conforme autorização para os itens 1–5. A jornada Chromium cobre criação pelo Admin com autor distinto, edição, catálogo oficial, Técnica com Modificação, prévia, histórico/restauração, conflito, retry, publicação e criação por usuário com grant. Banco: 44 assertions específicas, três corridas reais e 250 assertions na regressão completa. Web: 63 testes unitários. [Contrato operacional](../systems/individualidades/TEMPLATE_AUTHORING.md), [evidência de banco](../sources/rq025-template-authoring-validation.json) e [evidência UI](../sources/rq025-template-ui-validation.json). Validação somente em fixture LOCAL; sem aplicar no banco de uso, integrar main ou publicar. A comparação visual ao vivo permanece pendente: mesmo após a reconexão informada pelo usuário, o MCP retornou “No Penpot instance connected for user token”. Handoff aprovado preservado; sem novo aceite responsivo ou baseline visual. Thread 278 ainda aguarda registro formal no Penpot. Limitações anteriores do RQ-024 continuam documentadas nele.

Scope: SYSTEM/INDIVIDUALIDADES.

## Context

RQ-024 (`rq/024-template-access-versioning`) implementa grants e ciclo de versões, mas o autor só pode copiar uma publicação para um rascunho sem alterar seu conteúdo. A prévia de Templates apresenta a definição inicial compilada do sistema.

O formato atual de `TemplateVersion` contém `definition_key`, `format_version` e `source_hash`; não há conteúdo inicial configurável pelo autor. O construtor de Individualidades produz estado tipado fixo (XP 0, sete atributos em 1, 25 PT recebidos, escolhas pendentes e coleções vazias), definido em DECISION-063. Essa decisão continua valendo para o primeiro Template oficial vazio.

O pedido de continuidade foi interpretado pela alternativa recomendada: autores poderão preparar uma ficha inicial com conteúdo escolhido, preservando tipos, regras e componentes existentes. A autorização posterior permite implementar o inventário aprovado; os valores do initializer vazio e as regras do livro permanecem preservados.

Fontes: [DECISION-062/063/073–079](../OPEN_DECISIONS.md), [SPEC-008](../spec/SPEC-008.md), RQ-024 integrado em `main` (`3b1b950`), [RQ-006](RQ-006-sheet-editing.md), [RQ-007](RQ-007-content-catalogs.md), [contrato de criação](../core/SHEET_CREATION_CONTRACT.md), [estado inicial tipado](../../packages/domain/src/systems/individualidades/initial-sheet.ts), [schema editável atual](../../packages/contracts/src/systems/individualidades/editable-sheet.ts), [UI da ficha](../../apps/web/src/features/systems/individualidades/sheet/EditableSheet.tsx) e [regras atuais](../systems/individualidades/CURRENT_RULESET.md).

### Integração com RQ-024

RQ-024 foi integrado localmente em `main` pelos commits `7a4d654` e `3b1b950`. A validação isolada registrou 206 assertions pgTAP, E2E focado do ciclo de grants/versões, typecheck, lint, build, fronteiras, documentação e Security Advisor local aprovados. A suíte Chromium ampla teve cinco falhas em jornadas fora do RQ-024 (`admin-invitations`, `sheet-catalogs`, `sheet-editing`, `sheet-sharing`, `training-formulas`), registradas no RQ-024 sem correções fora do escopo. Por isso, a integração local está concluída, mas o RQ mantém status REVIEW. Ele fornece grants e ciclo de versões, mas não cria a entidade Template com autor designado nem armazena estado tipado editável.

Há incompatibilidades adicionais na composição atual. `sheet_private.template_versions` exige `source_version_id` e `draft_command_id` para todo draft, e `create_template_draft` só copia uma versão publicada existente. Isso não permite o primeiro draft vazio exigido por DECISION-076; não simular uma origem publicada, e distinguir conceitualmente a origem `compiled-empty-initializer` de uma cópia de publicação. `sheet_composition.supports_definition` aceita somente o hash compilado de `blank-character-v1`, então não reconhece conteúdo criado pelo autor. `sheet_composition.create_sheet` inicializa somente `initial_characters`; não materializa os outros agregados tipados que um Template preenchido poderá definir. O RQ-025 de implementação precisa separar a identificação de formato suportado da validação/checksum da definição concreta, despachar validação e materialização para Individualidades e executar essa composição na mesma operação atômica de criação Core. O Core verifica identidade/sistema/estado/acesso da versão e delega a semântica do payload ao módulo; não recebe permissões para interpretar campos do sistema.

A base integrada de RQ-024 inclui o fluxo Core, a prévia somente leitura no módulo Individualidades e sua integração com criação de Sheet. A extensão deste RQ continua necessária para suportar primeiro draft vazio e conteúdo tipado editável.

RQ-025 exige uma extensão vertical do contrato de versão: criação atômica de Template + primeiro draft vazio e tipado; leitura/salvamento do conteúdo somente em draft pelo autor designado; e congelamento imutável no publish. A operação Core de publicar continua responsável pelo ciclo de vida, enquanto Individualidades valida, renderiza e materializa seu conteúdo. O formato físico dessa extensão continua em aberto e não deve ser inferido dos campos de hash atuais.

DECISION-077 define que cada salvamento concluído gera trilha de metadados (ator, versão, instante e revisão/hash), sem payload no log de auditoria. DECISION-078 define revisões editoriais restauráveis durante a vida da versão, sem herdar a janela de 90 dias do log operacional. DECISION-079 determina que descartar um draft elimina atomicamente sua definição e todas as revisões; versões publicadas/retiradas permanecem intactas.

## Objective

Especificar como System Admin cria uma entidade Template e designa seu autor, iniciando um rascunho baseado na definição vazia compilada do sistema. O autor prepara, salva, pré-visualiza e publica conteúdo tipado de versões; o Core não interpreta regras do sistema e não há builder universal.

## Scope

Classification: SYSTEM/INDIVIDUALIDADES, com composição pelas operações Core de TemplateVersion.

O módulo deve fornecer o editor, schema tipado, validação, renderer de prévia e definição inicial vazia usada no bootstrap. O Core continua responsável por criação do registro Template por System Admin, designação do autor, grants, estado draft/published/retired, concorrência, imutabilidade publicada e proveniência. Criar Template e primeiro rascunho é uma operação atômica; esse rascunho não é publicado automaticamente. O conteúdo de uma versão nunca deve ser validado por contrato genérico do Core.

## Proposed boundaries

- Um rascunho pode ter conteúdo inicial próprio; a publicação congela a definição e não altera Sheets já criadas.
- O autor trabalha com controles e seletores tipados que já existem no sistema; não define campos, layout, fórmulas, componentes ou regras arbitrárias.
- A prévia renderiza exatamente o rascunho selecionado, em modo somente leitura, sem criar uma Sheet persistida.
- A criação por Template aplica o conteúdo da versão selecionada como estado inicial tipado. Depois da criação, a Sheet passa a ter estado independente.
- Regras, cálculos e limites continuam vindo do Livro e dos contratos de Individualidades. O editor não pode conceder bônus, efeitos ou valores derivados sem regra implementada e validada.
- Referências a conteúdo oficial usam identidade estável do catálogo. TemplateVersion congela os IDs selecionados; a definição oficial referenciada continua seguindo a política aprovada no RQ-007 e acompanha a publicação corrente. Ao criar uma Sheet, o módulo cria vínculos oficiais preservando a proveniência do catálogo.
- Conteúdo personalizado privado de um usuário não entra no Template nem perde privacidade por associação. Entradas personalizadas continuam restritas à biblioteca e à Sheet do criador.
- DECISION-063 permanece intacta para o primeiro Template oficial vazio. Uma nova versão desse Template só recebe conteúdo diferente após ação explícita do autor.

### Permission boundary

| Actor | Create Template | Read/edit draft content | Preview draft | Publish/retire | Discard draft | Use Template to create Sheet |
| --- | --- | --- | --- | --- | --- |
| System Admin | Creates the entity and assigns an eligible author; receives no authorship or usage grant | No access by admin role alone | No access by admin role alone | No authority by admin role alone | No authority to discard author drafts by admin role alone | Only if separately eligible and granted |
| Designated author | No implicit authority to create other Template entities | Yes, for drafts of their Template | Yes, read-only | Through the Core lifecycle operations | May discard only their own drafts | Only if separately eligible and granted |
| Granted user | No | No | No | No | No | Yes, for published, non-retired versions covered by the grant |
| Other active user | No | No | No | No | No | No |

Each operation revalidates current platform access, Template identity, `system_id`, designated author, version state and grant at the trusted boundary. A role in a Sheet or system does not substitute for Template authorship or use grant. `service_role` and browser-supplied user metadata are not authorization sources.

### Logical save and publish contract

- The module exposes a strict, versioned parser/validator for a Template-specific initial-state definition projected from the approved inventory; it is not the full editable Sheet DTO. Unknown keys, session-only keys, invalid IDs, wrong-system references and private-content references fail closed. Catalog-backed choices preserve stable official IDs in `content`; display strings are not authoritative references.
- A draft read returns its Template/version IDs, source version when any, format version, module definition and concurrency token. The token is opaque to the UI; the physical representation is decided in the implementation RQ.
- A save command includes the draft ID, expected concurrency token, idempotency key and a complete validated definition or a typed change set. The implementation RQ must choose one write model and define retry behavior. Replaying an identical command is safe; reusing its key with different content is rejected. A stale token returns a conflict without overwriting the newer draft.
- Each successful save creates a restorable editorial revision retained for the lifetime of that TemplateVersion. Restoring a draft revision creates a new current revision; restoring from a published version seeds a new independent draft. No restore deletes or rewrites later revisions. Access to all revision payloads follows the designated-author boundary; audit logs contain metadata only (DECISION-077/078).
- Preview consumes the exact validated draft definition and never writes a Sheet, revision, membership, catalog item or custom-content record.
- Publish validates and freezes the same exact definition revision that was previewed/confirmed. A concurrent save cannot change the published contents; publish failure leaves the draft editable and unpublished.
- Sheet creation validates the selected published version and materializes its initial module state in the same transaction as the Core Sheet/provenance operation. Failure at either layer leaves no partial Sheet or version-derived module records.
- Every successful draft save records the metadata-only audit trail approved in DECISION-077; failed saves do not. The editorial revision store is separate, readable only by the designated author, and retains restorable payloads while the version exists (DECISION-078). Discarding a draft atomically removes its current definition and all editorial revisions (DECISION-079); operational audit rows remain metadata-only and never contain definition payload or narrative text.

### Logical record map (sem schema físico)

| Record | Logical responsibility | Invariants |
| --- | --- | --- |
| `Template` | Identidade do sistema, metadados e `designated_author_id`; guarda também quem criou a entidade | `system_id` é imutável; criador administrativo não ganha autoria nem grant de uso automaticamente; autoria só muda por operação explícita e auditada já definida em SPEC-008. |
| `TemplateVersion` | Ciclo Core, estado, origem, formato do módulo e revisão corrente | `source_origin` distingue `compiled-empty-initializer`, versão publicada ou revisão editorial; IDs de origem são opcionais conforme a origem, nunca se inventa `source_version_id`; `system_id` é consistente com Template. |
| `TemplateVersionRevision` | Uma definição tipada imutável por revisão editorial | Pertence a exatamente uma versão; carrega sequência, autor, instante, versão de formato e integridade da definição. Conteúdo corrente é a revisão apontada como head, sem cópia divergente em segundo local lógico. |
| `TemplateAuthoringAudit` | Metadados de salvamentos concluídos e descarte | Ator confiável, versão, operação, instante e referência/hash da revisão ou alvo opaco; sem definição, texto narrativo ou payload. Política de acesso/retenção segue decisão aplicável; payload editorial não herda os 90 dias. |
| `AuthoringCommandReceipt` | Idempotência de operações que criam/salvam/publicam/descartam | Escopo por ator e operação; repetir mesmo ID e mesmo input retorna resultado original; mesmo ID com input diferente falha. Retenção e armazenamento físico são fechados na implementação sem armazenar payload duplicado sem necessidade. |

Estes são conceitos lógicos, não nomes ou tabelas obrigatórios. Cada revisão precisa permanecer validável pelo schema exato de Individualidades. A implementação escolhe relação/envelope tipado/híbrido, mas não pode persistir estado sem validação, permitir mutação de revisão criada, duplicar o conteúdo corrente em fontes divergentes ou deixar RLS depender de dados de payload.

### Operation-level authorization

- `create_template`: System Admin persistido; alvo deve ser usuário existente, ativo e autorizado; cria Template + primeiro draft; não cria grant de uso nem transforma o ator em autor.
- `read_draft`, `preview_draft`, `save_draft`, `restore_revision`, `publish_draft`, `retire_version`, `discard_draft`, `manage_template_grants`: somente autor designado atual, com revalidação no servidor e estado de versão compatível. Ações de lifecycle seguem os limites específicos de RQ-024; nenhum papel de Sheet substitui autoria.
- `read_revision`: somente autor designado para revisões de seu Template; Admin não recebe acesso ao conteúdo apenas por ser Admin.
- `create_sheet_from_version`: conta ativa e com grant vigente, somente para versão publicada e não retirada; conteúdo validado pelo módulo e sem acesso ao histórico editorial.
- Todas as mutações são negadas por padrão para usuário anônimo, não autor, outro sistema/Template ou estado incompatível. Credencial privilegiada de banco não é fonte de autorização do usuário final.

### Atomicity and concurrency contract

- Criar Template + primeiro draft + definição inicial + revisão inicial + registros de idempotência/auditoria aplicáveis é uma única operação lógica: sucesso total ou nenhum registro de produto parcial.
- Salvar valida a definição completa antes de gravar; compare-and-swap pelo head revision esperado cria uma revisão imutável, move o head e registra auditoria na mesma transação. Falha/conflict não grava revisão nem auditoria de sucesso.
- Restaurar conteúdo de draft cria nova revisão a partir do payload selecionado, sem mover o head para trás nem apagar revisões posteriores. Restaurar publicado cria draft independente pelo ciclo Core.
- Publicar serializa a atribuição do rótulo e congela exatamente o head revision validado; concorrência com save produz uma ordem definida (save antes do publish entra na publicação; publish antes do save torna o save inelegível).
- Descartar draft verifica autoria e status, remove definição e todas as revisões na mesma transação, e registra somente metadados de auditoria. Se a transação falhar, versão, head e histórico permanecem recuperáveis. Versões publicadas/retiradas não aceitam descarte por este fluxo.
- Criar Sheet a partir de versão publicada valida proveniência Core, autoriza grant e materializa os agregados do módulo junto da Sheet na mesma transação; falha em qualquer lado desfaz a operação inteira.
- RLS e funções privilegiadas devem impedir mutação direta de revisão/estado por browser; acessos de leitura de payload verificam autoria, sistema, versão e estado em toda operação.
## Proposed user flow

1. System Admin escolhe Individualidades, informa metadados mínimos do Template e designa uma conta ativa existente e elegível como autora. Confirmar cria Template e seu primeiro draft em uma única operação; não concede uso do Template nem membership de Sheet ao Admin.
2. A autora encontra o draft no fluxo de versões já proposto no Core. O primeiro draft começa pela definição vazia tipada do módulo (DECISION-076). Em versões seguintes, pode escolher uma versão publicada ou uma de suas revisões editoriais preservadas como origem de cópia, conforme DECISION-068/078 e o ciclo Core.
3. A autora abre o editor de Individualidades, ajusta somente dados da matriz aprovada e seleciona referências oficiais por seus seletores existentes. A tela salva o draft com revisão-base e tratamento explícito de conflito; trocar de versão não pode descartar alterações sem aviso.
4. A autora abre uma prévia somente leitura. Prévia e criação de Sheet consomem o mesmo conteúdo validado e o mesmo renderer do módulo; a prévia não cria uma Sheet.
5. Salvar e pré-visualizar retornam à gestão Core de versões. Publicação, rótulo, seleção da versão atual e retirada usam as operações de RQ-024; conteúdo publicado continua imutável.

Uma ação de restauração deve identificar claramente se está restaurando revisão dentro de um draft ou iniciando draft a partir de uma revisão publicada. Em ambos os casos, preservar a revisão-fonte e todas as revisões posteriores; uma restauração não modifica uma versão publicada nem descarta conteúdo mais novo silenciosamente.

### Penpot handoff criado

A página `RQ-025 · Editor do Template / Individualidades` foi criada separadamente no arquivo atual, sem mover ou modificar boards anteriores. Ela contém:

- `01 · Editor do conteúdo inicial / PROPOSTA` — edição do estado inicial tipado, resumo e prévia lateral;
- `02 · Editor / identidade estendida e registros / PROPOSTA` — continuação da matriz, com entradas de combate e registros;
- `03 · Prévia e validação / PROPOSTA` — prévia somente leitura e validação de schema/referências.

Comentários nos boards esclarecem fronteira Core/módulo, valores iniciais, privacidade e publicação. O design segue o visual editorial da MD-02, não o shell neutro Core. O usuário aprovou os boards deste handoff e o board Core 59 apenas como proposta visual desktop 1440×960; não é aceite de implementação nem amplia regras fora dos comentários.

O fluxo proposto liga `59 / Admin / Criar Template e designar autora` → `56 / Admin / Template / Versões do autor` → `58 / Dialog / Preparar nova versão` → editor do módulo → prévia → volta ao fluxo Core de versões. Board 59 está na página `CORE PLATFORM / APP SHELL` como proposta; os boards 55–58 e seus comentários permanecem intactos. A proposta 58 mantém seleção de versão publicada para drafts subsequentes; o primeiro draft de um Template novo usa DECISION-076.

### Handoff de persistência — opções para o RQ, sem seleção física

DECISION-057 aprova a estratégia híbrida geral, não a representação do conteúdo editável de uma `TemplateVersion`. O RQ de implementação deve comparar pelo menos:

| Opção | Forma conceitual | Vantagens | Riscos e provas exigidas |
| --- | --- | --- | --- |
| Estado relacional do módulo | Registros estruturados pertencentes à versão, organizados por agregados tipados existentes | Constraints/FKs consultáveis; alinha-se às tabelas de estado de Individualidades | Mais linhas e escrita; demonstrar cópia/publicação atômica, isolamento RLS e imutabilidade de todas as relações da versão |
| Envelope fechado e versionado do módulo | Estado inicial em documento com schema/versionamento específico de Individualidades, sem colunas arbitrárias | Leitura/prévia simples e snapshot coeso por versão | Validar no servidor; demonstrar integridade de relações oficiais, consultas necessárias, limites/tamanho, RLS e evolução de schema; não pode virar JSON irrestrito |
| Híbrido por agregado | Campos/relações que precisam de constraints e consulta em estrutura relacional; somente subestruturas coesas justificadas em payload tipado versionado | Equilibra cópia imutável e integridade consultável | Definir fonte única por valor e prova de consistência; evitar duplicar os mesmos dados em coluna e payload |

**Decisão de implementação RQ-025: híbrido por versão e referências.** A identidade, estado, origem, autor, head revision e concorrência permanecem relacionais em `sheet_private.template_versions`; cada revisão imutável guarda um envelope `jsonb` fechado, versionado e validado pelo schema de Individualidades; uma relação filha normalizada mantém os IDs oficiais selecionados e suas FKs para o catálogo. O checksum é calculado pelo servidor sobre o payload canônico e registrado junto da revisão. RLS e consultas de estado/autoria dependem apenas das relações Core, nunca de campos JSON.

Consultas necessárias: listar versões/drafts por Template; carregar head de um draft; listar e carregar revisões para o autor; comparar e salvar por head esperado; restaurar payload em nova revisão; publicar o head exato; copiar a revisão publicada ao compor Sheet; e verificar IDs oficiais atuais. As revisões são o histórico de conteúdo e a fonte imutável de cada publish; não existe uma segunda cópia corrente divergente. Referências são extraídas do envelope validado e persistidas na relação de integridade na mesma transação. A materialização reutiliza as tabelas/agregados de Sheet existentes e cria instâncias oficiais vinculadas, sem importar biblioteca privada.

O envelope não é um estado JSON livre: Zod estrito por versão valida server-side, rejeita chaves desconhecidas e estado de sessão, e limita tamanho no contrato operacional da função. A migração deve adicionar constraints/RLS para imutabilidade, consistência do head, autoria e FKs de catálogo; a prova local deve cobrir payload inválido enviado diretamente ao RPC, CAS concorrente, restauração, publish versus save, criação atômica de Sheet e descarte em cascata. Não criar tabela universal de RPG nem tabela por campo/aba.

## Approved field inventory

O editor reutiliza os schemas tipados já existentes, mas NÃO serializa `IndividualidadesEditableSheet` integral como definição do Template. O módulo deve expor um contrato tipado e estrito de estado inicial, projetado somente pelos campos aprovados abaixo; `revision`, estado de sessão, fontes oficiais derivadas e fórmulas locais não entram no payload. Não criar campos ou regras por inferência do formulário.

| Grupo | Campos | Tratamento |
| --- | --- | --- |
| Nome | `Sheet.name` e `character_name` | Quem cria informa `Sheet.name`; `character_name` é inicializado por DECISION-061 e não vem de um personagem de exemplo. |
| Identidade/base | `campaign`, `concept`, `limits`, `source`, `recovery`, `conversion`, `variant`, `personality`, `personality_relationship` | Incluídos como dados iniciais explícitos do Template, se o autor os preencher. Variante e Personalidade oficiais preservam o `catalog_item_id` em referência oficial; texto visível não substitui identidade de catálogo. |
| Construção/progressão | XP, sete atributos, PT recebidos, `skills.trained/others`, `specialization`, `focus`, seleções de `talents`/`chosen_abilities` e `training_entries` | Incluídos como valores/seleções iniciais. Habilidades básicas são derivadas da especialização e do catálogo oficial corrente; não são payload editável. Nível, proficiência e benefícios de treinamentos continuam derivados pelos cálculos atuais. O Template em branco continua com DECISION-063. |
| Base de combate | `attack_skill`, `attack_attribute`, `dc_attribute`, `individuality_maximum`, `attack_bonus`, `dc_bonus`, `bonus_passive_defense`, `bonus_movement`, `bonus_dodge`, `bonus_block`, `bonus_health`, `bonus_stamina` e `damage_defenses` | Entradas explícitas/manuais já tipadas; resultados calculados permanecem derivados. |
| Registros de construção | `qualities`, `defects`, `equipment` e `techniques` | Dados versionados do próprio Template; equipamentos e técnicas usam seus schemas existentes. Isso não os grava na biblioteca privada do autor. |
| Conteúdo de catálogo | vínculos oficiais selecionados por ID estável | Incluídos quando houver definição oficial tipada. A Sheet criada segue atualização corrente oficial conforme RQ-007. Conteúdo privado do autor/terceiros não pode ser incorporado. |
| Valores derivados | nível, proficiência, PV/PE/PI máximos, atributos/valores com fórmula e benefícios automáticos | Não são valores livres gravados; recalcular pela lógica já existente após carregar o estado inicial. |
| Estado de sessão/campanha | `health_current`, `health_temporary`, `stamina_current`, `stamina_temporary`, `individuality_current`, `individuality_reserved`, `individuality_temporary`, `personality_uses`, `remaining_uses`, `conditions`, `notes`, `money`, `popularity`, `success_points`, `available_creations` e progresso corrente de campanha | Excluídos do Template; representam estado da instância/sessão ou progresso corrente. Registros iniciais com campo de usos atual começam sem uso consumido (`null`). |
| Fórmulas da mesa | `calculation_formulas` | Excluídas da proposta inicial por serem ajustes locais da Sheet, salvo decisão explícita em separado. |

O usuário aprovou esta matriz em 2026-11-02: conteúdo de construção e seleções do módulo entram no Template; estado de sessão e fórmulas locais da mesa ficam fora.

### Papel dos campos e interação

| Papel | Campos / grupos | Comportamento no editor |
| --- | --- | --- |
| Manual | nome da Sheet na operação de criação; campanha/conceito/limites/fonte/recuperação/conversão/relação; XP, atributos, PT recebidos, PI máximo base e bônus manuais; campos de registros que já aceitam texto | Entrada livre com os limites e tipos dos contratos atuais; não apresentar como resultado automático. Campos de sessão não entram. |
| Selecionado | perícias treinadas; especialização/enfoque; variante/personalidade quando vierem do catálogo; escolhas de talentos/habilidades/treinamentos/equipamento/técnicas; perícia/atributos de ataque e CD; tipo/contexto de defesa | Reutilizar seletores e catálogos existentes. Referências de conteúdo incluídas no Template devem ser oficiais/publicadas; nunca copiar biblioteca privada. Campos abertos do livro permanecem texto quando o contrato assim os define. |
| Estruturado pelo autor | Qualidades, Defeitos, Técnicas, Equipamentos, Talentos, habilidades e treinamentos incluídos na matriz | Reutilizar os formulários e schemas do módulo; cada seleção/registro permanece parte da versão do Template, não da biblioteca privada do autor. |
| Calculado | nível/proficiência por XP, benefícios automáticos válidos, máximos e demais resultados derivados já implementados | Atualizar a prévia pelo módulo ao mudar entradas; leitura e explicação podem indicar dependências. Não armazenar como entrada inicial independente nem criar cálculo novo nesta tarefa. |

Os valores iniciais XP 0, atributos 1 e 25 PT são o estado vazio do sistema já aprovado (DECISION-063). A autora pode ajustá-los no editor como entradas manuais, se o contrato tipado permitir; a UI não os apresenta como regra universal de toda versão. `Sheet.name` é informado no ato de criar cada Sheet; `character_name` deriva desse nome. `basic_abilities` é reconstruído pelo módulo conforme a especialização e o catálogo oficial corrente, não copiado como escolha editável. `values.variant`/`personality` exibem a escolha, enquanto `content` conserva a referência oficial por ID. O payload não contém `revision`, recursos atuais, contadores de uso ou overrides de fórmula.

## Exclusions

- Editor visual de schema, campos ou layout; DSL, runtime de plugins ou builder no-code.
- Alteração de fichas já criadas, migração entre versões ou aplicação retroativa.
- Mudança das regras do livro, da definição global de Individualidades ou da fórmula de valores da ficha.
- Conteúdo global criado por usuários sem política explícita de autoria, autorização e proveniência.
- Regras genéricas de templates incorporadas ao domínio Core.

## Acceptance criteria to close before implementation

1. System Admin cria a entidade `Template` e designa como autor uma conta elegível existente; a operação não concede uso do Template nem transforma o Admin em autor/membro. O autor designado passa a gerir grants e versões segundo DECISION-062.
2. A criação inicia um rascunho independente usando a definição vazia tipada do módulo; não cria Sheet nem publica a versão.
3. Editor e payload aceitam somente os grupos da matriz aprovada; recursos atuais/temporários, condições, usos, dados pessoais de campanha e fórmulas locais não são copiados para novos personagens.
4. Referências oficiais usam IDs estáveis e seguem a atualização corrente do RQ-007; a Sheet criada preserva o vínculo oficial e sua proveniência. Conteúdo privado é excluído.
5. Salvar rascunho com controle de revisão e conflito; só autor designado pode ler/alterar seu conteúdo e só versão draft pode mudar.
6. Prévia e criação usam o mesmo schema/renderer/construtor e a mesma versão exata do conteúdo; falha de validação impede publicação e criação.
7. Publicação congela conteúdo e valida formato/fonte suportados; retirada bloqueia novas criações, preservando Sheets existentes.
8. Criar uma Sheet copia o estado inicial selecionado para armazenamento da Sheet; alterações posteriores da Sheet não mudam o Template nem outras Sheets.
9. Casos negativos cobrem versão de outro Template/sistema, usuário sem autoria, versão publicada/retirada, conteúdo malformado, referência a conteúdo privado, revisão concorrente e tentativa de descartar versão que não seja draft/autorizada.
10. UI de Individualidades mantém identidade visual do módulo dentro da gestão Core e tem handoff Penpot próprio aprovado visualmente em desktop 1440×960; responsividade, interações não especificadas e implementação exigem seus gates próprios.
11. A autora designada pode descartar somente drafts de seu Template; definição e revisões são removidas atomicamente, e versões publicadas/retiradas, históricos e Sheets existentes permanecem intactos (DECISION-079).

## Tests required for the implementation RQ

These are required evidence targets, not tests executed by this specification task:

- **Domain/contracts:** accept a valid module definition; reject unknown fields, malformed nested records, unsupported format versions, wrong-system catalog IDs, unavailable official references and private-content IDs. Verify the definition integrity mechanism independently of module/format support. Confirm derived values are recomputed by existing Individualidades logic and are not accepted as independent authored inputs.
- **Database/RLS:** only a persisted System Admin can create a Template and assign an eligible author; the operation creates exactly one empty draft atomically, records its compiled initializer origin without fabricating a published source, and grants neither usage nor authorship to the admin. Anonymous users, ordinary users, Sheet Owners/Editors, the wrong author, other Templates and other systems cannot read or mutate its definition.
- **Draft lifecycle:** identical retries are idempotent; reused command IDs with changed input fail; stale revision saves conflict without clobbering; concurrent saves have a deterministic result; published or retired versions reject content writes; publication freezes the exact validated revision.
- **Editorial history:** successful saves retain restorable typed revisions for the lifetime of the TemplateVersion; restoring creates a new draft/current revision and preserves later history; published versions remain immutable and can only seed a new draft. Discarding a draft atomically deletes its definition and revisions, while a failed discard preserves both; published/retired version histories remain intact. Audit rows are metadata-only and contain no definition payload.
- **Creation composition:** a granted user can create from each eligible published version; the stored Sheet state matches the exact validated Template definition and catalog provenance; subsequent Sheet edits do not change the Template or another Sheet. Any failure rolls back both Core and module records. Retired, ungranted, cross-Template or unsupported versions fail closed.
- **Privacy/audit:** private libraries are not queried or exposed through authoring, preview, published definitions or new Sheets. Every completed draft save produces the approved metadata-only audit record; failed saves do not. Audit rows contain no payload or narrative text.
- **UI journey:** System Admin creates and assigns; the author opens a draft, edits, saves, sees a conflict safely, previews read-only, then publishes via Core; a granted user creates a Sheet and sees the initial state. Browser evidence uses the approved 1440×960 visual viewport plus separately specified responsive/accessibility viewports.

## Specification gates closed

Decisions DECISION-074/075/076/077/078/079, field inventory and desktop visual acceptance (1440×960) are closed. Boards 01–03 and 59 were approved in Penpot threads 272–277; board 60 received approval in chat on 2026-11-02, with the formal reply to thread 278 pending reconnection. RQ-024 is integrated at `main` commit `3b1b950`; focused validation passed and unrelated broad-suite failures remain visible in its REVIEW status.

The logical dictionary, operation permissions, atomicity, idempotency, concurrency, deletion and negative evidence are specified. A comparação de persistência foi concluída: metadados/referências relacionais no Core e payload fechado, versionado e validado no módulo; ver TEMPLATE_AUTHORING.md. As opções anteriores são o registro da análise, não uma decisão aberta.

## Implementation constraints

- Do not serialize the full `IndividualidadesEditableSheet` as Template payload. Expose a strict, versioned module definition projected from the approved field inventory.
- Preserve permissions, privacy, official catalog provenance, current official-content resolution and DECISION-079 draft-discard semantics.
- Before SQL, read `supabase/AGENTS.md` and Supabase/Postgres skills. Compare the three persistence shapes against real queries, RLS, transaction boundaries and copy costs into existing Sheet tables.
- Keep the RQ-024 broad-suite failures visible; local integration is not hosted or production validation.

## Definition of Done

O recorte funcional autorizado está em REVIEW com evidências locais. Para encerrar a revisão visual, comparar a implementação com os boards aprovados por MCP conectado. Integração, commit e aplicação no banco de uso são passos separados; produção não foi alvo desta execução.


O dialog Core de descarte foi acrescentado como board separado, com fundo de draft em edição, ação destrutiva e preservação explícita dos dados publicados; ver thread 278 em [PENPOT_NOTES](../PENPOT_NOTES.md). O aceite visual foi recebido no chat; a resposta formal na thread continua pendente de conexão.
