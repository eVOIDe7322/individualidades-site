# SPEC-015 — Modelo de dados

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Mapear Core e dados específicos separadamente; comparar opções sem selecionar armazenamento. Não criar sheets.strength/power/quirk nem sheets.data irrestrito. Justificar dados consultáveis, relações, validação e migrations antes de SQL.

Status: DRAFT para o modelo de dados geral; o subconjunto de acesso RQ-003 tem schema físico implementado em branch.

### Subconjunto implementado pelo RQ-003 — 2026-10-27

O escopo de acesso controlado adotou três tabelas privadas: `app_private.authorized_emails`, `account_access` e `access_audit_events`. As duas primeiras têm grants SELECT limitados ao `supabase_auth_admin`; nenhuma tabela de auditoria é acessível via Data API. A retenção usa `expires_at` e pg_cron; os eventos administrativos são transacionais para mutações no mesmo banco. A especificação completa do Core continua DRAFT; esta escolha não define persistência de Sheet/conteúdo nem decisão geral JSONB/relacional. SQL e evidências locais em [ACCESS_READINESS](../core/ACCESS_READINESS.md#implementação-rq-003--registro-de-execução--2026-10-27).

## Objetivo

Revisão do recorte RQ-003 em 2026-10-27: o usuário aprovou o envelope semântico, minimização, limite de atomicidade na mesma base, limpeza confiável aos 90 dias e leitura por operador externo autenticado; veja [ACCESS_READINESS](../core/ACCESS_READINESS.md#fechamento-aprovado-do-recorte-rq-003--2026-10-27). Este fechamento não escolhe tabelas, tipos, grants, scheduler ou provedor da credencial. Demais recortes de DECISION-013 continuam abertos.

Converter domínio, permissões e versionamento fechados para uma capacidade específica em um dicionário de dados verificável. Só então definir schema declarativo, constraints, grants/RLS, índices e transações necessárias. Não desenhar o banco antes das entidades, regras e acessos.

## Regras de escopo

- Fonte de estrutura conceitual: [DATA_MODEL](../DATA_MODEL.md); fontes de regra/produto não são substituídas por este documento.
- Um RQ pode fechar e modelar seu subconjunto de dados sem declarar o domínio inteiro final.
- Campos de Penpot informam UX e comportamento, mas não determinam tabela ou armazenamento.
- Não usar tabela `sheets.owner_id` como única autorização; ficha suporta múltiplos Owners via associação de membro (CHAR-001).
- Não presumir tabela por aba/tela/formulário; relação entre agregado e tabela precisa de justificativa em consulta, transação e ciclo de vida.
- Offline queue vive em IndexedDB e não é revisão/snapshot de servidor por padrão (SAVE-003; DECISION-038).
- Tipos TypeScript do banco são gerados e não são entrada nem destino de modelagem manual.
- Nenhum SQL/migration de produto é autorizado por esta SPEC ainda.

## Áreas conceituais registradas

O mapa de dados lista conceitos, relações e invariantes; não afirma que todos virão a ser tabelas. Áreas presentes:

1. Identidade/Auth, allowlist, estado da conta, administração, permissões e consumo pago.
2. Ficha/arquivo, membership/papéis, conteúdo RPG e ciclo ACTIVE/TRASHED.
3. Template oficial/versionado e proveniência de criação.
4. Definições de conteúdo oficial/privado e instâncias isoladas na ficha.
5. ShareLink/ShareSession aparecem apenas como conceitos da proposta histórica SPEC-007; fora do escopo atual por DECISION-017 e não candidatos ao schema ativo. Compartilhamento ativo usa SheetMember.
6. Revisões, snapshots históricos e auditoria.
7. Fila de alterações local, fora do banco de produto.

O mapa [DATA_MODEL](../DATA_MODEL.md) também registra relações e identificadores conceituais. Membership, origem de template, instância privada copiada para ficha, autoria/revisão e condição ativa têm fronteiras distintas; links/sessões são apenas históricos e não entram no schema ativo. Cardinalidades não confirmadas permanecem explícitas como pendência; isso não impede SPEC conceitual nem autoriza completar o modelo físico por inferência.

Domínio RPG continua incremental em SPEC-011. Campo ou catálogo sem fonte revisada não entra em schema oficial por inferência.

## Entradas necessárias por RQ

Antes de modelar a capacidade, registrar:

| Entrada | Fonte exigida | Gate |
| --- | --- | --- |
| Entidades, termos e cardinalidades conceituais | SPEC-002/003, BUSINESS_RULES, fontes BOOK/Penpot pertinentes | Termo e relação não ambíguos para a capacidade |
| Atores e operações permitidas/negadas | SPEC-004/006/007 e SECURITY | Nenhum `?` na ação incluída |
| Origem, destino e proveniência de conteúdo | SPEC-008/009/010 | Snapshot/referência/versão definidos para esse RQ |
| Ciclo de vida, exclusão e retenção | SPEC-005/012/014 | Efeitos e dados que precisam sobreviver fechados |
| Escrita e concorrência | SPEC-012/013/016 | Revisão, idempotência, atomicidade e autorização delineadas |
| Catálogo e regras mecânicas | SPEC-011, BOOK-ID, CALC se aplicável | Cobertura da seção explícita; automação validada para o campo |
| Execução Supabase | versão/config local, docs atuais e `supabase/AGENTS.md` | Skill Supabase/Postgres; fluxo declarativo e testes locais definidos |

Pendências não relacionadas podem permanecer abertas. DECISION-REQUIRED que mude identidade, ownership, autorização, ciclo de vida ou proveniência da entidade do RQ bloqueia sua modelagem física.

## Artefatos de saída por capacidade

O pacote de design de dados para um RQ futuro deve conter:

1. Dicionário de campos: nome semântico, fonte/regra, significado, unidade, formato, nulabilidade, origem (manual/derivado/sistema), validação, sensibilidade, retenção e consumidor.
2. Relações/cardinalidades conceituais fechadas, com ligação ao agregado/transação; explicar se limite físico diverge do conceito.
3. Chaves e constraints justificadas pela integridade, idempotência ou business rule; referências entre usuário/conteúdo/ficha compatíveis com a política de exclusão.
4. Matriz de permissões para cada objeto exposto, separando GRANT e RLS; UPDATE/INSERT protegem valores antes e depois da mudança.
5. Inventário de Data API, RPC, views e Edge Functions; grants `EXECUTE`, contexto invoker/definer, search path e acesso público revisados.
6. Índices vinculados a consultas/joins medidos ou esperados no RQ; não indexar todo campo nem FK sem analisar carga/padrão.
7. Transações que preservem consistência entre dado, autor, revisão, snapshot e operações compostas.
8. Ciclo de exclusão/retention e migração, incluindo comportamento de referências e recuperação quando aprovado.
9. Schema declarativo/migration gerada revisados, seed sintético e testes pgTAP para sucesso e negações.
10. Tipos gerados revisados e fonte de geração registrada; nenhum tipo de banco editado manualmente.

Antes das escolhas físicas, o pacote deve também listar as relações e identificadores conceituais usados pelo RQ, cardinalidade conhecida, cardinalidade ainda aberta e qual operação exige cada vínculo. Uma pergunta aberta bloqueia o desenho físico somente quando altera a autorização, identidade, proveniência, ciclo de vida ou consistência da capacidade implementada.

Esses itens descrevem saída futura. Não criam formato, nomes SQL ou comportamento que não esteja fechado na SPEC/regra relevante.

## Constraints, tipos e índices: critérios, sem escolhas prematuras

- Toda constraint deverá apontar para regra de domínio/segurança, relação ou idempotência que garante.
- Tipo e nulabilidade devem refletir semântica (por exemplo, distinguir desconhecido de zero, manual de derivado, atual de máximo e unidade), sem copiar tipo de input HTML.
- Defaults só são usados quando há valor inicial de produto definido; não converter ausência em zero/false silenciosamente.
- Chave natural vs surrogate, UUID vs identity, enums vs texto validado, JSON vs colunas relacionais e políticas ON DELETE ficam sem decisão até análise do RQ.
- Indexação parte de filtros, ordenação, relações e tamanho esperados; verificar uso e custo após implementação local.
- Grants controlam alcance a objeto; RLS controla linhas; views/RPC/funções privilegiadas requerem análise separada segundo SPEC-014.

## Condições conhecidas que afetam modelagem

- Identidade de propriedade é `user_id`, não email (AUTH-002).
- Conteúdo custom privado pertence ao criador; associar instância a ficha não abre biblioteca de origem (CONTENT-002/003).
- Ficha preserva template escolhido; migração de versão não ocorre silenciosamente (TEMPLATE-002/003; DECISION-036).
- `template_version`, `sheet_revision`, `ruleset_version`, `schema_version` e `content_version` são eixos separados (VERSION-001).
- Histórico registra `sheet_id`, revisão, timestamp e ator; retenção aproximadamente 30 dias, sem snapshots permanentes sem requisito (VERSION-002/003).
- Link/token constam apenas da proposta histórica SPEC-007; fora do escopo atual por DECISION-017. Se forem reconsiderados, revisar escopo, elegibilidade, expiração e revogação antes do schema.
- Operações offline revalidam identidade/permissão/revisão ao sincronizar; política local em DECISION-009/030/038.
- Exclusão definitiva e auditoria dependem de autorização e decisões de retenção/conta (TRASH-003/004; DECISION-013/020/031).

## Dependências

SPEC-003/004/005/006/007/008/009/010/011/012/013/014/016. FONTES em `SOURCES.md`; recomendações do PostgreSQL/Supabase devem ser revisadas no RQ com as skills aplicáveis e versão/config usada.

## Critério de conclusão

Para o subconjunto do RQ: domínio e cardinalidades rastreáveis; dicionário campo-a-fonte validado; constraints/tipos/índices justificados; decisões críticas fechadas; grants/RLS e operações privilegiadas revisados; estratégia de transação/retention/migração explícita; schema declarativo e migration equivalentes; reset LOCAL, pgTAP/RLS e types gerados aprovados. Fora disso, não marcar o domínio inteiro como concluído nem criar objetos de produção.

## Recorte executável RQ-005 — 2026-10-28

O [contrato de criação](../core/SHEET_CREATION_CONTRACT.md) fecha somente catálogo/eligibilidade, proveniência, estado inicial, atomicidade, idempotência e validação necessários ao [RQ-005](../rq/RQ-005-create-sheet-from-template.md). Detalhes físicos e provas locais são entregáveis de execução. As demais capacidades desta SPEC conservam seus gates. Transferência de autoria e UI de publicação não fazem parte do consumo de versão existente.
