# RQ-005 — Criar Sheet a partir de Template oficial

Scope: CROSS-CUTTING.

## Status

**REVIEW — 2026-10-28; criação persistida e UI de leitura implementadas.** O usuário autorizou avançar e confirmou o primeiro Template vazio (DECISION-063). A matriz, o dicionário inicial, a compatibilidade exata e o protocolo estão fechados em [SHEET_CREATION_CONTRACT](../core/SHEET_CREATION_CONTRACT.md). Execução na branch `rq/005-create-sheet-from-template`, worktree `.worktrees/spec-005-sheet-creation`. Fonte atual, fechamento do recorte e evidência parcial estão registrados abaixo. Há criação persistida e renderer compilado de leitura; edição permanece fora do RQ.

## Context

A plataforma possui arquitetura multi-RPG. O Core precisa criar um arquivo Sheet com proveniência e autoria seguras, e abrir a composição compilada indicada pelo sistema. O primeiro módulo é Individualidades. Uma Sheet comum não pode ser duplicada; sua origem é um Template oficial elegível.

As decisões arquiteturais aprovadas para este recorte são: DECISION-036 (referência a TemplateVersion imutável retida enquanto houver vínculo), DECISION-057 (persistência híbrida por agregados tipados, sem JSON irrestrito), DECISION-061 (inicialização do nome de personagem) e DECISION-062 (concessão explícita por Template e autoria exclusiva). Os designs existentes foram aprovados em DECISION-024 dentro dos viewports atuais; as cópias atuais da ficha tiveram a concisão visual aprovada em 2026-10-28. Gestão autoral de Templates fica fora desta execução. Aprovação visual não converte fixtures em defaults nem comentários em decisões resolvidas.

A edição atual e o estado vazio estão definidos em [CURRENT_RULESET](../systems/individualidades/CURRENT_RULESET.md) e no contrato do recorte. Transferência de autoria, publicação administrativa e edição da ficha permanecem fora do escopo e não bloqueiam o consumo de versão existente. A base de acesso RQ-003 foi incorporada por snapshot revisável dos arquivos, preservando o worktree original e sem copiar .env/credenciais; [proveniência](../sources/rq003-dependency-snapshot-2026-10-28.json). A incorporação não conclui os gates de persistência/UX deste RQ.

## Objective

Permitir que uma pessoa autenticada e autorizada consulte Templates oficiais disponíveis, escolha uma versão exata e crie uma Sheet utilizável, com sistema, proveniência, Owner inicial e estado inicial validado pelo módulo correspondente. A abertura da Sheet seleciona a composição pelo `system_id`, sem fallback para Individualidades.

## Business Rules

- [CORE-SHEET-007](../BUSINESS_RULES.md): Sheet genérica; tipo e conteúdo pertencem ao módulo.
- [CORE-SHEET-008](../BUSINESS_RULES.md): inicialização do nome de entidade Character de Individualidades.
- [CORE-TEMPLATE-001…007 e TEMPLATE-001…004](../BUSINESS_RULES.md): criação por Template, proveniência, concessão explícita e autoria exclusiva.
- [CORE-ACCESS / ACCESS-001…006](../BUSINESS_RULES.md): acesso validado server-side para conta autorizada.
- [CHAR-006](../BUSINESS_RULES.md): usuário solicitante é Owner inicial; Admin não ganha membership por operar o sistema.
- [CORE-SYSTEM-001/002](../BUSINESS_RULES.md): Core não importa regra de RPG; composição conecta módulo compilado.
- [CONTENT-003](../BUSINESS_RULES.md): conteúdo privado adicionado vira instância/snapshot no contexto da Sheet; não abrir biblioteca privada.

## Related Specs

- [SPEC-005 — Sheets](../spec/SPEC-005.md)
- [SPEC-006 — Permissions](../spec/SPEC-006.md)
- [SPEC-008 — Templates](../spec/SPEC-008.md)
- [SPEC-011 — Ruleset Mapping](../spec/SPEC-011.md)
- [SPEC-015 — Data Model](../spec/SPEC-015.md)
- [SPEC-016 — API Boundaries](../spec/SPEC-016.md)
- [SPEC-017 — Design System](../spec/SPEC-017.md)
- [DATA_MODEL](../DATA_MODEL.md)
- [Prontidão e gates](../core/SHEET_CREATION_READINESS.md)

Fechamento do recorte: [contrato de criação](../core/SHEET_CREATION_CONTRACT.md) especializa SPEC-006/008/015/016; DECISION-063 fecha os defaults; [fonte atual](../systems/individualidades/CURRENT_RULESET.md) especializa SPEC-011. PENPOT-184 vincula-se aos critérios 1/2/10; PENPOT-185 ao critério 9 (renderer real compilado; preview raster não é formulário); PENPOT-252/CALC-122 ao estado inicial e derivação de nível.

## Related ADRs

- [ADR-018 — Multi-RPG Platform Architecture](../adr/ADR-018-multi-rpg-platform-architecture.md)

## Penpot Reference

Arquivo `db879e1e-2a0e-810a-8008-d4337802dd47`.

- Página Core `ef0556d9-3493-80a9-8008-d9db5e373f65`, frame 30 `ef0556d9-3493-80a9-8008-d9dd92a63566` (Nova ficha, 1440×960) e frame 31 `ef0556d9-3493-80a9-8008-d9dd966e4a72` (Templates, 1440×960): visual aprovado; fixtures continuam demonstrativas.
- Frame 54 `ef0556d9-3493-80a9-8008-d9df534e639c` (desenho anterior de Templates e versões, 1440×960): visual aprovado em PENPOT-199 e preservado como histórico; a governança posterior está em DECISION-062. Cópia autoral e modal de concessões estão planejados como REVIEW, fora do aceite visual antigo deste RQ.
- Frame 40 `ef0556d9-3493-80a9-8008-d9de7eaebfd7` (integração Individualidades, 1600×1000): visual aprovado como preview não editável em PENPOT-198; PENPOT-185 documenta limites da integração.
- Frames fonte Ficha Geral e Individualidade na página `ebd0af5f-910d-80f4-8008-d45c69a7c160` receberam aprovação visual PENPOT-200/201. Comentários existentes permanecem fontes do módulo e não foram alterados.
- Em 2026-10-28, o usuário também aprovou visualmente a redução de textos de apoio nas cópias REVIEW atuais das páginas `Ficha Geral`, `Base da Individualidade`, `Técnicas`, `Evolução e equipamento` e `Talentos e Habilidades` (IDs e limites em [PENPOT_NOTES](../PENPOT_NOTES.md)). Foram preservados campos, regras, fórmulas, marcadores de edição e comentários. Nível continua calculado a partir da experiência acumulada (PENPOT-252); esse aceite de concisão não altera comportamento nem valida implementação.
- Frames 30/31 têm registro nas threads PENPOT-196/197, que receberam respostas complementares delimitando a aprovação ampla; não transformam fixtures em defaults ou comportamento novo.
- PENPOT-184 define identificação de sistema/proprietários, favoritos pessoais, busca autorizada, fixture de outro sistema, criação via Template e ausência de Duplicar em Sheet comum.
- Viewports aprovados para o shell: desktop 1440×960, laptop 1280×800, tablet landscape 1024×768. Mobile completo fora deste RQ.

## Scope

**Classification: CROSS-CUTTING.**

- Core: consulta de TemplateVersion elegível; criação e proveniência de Sheet; Owner inicial; transação/idempotência; navegação de volta ao editor.
- SYSTEM/INDIVIDUALIDADES: definição versionada do Template inicial e criação/validação do estado inicial de personagem.
- Composition: renderer e validador compilados são selecionados por `system_id`; Core e domain genérico não importam `systems/individualidades`.
- A mudança vertical precisa atravessar domain, contracts, armazenamento e RLS, operação server-side, feature web e evidência automatizada, quando o recorte for promovido a READY.

## Out of Scope

- Edição de atributos, técnicas, talentos, equipamentos, progressão ou outras mecânicas.
- Publicar, aprovar, editar ou retirar Template no painel Admin.
- Duplicar Sheet existente, importar/exportar, migrar versão ou compatibilidade de payload antigo.
- Compartilhar, alterar membership após criação, lixeira, histórico, restauração, autosave, offline e presença.
- Conteúdo personalizado, catálogo completo de conteúdo oficial ou builder visual.
- Suporte mobile completo, novo RPG ou engine/plugin runtime.

## Domain Changes

- Core mantém `RpgSystem`, `Template`, `TemplateVersion`, `Sheet` e membership/autorização genéricos; Sheet preserva `system_id`, `template_id`, `template_version` e `name` coerentes.
- `TemplateVersion` publicada é imutável e permanece resolvível enquanto uma Sheet a referenciar. Retirada bloqueia novas criações sem alterar Sheets existentes.
- A composição inicial cria Sheet, Owner e estado inicial do módulo como uma única operação lógica.
- Individualidades declara `sheet_type = character` e fornece construtor/validador tipado para o estado inicial. Nome de personagem recebe o nome enviado para Sheet uma vez; após criação, os campos são independentes.
- Nenhuma mecânica de Individualidades é adicionada ao Core. Não selecionar agora tabela por campo nem payload universal.

## Database Changes

Necessário na etapa de persistência desta execução. Aplicar DECISION-057: metadados, provenance, membership e dados que exigem integridade/consulta permanecem estruturados; payload só para subestruturas coesas com schema estrito/versionado e validação confiável.

O contrato do recorte fecha o dicionário lógico, invariantes, retenção de origem, transação e idempotência. A etapa de banco escolherá objetos/tipos físicos e provará constraints, grants/RLS, locks e migrations declarativas. Regenerar database types; não editar arquivo gerado manualmente.

## Security Impact

- Apenas usuário com sessão válida, conta ativa e acesso permitido à aplicação consulta/cria.
- Revalidar no servidor usuário, TemplateVersion publicada/elegível, sistema ativo/composição disponível e consistência de `system_id`/`template_id`/versão; IDs do browser não são autorização.
- Usuário solicitante recebe Owner inicial na mesma transação lógica; não adicionar System Admin como membro implicitamente.
- Falha/timeout não pode deixar Sheet sem Owner ou estado inicial parcial.
- Não enumerar templates ou sistemas fora do escopo autorizado; mensagens públicas seguem erros genéricos de acesso.
- Privacidade do conteúdo customizado não é alterada; nenhum vínculo à ficha abre biblioteca privada.

## Frontend Changes

- Feature de Templates lista versões elegíveis e sistema identificado; ação `+ Nova ficha` percorre sistema → Template/version → nome → criar.
- O formulário tem um único campo genérico “Nome da ficha”. O módulo inicializa o nome de personagem conforme CORE-SHEET-008 sem fazer o Core interpretar esse dado.
- Lista/grid preservam sistema e proveniência resumida; menu de Sheet não inclui Duplicar.
- Estado de envio/sucesso/falha é observável e não simula criação concluída antes da confirmação do servidor.
- Usar os designs e tokens aprovados; manter o módulo visual separado do shell.

## Backend Changes

- Operação server-side deve obter identidade pelo contexto autenticado confiável, carregar a versão exata e validar elegibilidade antes de criar.
- Um comando idempotente cria Sheet, membership Owner, dados iniciais e proveniência; resultado retorna identidade segura para abrir a composição do sistema.
- Contrato Core aceita apenas metadados genéricos; contrato do módulo valida payload de criação específico.
- Repetição do mesmo comando não cria duplicata; troca de usuário/versão/sistema na repetição é rejeitada.

## Acceptance Criteria

1. **Listar catálogo elegível:** dado usuário com conta ativa, acesso à plataforma e concessão explícita ao Template, quando abrir Nova ficha, então recebe somente versões publicadas/disponíveis de Templates concedidos em sistemas com módulo suportado.
2. **Conta/Template sem acesso:** dado usuário sem sessão/allowlist, conta desabilitada ou sem concessão explícita ao Template, quando consultar/criar, então a operação é negada pelo servidor sem revelar Templates não concedidos.
3. **Criação válida:** dado TemplateVersion elegível, quando criar com nome informado, então a Sheet preserva sistema/template/versão, recebe Owner solicitante e contém estado inicial válido do módulo.
4. **Nome específico:** dado Template Individualidades `sheet_type = character`, quando criar, então `Sheet.name` inicializa o nome de personagem; alterações posteriores de qualquer um não sincronizam automaticamente.
5. **Isolamento:** dado sistema A e identificadores de TemplateVersion de sistema B, quando o cliente alterar IDs ou payload, então a operação falha sem criar registros parciais.
6. **Versão retirada/inexistente:** quando criar usando versão retirada, inexistente, incompatível ou indisponível, então a operação falha e a proveniência existente não é afetada.
7. **Atomicidade:** dado falha em qualquer gravação, quando a operação termina, então não sobra Sheet sem Owner ou sem estado inicial coerente.
8. **Idempotência:** dado comando repetido por timeout/retry, quando o servidor receber a mesma chave e os mesmos dados, então retorna o mesmo resultado sem duplicata; conflito de payload é rejeitado.
9. **Composição:** dada Sheet criada com sistema suportado, quando abrir, então a UI do sistema correto é carregada; nenhum fallback para Individualidades é aplicado a sistema desconhecido.
10. **Sem duplicação direta:** dada Sheet normal, quando abrir menu de ações, então não há ação de duplicar; nova criação exige Template.

## Tests Required

| Critério | Evidência necessária quando implementado |
| --- | --- |
| Catálogo/identidade/eligibilidade | Testes unitários de regras e integração da operação server-side |
| Isolamento de sistema e tentativa de forjar IDs | Casos negativos de contrato, Data API/RLS e operação; negar cruzamento de sistema |
| Atomicidade/Owner/proveniência/retirada | Testes DB locais de transação, constraints e RLS com atores positivos/negativos |
| Idempotência e falha/retry | Testes concorrentes/integração da operação com chave idempotente |
| Estado inicial Individualidades | Testes do validador/construtor compilado usando versão oficial e fixture sintética |
| Renderer e fluxo visual | RTL/E2E nos viewports aprovados; comparar estados de loading/success/error sem alegar baseline inexistente |
| Acessibilidade | Teclado, foco, labels, erro e mensagens de estado nas telas incluídas |
| Documentação/contracts/typecheck/build | `pnpm check`, `pnpm check:docs`, `pnpm test:e2e` e gates de DB/Edge definidos no RQ READY |

A tabela descreve a cobertura exigida da entrega completa; a evidência parcial executada está registrada ao final, com seus limites.

## Dependencies

- Base de acesso incorporada do RQ-003 por snapshot. Antes de novas migrations/handlers, revisar sua composição com o schema de Sheets; os resultados históricos de Auth não comprovam RLS ou transação de Sheet. Status por etapa em [SHEET_CREATION_READINESS](../core/SHEET_CREATION_READINESS.md).
- DECISION-058 permanece fora do escopo desde que nenhuma migração/interpretação de payload antigo seja feita; compatibilidade do módulo suportado precisa ser declarada.
- Infra Supabase local, fixtures sintéticas, usuário autorizado local e autor designado do Template para publicar a versão oficial; recuperação/transferência de autoria continua pendente para fora do fluxo inicial.

## Migration Notes

O schema físico deste recorte está implementado nos arquivos declarativos `sheets_core.sql`, `sheets_individualidades.sql` e `sheets_operations.sql`. Versões referenciadas permanecem retidas; o módulo aceita somente o formato inicial e a fonte exatos declarados na versão. Rollback não pode retirar o último leitor compatível de Sheets existentes; a verificação será registrada na etapa de banco/UI. Nunca remover versão referenciada nem testar migrations/reset contra produção.

## Definition of Done

Critérios aceitos com matriz positiva/negativa; regras, decisões, comentários e fonte do estado inicial ligados; schema declarativo/migration/tipos/grants/RLS coerentes; operação transacional/idempotente; interface acessível nos viewports aprovados; testes locais aplicáveis aprovados; docs e evidências atualizadas. Conclusão exige todas as etapas; domínio/contratos isolados não concluem criação persistida nem integração visual.

## Execução parcial — 2026-10-28

- Primeiro bloco entregue: Core puro para nomes/eligibilidade, comando e resposta genéricos estritos; módulo Individualidades com inicializador vazio tipado e CALC-122; contrato específico estrito que rejeita conteúdo não validado, versão/fonte incompatível e campos derivados forjados.
- Primeiro Template vazio confirmado pelo usuário em DECISION-063. Fonte nova arquivada e verificada por SHA; edição antiga e suas transcrições preservadas como históricas. Threads 235–252 capturadas novamente no MCP, incluindo correção do nível manual.
- Base RQ-003 incorporada por cópia de 47 arquivos de runtime/DB/testes/docs com manifesto de hash. Scripts package.json conciliados; lockfile/dependências já existentes de Auth reutilizados. Nenhuma alteração no worktree de origem, commit, merge ou credencial copiada.
- pnpm install --offline --frozen-lockfile passou. Primeira validação antes da incorporação de Auth: pnpm check passou (docs, AST, lint, tipos, 50 testes Node e 4 web, build e scan de bundle).
- Prova Edge ampliada passou em public.ecr.aws/supabase/edge-runtime:v1.77.8: inicializador validado pelo contrato, limiar de XP executado e Owner forjado recusado; sem rede/portas. Container e bundle temporários removidos pelo runner.
- Banco/RLS/idempotência transacional de Sheet, catálogo/criação UI e renderer: ainda não implementados ou validados. Não apresentar os testes de domínio como prova de autorização server-side ou persistência. CALC-122 está pronto no pacote domain, mas ainda não ligado a uma edição de XP na UI.

Validação após incorporar Auth: `pnpm check` passou (50 testes Node, dos quais 20 novos do recorte; 4 testes web; docs/fronteiras/lint/tipos/build/scan). `pnpm test:e2e` passou 1/1, cobrindo somente a tela privada de Auth. A prova Edge ampliada passou; os 47 arquivos de origem conservaram seus hashes; `git diff --check` passou. [Registro estruturado](../sources/rq005-domain-contracts-2026-10-28.json). O bundle Auth preserva o aviso de aproximadamente 507 KB; nenhum baseline visual de Sheet foi gerado/aprovado por estes testes. Não houve nova migration, reset, mudança remota ou commit nesta execução.

## Entrega integrada — 2026-10-28

Implementados catálogo por concessão explícita, criação atômica de Sheet/Owner/estado inicial/comando, lista/grid, retorno à ficha e renderer Individualidades de leitura com cinco páginas. Retry explícito persiste somente o comando na sessionStorage por usuário; não é fila offline. Identidade, conta vigente, grant, versão e compatibilidade são revalidados no servidor. Nenhuma edição ou automação adicional foi acrescentada.

Evidência: [integração local](../sources/rq005-creation-integration-2026-10-28.json), 93 asserções pgTAP, oito pedidos HTTP simultâneos gerando uma Sheet, dois ordenamentos reais da corrida com revogação, isolamento negativo, conta desabilitada com JWT existente e cinco jornadas Chromium. As jornadas incluem 1440×960, 1280×800, 1024×768 e perda de resposta após commit seguida de reload/retry sem duplicação. RTL cobre quatro casos do formulário; suíte total: 50 testes Node e 8 web. Smoke Auth e prova Edge isolada também passaram.

Capturas locais em tmp/rq005-ui foram inspecionadas para legibilidade e overflow; não constituem golden baseline ou tolerância visual aprovada (DECISION-016). Tablet recolhe navegação em dialog nativo e apresenta painel em overlay. Fontes locais e licenças estão no [manifesto](../sources/rq005-font-assets-2026-10-28.json). Revisão pixel a pixel, mobile e auditoria completa de acessibilidade não são alegados por esta cobertura.

Migrations geradas por pg-delta, replay local e tipos gerados: o papel NOLOGIN sem BYPASSRLS é pré-requisito de cluster em supabase/roles.sql e migration própria; privilégios temporários CREATE para transferência de ownership são retirados ao final. A pequena ponte privada actor_id, de propriedade postgres, apenas lê auth.uid e não consulta dados; demais operações privilegiadas pertencem ao papel restrito sheet_api e respeitam RLS forçada. A CLI confirmou No schema changes found após comparação declarativa. Nenhuma alteração remota, commit ou deploy.

Próximo recorte: especificar a primeira operação de edição com contrato, permissões, revisão e persistência; não tornar este contrato inicial estritamente vazio um payload de atualização geral.


## Preparação do ambiente de uso local

As três migrations do RQ foram aplicadas ao projeto individualidades-site por migration up --local, sem reset. Uma fixture de Template em branco e concessão explícita foi preparada para a conta de teste local já autorizada; nenhuma ficha de usuário foi criada pelo provisionamento. Devido à reserva de portas do Windows, esta worktree usa API 55341 / DB 55342 / Studio 55343, mantendo volumes e app 5173. O usuário confirmou a presença do novo callback Google. A suíte automatizada usa outro projeto e portas 55321/55322, sem dados reais.
