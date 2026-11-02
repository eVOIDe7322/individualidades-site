# Modelo de dados — registro conceitual

Scope: CROSS-CUTTING. Metadados e autorização de Sheet pertencem ao Core; dados de RPG pertencem ao respectivo módulo. system_id identifica escopo de domínio e nunca concede acesso. ADR-018 não escolhe a estratégia física.

Status: **modelo conceitual geral em DRAFT.** A branch isolada do RQ-024 implementa e valida um recorte físico para grants e ciclo de versões de Template; isso não aprova o modelo físico de outras capacidades. DECISION-057 seleciona a estratégia arquitetural híbrida, mas seus demais campos, tabelas, colunas, tipos, constraints, políticas e migrations continuam dependentes de RQ.

## Ordem de modelagem

```text
decisão de produto Core / livro do módulo / Penpot escopado
→ glossário e regra identificada
→ conceito e relação
→ permissão por operação
→ eixo de versão e ciclo de vida
→ dicionário de dados para o RQ
→ schema, constraints, grants, RLS e índices
```

Não criar uma tabela por formulário, aba, tipo de conteúdo ou frame. Também não escolher JSON vs relacional, tipos/nullability, chaves físicas, foreign keys, `ON DELETE`, índices, RPC ou particionamento até o RQ fechar padrões de gravação/consulta e políticas associadas. Aplicar orientações Postgres/Supabase pertinentes quando o schema for realmente desenhado.

## Registro de conceitos candidatos

“Persistência provável” é uma hipótese de domínio; não é nome ou promessa de tabela. A relação física pode ser uma tabela, parte de agregado, claim confiável ou estado externo.

| Contexto | Conceito | Persistência provável | Invariantes conhecidos | Gatilhos antes do schema |
| --- | --- | --- | --- | --- |
| Identidade e acesso | Identidade autenticada (`user_id`) | Supabase Auth como autoridade; referência em dados de produto quando necessária | Chave estável; email não é propriedade nem chave de membership | DECISION-018/019/020; SPEC-004/014 |
| Identidade e acesso | Autorização prévia (`access_allowlist`) | Estado persistido administrado | Não equivale a conta ativa, membership ou admin; acesso server-side | DECISION-018; autoridade/admin em SPEC-004 |
| Identidade e acesso | Estado de conta | Dado operacional associado a identidade | ACTIVE/DISABLED/DELETED; DISABLED bloqueia acesso e preserva dados | DECISION-020 e fluxo de revogação em SPEC-004/014 |
| Identidade e acesso | Autorização de administrador e IA | Capacidades protegidas, persistidas e separadas | Admin não ganha ownership; chamadas pagas exigem caminho server-side | DECISION-019/012; SPEC-004/014/016 |
| Ficha | Ficha/arquivo colaborativo | Recurso de produto; composição física ainda não decidida | ACTIVE/TRASHED, sem arquivamento; criada só de template | SPEC-005/006/008; DECISION-004/005/034 |
| Ficha | Membership | Relação `user_id` ↔ ficha + papel | Pode haver vários OWNERs; OWNER edita/exclui, EDITOR edita/não exclui, VIEWER consulta | DECISION-001/002/003/034; SPEC-006 |
| Individualidades | Dados do personagem RPG | Conteúdo associado à ficha, possivelmente composto | Cinco abas representam o mesmo personagem; dados e papéis são domínios distintos | SPEC-003/011; DECISION-026; cardinalidade física não assumida |
| Individualidades | Identificação apresentada (nome/campanha) | Campos de texto compartilhados entre abas | Editáveis conforme PENPOT-001/002; sem catálogo/comportamento adicional inferido | SPEC-005/017 |
| Individualidades | Valores de personagem (nível/atributos e demais campos) | Dados estruturados/manuais ou derivados conforme especificação | Sete atributos; valor exibido e significado conforme livro; automação só com CALC aprovado | SPEC-003/011/017; CALC individual |
| Individualidades | Overrides de fórmulas por ficha | Conjunto limitado de expressões tipadas no estado versionado do módulo | Apenas chaves registradas de saídas numéricas; Owner/Editor altera pelo RPC revisionado; Viewer recebe somente valores calculados; padrão do módulo permanece restaurável | RQ-016; CALC-129 |
| Template | Template oficial + versão | Definição governada, autor designado, grants por usuário e versões imutáveis | RQ-024: grants e ciclo de versões; RQ-025: conteúdo inicial tipado por Individualidades em revisões imutáveis, head concorrente e descarte atômico de draft; publicação congela a revisão exata; Sheets existentes preservam sua versão | DECISION-036/062/068–079; SPEC-008/012; RQ-024/025 |
| Template | Revisão editorial de versão | Payload fechado/versionado pelo módulo, autor, sequência, hash e instante; referência corrente única na versão | Autor designado lê; saves com compare-and-swap criam revisões, restauração cria nova revisão; payload não vai ao log operacional; descarte de draft remove revisão e definição na mesma transação | DECISION-077/078/079; RQ-025 |
| Conteúdo | Definição oficial | Catálogo administrado/versionado por sistema | Estrutura específica do módulo; em Individualidades derivada do livro e validada por categoria; exemplo não vira registro oficial | DECISION-021/022/024/025; SPEC-009/011/012 |
| Conteúdo | Definição privada | Biblioteca exclusiva do criador (`owner_id`/`user_id`) | RLS impede outro usuário de listar/ler/alterar; não conceder exceção admin implícita | SPEC-006/010/014/SECURITY |
| Conteúdo | Instância/snapshot na ficha | Dados independentes associados à ficha | Membros veem instância conforme permissão; não atravessar para biblioteca privada; origem não propaga silenciosamente | DECISION-037 se atualização explícita; SPEC-010/012/015 |
| Compartilhamento | Link/concessão + sessões derivadas | Dados de concessão, verificação e revogação server-side | Senha fora do URL/sem plaintext; sessões expiram/revogam; link não é membership por padrão | DECISION-003/005/017/023/035; SPEC-007/014/019 |
| Histórico | Revisão da ficha | Marcador de concorrência e proveniência por ficha | Separada de todos os demais eixos de versão; escrita obsoleta não substitui estado atual silenciosamente | DECISION-007/008; SPEC-012/013 |
| Histórico | Snapshot histórico | Estado recuperável/auditável conforme política da capacidade | `sheet_id`, revisão, timestamp e ator; retenção aproximadamente 30 dias; sem fixação permanente implícita | DECISION-008/013/020; SPEC-012/014 |
| Operação | Evento de auditoria | Registro de operações relevantes | Exclusão permanente exige ator, timestamp e origem; outros eventos/retensão não definidos | DECISION-013; SPEC-014 |
| Operação | Uso de API paga/quota | Contabilidade por `user_id` | Autorização e quota antes do provedor; integração de IA não faz parte desta fase | DECISION-012; SPEC-004/014/016 |

`access_allowlist` é uma autorização anterior à conta, indexada semanticamente pelo email completo normalizado conforme AUTH-004 (trim externo e comparação sem distinção de caixa; sem remover pontos ou `+tag`). Não deve carregar `user_id` como identidade, nem conceder papel. Seu objeto físico deve ficar fora da Data API; cliente autenticado/anônimo sem DML ou leitura direta. O hook de Auth recebe apenas execução da função de verificação e leitura mínima da allowlist. Administração exige operação confiável com validação server-side de `is_system_admin`. Campos físicos, constraints e mecanismo de escrita aguardam o RQ; privilégios candidatos e gates de verificação OAuth estão em [SPEC-004](spec/SPEC-004.md#contrato-técnico-candidato--allowlist-e-privilégios).

## Estado fora do banco de produto

| Artefato | Onde vive | Regra de modelagem |
| --- | --- | --- |
| Fila de comandos offline | IndexedDB local do dispositivo | Não tratar como revisão confirmada nem atribuir ao próximo usuário logado; política de proteção/falha DECISION-038 |
| Rascunho de edição ainda não aceito | Estado local/IndexedDB enquanto não sincronizado | Não conta como snapshot histórico confirmado; resolução e expiração conforme SPEC-013 |
| Tipos TypeScript do banco | `packages/database-types/` gerados | Nunca fonte de schema e nunca editar manualmente |
| Evidência do livro/Penpot | `references/` e `docs/sources/` | Proveniência para requisitos; não é seed nem conteúdo de produção |

O sistema poderá ter outros artefatos locais/cache, mas armazenamento e retenção só entram no modelo após requisito e ameaça explicitados.

## Relações e identificadores conceituais

Os identificadores abaixo nomeiam conceitos para rastreabilidade; não aprovam formato, coluna, chave primária ou estratégia de armazenamento. Cardinalidade só é afirmada onde as regras atuais a sustentam.

| Relação | Cardinalidade conceitual conhecida | Identificador/proveniência necessária | Limite ou decisão pendente |
| --- | --- | --- | --- |
| Identidade ↔ ficha, via membership | Muitos usuários podem pertencer a uma ficha e um usuário pode pertencer a várias fichas | `user_id`, identidade da ficha e papel no vínculo | Composição física; OWNER inicial, saída/remoção de OWNER e alteração de papéis: DECISION-001/002/034 |
| Sheet → dados do módulo | A ficha contém dados de seu sistema; composição exata depende do módulo | sheet_id/system_id; identidade interna quando necessária ao ciclo de vida | Não presumir personagem em todo sistema, 1:1 físico ou tabela por aba; validar SPEC-003/005 |
| Versão de template → ficha criada | Uma criação escolhe uma versão; uma versão pode originar várias fichas | Identidade do template e versão selecionada preservadas na ficha | Formato/versionamento de definição e migração explícita: DECISION-022/036 |
| Usuário → definição privada | Um criador pode possuir várias definições privadas | `user_id` do criador e identidade da definição | Política de remoção/retensão e eventual compartilhamento futuro não aprovados; CONTENT-002 impede leitura cruzada |
| Definição de conteúdo → instância de ficha | Uma instância pertence à ficha; uma definição pode ser copiada para nenhuma ou várias fichas | Identidade própria da instância, ficha de destino e proveniência/versão quando aplicável | Não exigir dependência viva da origem privada; campos de proveniência e atualização explícita: DECISION-037 |
| Ficha → revisão aceita | Revisões pertencem ao histórico de uma ficha | Identidade da ficha, revisão aceita, ator e instante | Granularidade e algoritmo de revisão/conflito: DECISION-007/030 |
| Ficha → snapshot histórico | Snapshot descreve estado de uma ficha em uma revisão | Identidade da ficha, revisão, `created_by_user_id`, `created_at` | Frequência, restauração e retenção detalhada: DECISION-008 |
| Ficha → link de compartilhamento → sessão | Link concede acesso a uma ficha; sessões derivam de link validado | Identidades de ficha/link/sessão e dados de expiração/revogação | Elegibilidade, capacidade, senha e política de lixeira: DECISION-017/023/035 e SPEC-007 |
| Individualidades: personagem → instância ativa de condição | Instância ativa associa-se ao personagem do módulo; catálogo é conceito separado | Identidade da instância/personagem e autoria por revisão da Sheet | Não generalizar condições para todos os RPGs; campos e persistência aguardam SPEC-011/RQ |

Nenhum identificador conceitual de conteúdo privado deve ser usado para conceder acesso à biblioteca de origem. A identidade da instância e sua autorização pertencem ao escopo da ficha. Para condições ativas, as operações são individuais (COND-001–003); instâncias não recebem eixo de versão próprio além da revisão aceita da ficha.

### Dependências entre eixos de versão

| Eixo | Aplica-se a | Relação permitida | Relação proibida por inferência |
| --- | --- | --- | --- |
| `template_version` | Definição de template selecionada na criação | A ficha registra a versão selecionada | Atualizar fichas antigas ao publicar template novo |
| `sheet_revision` | Estado colaborativo aceito da ficha | Escritas verificam revisão-base e atribuem ator | Tratar fila local ou cada condição como revisão independente |
| `ruleset_version` | Proveniência do conjunto de regras, se definida | Manter separada quando o produto definir semântica | Supor que seja igual à versão do template |
| `schema_version` | Formato de persistência/migração | Evolui por mudança técnica controlada | Exibir como versão de regra ou de ficha |
| `content_version` | Definição/catálogo de conteúdo versionado | Referenciar quando governança e fixação forem decididas | Pressupor que toda ficha fixa automaticamente o catálogo oficial |

Semânticas e pendências estão em [VERSIONING](VERSIONING.md) e DECISION-021/036/037. A tabela descreve eixos independentes, não exige cinco campos físicos em toda entidade.

## Invariantes que o futuro schema deve conseguir impor

Estes pontos são requisitos/limites para modelagem, mas não prescrevem constraints SQL específicas:

- Identidade persistente usa `user_id`; email não identifica ownership ou membership (AUTH-002).
- Ficha suporta relação de membros com múltiplos OWNERs; não usar uma coluna única de owner como autorização completa (CHAR-001).
- Mudança de `user_id`/`owner_id`, papel, ficha-alvo, versão selecionada ou ator não pode ser forjada pelo cliente (SEC-001/003/009/012).
- Estado de exclusão da ficha e metadados do ciclo de lixeira precisam ser coerentes; lixeira não é arquivamento (CHAR-005, TRASH-001).
- Ficha mantém proveniência da versão de template; mudança de catálogo não altera ficha existente silenciosamente (TEMPLATE-002/003, DECISION-036).
- Origem privada de conteúdo é isolada da instância na ficha, inclusive em consultas derivadas, views, RPCs e buscas (CONTENT-002/003).
- Escrita aceita precisa de autoria e revisão; comparação da revisão-base deve ser atômica com a atualização lógica (SAVE-002/004).
- Snapshot histórico e fila offline têm autoria, estado, permissão e retenção diferentes (VERSION-002/003, SAVE-003).
- Passwords/tokens não são armazenados em texto puro nem enviados a cliente/logs (SEC-004/005/014).

Gates: owner inicial/último owner (DECISION-001/002/034); acesso durante lixeira e links (DECISION-004/005); template e conteúdo oficial (DECISION-021/022/036); migrações e snapshots (DECISION-006/008/037); operação concorrente/offline (DECISION-007/009/030/038); auditoria e remoção de conta (DECISION-013/020).

## Tipos de decisão que ficam para o RQ de dados

Antes de produzir schema por capacidade, o RQ deve justificar:

1. Fonte de identidade e referência ao Auth (sem duplicar credencial/perfil sem necessidade).
2. Limites de agregados e cardinalidades conceituais fechadas.
3. Campos, semântica, unidade, nullabilidade e validação com fonte/regra.
4. Identificadores e constraints necessários à integridade/idempotência.
5. Política de exclusão/retention e impacto em referências.
6. Grupos de leitura/escrita que correspondem à matriz SPEC-006.
7. Superfície Data API, grants, RLS, funções/views e caminho privilegiado.
8. Consultas concretas para índices; não adicionar índice especulativo.
9. Transações necessárias a autoria, revisão, snapshot e comando idempotente.
10. Migração declarativa, reversibilidade operacional, seed sintético e testes negativos.

## Processo futuro de Supabase/Postgres

Quando os gates de domínio/permissão/versionamento estiverem fechados para um RQ, usar schemas declarativos como estado atual e migrations como história; revisar SQL gerado; validar localmente; testar grants/RLS/funções com pgTAP; regenerar tipos. A autorização deve combinar grants e RLS para objetos expostos; operações privilegiadas/views/functions exigem revisão dedicada. Não criar schema ou conectar produção nesta etapa documental.

## Referências e rastreabilidade

- Contexto conceitual: [DOMAIN_MODEL](DOMAIN_MODEL.md), [CONTENT_MODEL](CONTENT_MODEL.md), [PERMISSIONS](PERMISSIONS.md), [VERSIONING](VERSIONING.md).
- Requisitos: SPEC-003/004/005/006/007/008/009/010/011/012/013/014/016.
- Fontes primárias: `BUSINESS_RULES.md`, `SECURITY.md`, `OPEN_DECISIONS.md`, `docs/book/INVENTORY.md`, `PENPOT_NOTES.md`, `SOURCES.md`.
- Modelo físico permanece futuro; nenhum destes documentos autoriza por si só criar migration.

## Relações multi-RPG obrigatórias

RpgSystem 1:N Template; Template 1:N TemplateVersion; Template tem autor designado e concessões explícitas por user_id; uma Sheet referencia uma versão do Template do mesmo sistema. Sheet preserva system_id, template_id e template_version. OfficialContent pertence a um sistema; CustomContent pertence simultaneamente ao criador e a um sistema. SheetContentSnapshot pertence à Sheet e ao mesmo sistema. SheetRevision e SheetSnapshot pertencem à Sheet e preservam autoria/tempo/contexto de interpretação. Relações e cardinalidades físicas seguem pendentes no RQ.

### Recorte físico do RQ-024 — Template

Na branch `rq/024-template-access-versioning`, o modelo declarativo relaciona `Template` a `TemplateVersion` e a grants por `user_id`. O Template mantém um ponteiro explícito para a versão atual. Versões preservam autoria, rótulo de publicação, origem opcional e proveniência do payload (`definition_key`, `format_version`, `source_hash`). Um draft referencia a publicação copiada e uma chave de comando idempotente; sua definição é copiada sem edição neste RQ. O rótulo sequencial é alocado na publicação serializada, e retirada não apaga a versão nem invalida Sheets existentes. Grants só apontam para contas existentes; autorização ativa é revalidada na operação.

O recorte físico está restrito ao RQ-024 e à sua migration declarativa; não define um editor nem o formato universal de payload. Os eventos de concessão/revogação e recuperação de autoria registram apenas mutações concluídas, com ator confiável, alvo opaco, Template de contexto, motivo sem email, resultado e expiração em 90 dias. Leitura é reservada ao operador autorizado, conforme CORE-AUDIT-001. Ver RQ-024 para grants, RLS, serialização, idempotência e limites de validação.

Metadados candidatos de Sheet são id, system_id, template_id, template_version, name, status e tempos de criação/alteração. Não são nomes/tipos SQL aprovados. Nome de exibição pode ser genérico; nível/campanha/sete atributos/PI/PT não são colunas do Core. O módulo define sheet_type e o conteúdo interno. Relações/constraints devem impedir vínculo cruzado de sistema, inclusive update de linha nova, cópia de snapshot e consulta por identificador forjado. Formato de IDs, imutabilidade física e constraints serão definidos no RQ de dados.

## Estratégia de persistência específica — DECISION-057

| Alternativa comparada | Benefícios | Custos e prova necessária |
| --- | --- | --- |
| Tabelas relacionais por módulo/agregado, ligadas à Sheet | Tipagem, relações e consultas explícitas; migrations locais ao sistema | Mais joins/objetos; demonstrar transação de revisão e cobertura RLS/grants sem duplicar mecanismo central |
| Envelope versionado e payload JSONB com schema específico rigoroso | Evolução localizada e registro de snapshots | Validação confiável, consultas e relações precisam ser demonstradas; JSONB irrestrito para toda a ficha não é aprovado |
| Híbrido: metadados/relações/dados consultáveis estruturados e JSONB apenas onde justificado | Pode equilibrar integridade, evolução e snapshots | Definir fonte única de cada valor, atomicidade e migração; evitar duplicação divergente entre coluna e payload |

DECISION-057 seleciona a abordagem híbrida. A escolha concreta de cada agregado continua exigindo consultas, relações relevantes, validação server-side, custos de RLS, histórico, offline e plano de migrations. Não criar uma tabela universal com todas as mecânicas nem uma tabela por campo. Dados importantes continuam tipados, validáveis e consultáveis; acesso central protege todas as formas físicas. Payload JSON só pode representar subestruturas coesas com schema/versionamento estritos e uma fonte única por valor.

Sistema não é tenant/autorização por si só. RLS deve aplicar conta/allowlist e membership/concessão da Sheet ou owner_id da biblioteca, além de integridade de sistema. JOIN de histórico/snapshot não pode expor origem privada ou conteúdo de outro sistema. Nenhum schema, migration, reset ou tipo gerado foi alterado nesta adaptação.

Referências técnicas consultadas nesta revisão documental: [RLS Supabase](https://supabase.com/docs/guides/database/postgres/row-level-security) para separar grants de regras por linha; [schemas declarativos](https://supabase.com/docs/guides/local-development/declarative-database-schemas) para preservar estado declarativo e geração de migrations. Esses mecanismos não selecionam a estratégia de dados específica do RPG. O índice changelog.md não pôde ser lido pela ferramenta (content-type não suportado); revalidação de mudanças por versão continua exigida antes da implementação.

## Persistência implementada no RQ-005

Core estruturado em sheet_private: sistemas, Templates, versões, grants, Sheets, membros e comandos concluídos. Individualidades usa initial_characters em individualidades_private com nome/XP/sete atributos/PT tipados e constraints do estado inicial. Campos ainda não escolhidos e coleções vazias são reconstruídos pelo leitor da definição imutável blank-character-v1; nenhum payload universal é armazenado. Antes de permitir edição, os novos valores exigirão modelagem e validação próprias. Composição SQL separada seleciona o módulo, preservando o Core. Invariantes e provas no [RQ-005](rq/RQ-005-create-sheet-from-template.md).

## Estado corrente e revisões — RQ-006

initial_characters permanece como origem imutável da criação. character_sheets contém o estado corrente estruturado, inicializado atomicamente a partir da origem na primeira edição. Leituras resolvem uma única fonte corrente e nunca somam estados divergentes. skill_entries e tabelas concretas de condições, defesas de dano, qualidades, defeitos, treinamentos, equipamento, técnicas e escolhas pertencem ao módulo. Nenhuma Sheet inteira é gravada em JSONB. O JSON de sheet_revisions é o comando validado de alteração, associado a ator/revisão/tempo e UUID idempotente; log e dados confirmam juntos. Sem aplicação de efeitos por prosa, criação de bibliotecas ou abertura de origem privada.

## Recorte fechado no RQ-007

O Core mantém metadados relacionais de conteúdo (sistema, tipo no namespace do módulo, proprietário, versão e proveniência) e vínculos/snapshots por Sheet. Definições coesas são JSONB limitado, com contratos Zod e validação SQL do módulo; não são estado universal de ficha. FKs garantem compatibilidade de sistema. Metadados e snapshots usam RLS forçada e RPCs autorizadas. Dados de Técnica, Qualidade e Defeito permanecem colunas tipadas específicas em individualidades_private. Ver [contrato e limites](systems/individualidades/CONTENT_CATALOGS.md). A decisão deste recorte não generaliza um schema universal para RPGs futuros.

## Publicação oficial — RQ-008

18 básicas são definições de content_private.items com tipo do módulo basic_ability. A mesma referência oficial mutável/versionada já usada para habilidades escolhíveis alimenta o renderer. content_private.publication_commands guarda versões anterior/publicada, definições, autor, data e comando único. Não há migração de dados das Sheets, edição de tipos gerados ou concessão automática de cargos.

## Recorte físico de RQ-014

Scope: SYSTEM/INDIVIDUALIDADES. A tabela específica individualidades_private.techniques conserva as colunas de parâmetros e recebe construction nullable: documento fechado/versionado de extras com origem e até 32 Modificações, com configuração tipada. Contrato Zod, validação SQL, limites de tamanho e fontes oficiais verificadas no servidor. Não é payload genérico da Sheet nem engine de regras. Dados antigos permanecem null e construction_review não é reinterpretado. Snapshots privados não contêm catalog_id; não expor a biblioteca do criador. Conteúdo oficial usa o mesmo catálogo versionado do módulo.

## RQ-015 — Configuração de Técnica MD-02

Scope SYSTEM/INDIVIDUALIDADES. A tabela específica individualidades_private.techniques recebe configuration JSONB **fechado e versionado**, nullable para compatibilidade: 32 campos enumerados (consequência Extrema opcional para leitores anteriores)/limitados e validados em Zod e PostgreSQL, sem chaves arbitrárias ou resultados mecânicos confiáveis. Relação com item de ataque aponta somente instância do inventário da própria ficha, conferida no save existente. Metadados, membership e revisão continuam Core; RLS/grants e comando idempotente são os existentes. Cliente antigo que omite configuration conserva a versão armazenada. Limitações ganham tipo opcional do módulo, sem aceitar tipo em Aprimoramento. Não há backfill por prosa nem migração de dados antigos para cálculos novos. Migrations geradas 20261031180952_technique_editor.sql e 20261031234916_technique_extreme_consequence.sql; a consequência Extrema é opcional para preservar configurações anteriores; transferência de ownership usa CREATE transitório revogado imediatamente.
