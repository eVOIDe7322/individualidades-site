# RQ-005 — contrato de criação e estado inicial

Scope: CROSS-CUTTING. Fechamento do recorte em 2026-10-28. Regras: DECISION-036/057/061/062/063, CORE-TEMPLATE-006/007, CHAR-006 e IND-PROG-001. Fonte mecânica: [edição atual de Individualidades](../systems/individualidades/CURRENT_RULESET.md). Este documento especifica a operação; não afirma que banco ou UI já a executam.

## Catálogo e autorização

O catálogo mostra apenas Templates com concessão explícita ao `user_id` autenticado, conta ACTIVE, allowlist vigente, versão publicada e disponível e módulo compilado compatível. Autoria, System Admin e papel em outra Sheet não substituem a concessão para criar. O autor conserva as operações autorais de DECISION-062, que ficam fora da UI deste RQ. Transferência de autoria não bloqueia o consumo de uma versão já publicada e permanece fora do escopo.

| Ator/condição | Listar/selecionar Template | Nova criação | Ler Sheet existente |
| --- | --- | --- | --- |
| Sem sessão, fora da allowlist ou conta desabilitada | negar | negar | negar |
| Conta válida sem concessão ao Template | ocultar | negar | somente por membership vigente da Sheet |
| Conta válida com concessão e versão disponível/compatível | permitir | permitir | somente por membership vigente da Sheet |
| System Admin ou autor sem concessão de uso | sem concessão implícita | negar | sem membership implícito |
| Versão retirada/inexistente/incompatível | não selecionar | negar | versão original continua resolvível para Sheet autorizada |

Publicação significa conteúdo imutável disponibilizado pelo autor; retirada bloqueia novas criações e não apaga a versão. O primeiro registry é o conjunto de módulos compilados da aplicação, com correspondência exata de sistema, formato inicial e hash da fonte. Não exige uma entidade de administração dinâmica de sistemas. Estados físicos e seus nomes serão locais ao schema de execução; não criar um workflow de publicação neste RQ.

## Comando e resposta

`CreateSheetCommand` aceita somente `commandId` (UUID), `templateVersionId` (UUID) e `name` (texto após trim, 1–160 unidades UTF-16). O limite é técnico e deve coincidir em domínio, contrato e banco. Não recebe usuário, Owner, papel, sistema, dados RPG ou versão de schema escolhida pelo browser. O servidor obtém identidade da sessão e sistema/Template/configuração da versão imutável consultada.

Resultado confirmado: `sheetId`, `systemId`, `templateId`, `templateVersionId` e `name`. Os identificadores de entidades são UUIDs, exceto `systemId`, identificador estável textual do módulo. Datas/revisão e dados RPG, quando necessários na leitura, têm contratos próprios; não copiar uma linha interna de banco inteira para a resposta.

Erros de sessão/acesso/recurso indisponível não revelam existência de Templates privados. Conflito de chave idempotente é distinguível para o próprio ator autenticado, sem expor payload ou resultado de terceiro. Nenhum resultado de sucesso é mostrado antes do commit.

## Atomicidade, revogação e repetição

Uma operação transacional no PostgreSQL é a fronteira para criar Sheet, Owner, estado inicial e registro idempotente. Data API com quatro INSERTs separados não atende ao contrato. Não há chamada a provedor externo dentro dessa transação. Uma Edge, se necessária para executar o construtor TypeScript, coordena e valida; não confirma sucesso antes da transação nem aceita estado arbitrário do cliente.

1. Validar formato e sessão; revalidar allowlist/conta vigentes.
2. Serializar pelo par `(actor_user_id, command_id)`. Requisições concorrentes com a mesma chave aguardam o resultado da transação anterior.
3. Se já houve sucesso, comparar versão e nome normalizado. Mesmo comando retorna a mesma Sheet somente se o ator ainda puder lê-la. Payload diferente produz conflito. Não criar uma segunda Sheet.
4. Para comando novo, carregar a versão imutável, concessão, sistema e formato suportados; validar as relações, nunca IDs independentes enviados pelo browser.
5. Manter conta, concessão e disponibilidade consistentes até o commit usando locks compatíveis com revogação/retirada. A implementação declara ordem de locks e testa os dois ordenamentos da corrida: revogação antes impede criação; criação confirmada antes permanece válida.
6. Gravar Sheet, membership Owner do ator, estado inicial do módulo e resultado idempotente na mesma transação. Falha desfaz o conjunto. `created_by` não substitui membership.

Guardar o comando normalizado e o resultado concluído enquanto a Sheet existir; não expirar a deduplicação por relógio e permitir que um retry antigo recrie o arquivo. Solicitações sem commit não deixam sucesso persistido. Retry de sucesso após retirada da versão ou revogação de uso do Template continua sendo leitura da Sheet já criada, sujeita à conta e membership atuais; não é uma nova criação nem reabre o catálogo revogado.

## Dicionário lógico de dados

| Agregado | Dados estruturados necessários | Integridade e acesso |
| --- | --- | --- |
| Template | identidade, sistema, autor designado | autor não muda por campo enviado no comando; sem grant implícito |
| TemplateVersion | identidade, Template, rótulo da versão, publicação/retirada, formato do módulo e fonte | mesmo sistema da origem; conteúdo imutável; retenção enquanto referenciada |
| Concessão de Template | Template e `user_id` | unicidade do par; revogação vigente bloqueia criação nova |
| Sheet | identidade, nome, sistema, versão de origem, criador e tempos | proveniência imutável/coerente; metadados sem mecânicas RPG |
| SheetMember | Sheet, `user_id` e papel | par único; primeiro papel Owner e ator da sessão |
| Comando concluído | ator, UUID de comando, versão, nome normalizado e Sheet criada | par ator/chave único; resultado retido; não expor comandos alheios |
| Estado Individualidades | vínculo único à Sheet, formato inicial, nome de personagem e valores abaixo | mesmo sistema; leitura por membership; não expor biblioteca de origem |

Metadados, relações, nomes, XP, atributos, PT e recursos do módulo precisam continuar consultáveis/validáveis; o schema de execução deve usar relações e tipos explícitos para esses dados. Coleções vazias representam ausência de registros filhos, não uma tabela universal de campos. Um objeto TypeScript serializável não autoriza gravar a ficha inteira em JSONB. Subestruturas futuras em JSON exigem justificativa, schema estrito e versão próprios conforme DECISION-057.

Browser não recebe DML direto para montar uma Sheet parcial, criar Owner ou trocar proveniência. Preferir funções invoker. Se o caminho atômico exigir elevação, usar helper privado com proprietário NOLOGIN de privilégios mínimos, sem BYPASSRLS, `search_path` seguro, checks explícitos de ator/acesso e EXECUTE restrito; uma função pública não vira bypass geral. RLS e grants protegem também leitura direta e tabelas do módulo. A versão existente e o módulo devem validar o mesmo formato; uma validação TypeScript isolada não comprova validação no banco.

Referências técnicas consultadas: [funções Supabase](https://supabase.com/docs/guides/database/functions), [RLS Supabase](https://supabase.com/docs/guides/database/postgres/row-level-security). A prova de SQL/grants/locks depende da execução local, não desta especificação.

## Primeiro estado de Individualidades

Contrato fechado para **criação vazia**, não schema de um editor já completo. `schemaVersion = 1` é versão técnica do formato inicial, sem se confundir com TemplateVersion, edição do livro ou revisão da Sheet. O módulo declara `sheetType = character` e registra o hash da fonte atual como proveniência.

| Grupo | Valor inicial / significado |
| --- | --- |
| Nome do personagem | cópia única do nome normalizado da Sheet; depois independente |
| Campanha, relação de personalidade e anotações | `null`: ainda não informadas |
| XP e atributos | XP 0; Força, Velocidade, Inteligência, Carisma, Constituição, Técnica e Poder em 1 |
| Nível/proficiência | derivados de XP por CALC-122; não armazenar duas fontes editáveis |
| PT recebidos | 25; histórico de gastos vazio; não distribuir os 18 pontos de atributo nem efetuar compras |
| Variante, Personalidade, Especialização e Enfoque | `null`: nenhuma escolha automática |
| PV e PE atuais | `null` até registro/cálculo definido; temporários 0; não persistir máximos inventados |
| PI atual/máximo | `null`; reservado e temporário 0; desconhecido não é zero |
| Bônus escolhíveis | seis entradas manuais em 0; não aplicar efeitos de opções |
| Base, Fonte, recuperação, conversão e atributos de ataque/CD | texto/seleção não informados; bônus de ataque/CD em 0 |
| Perícias/treinos escolhidos, Qualidades, Defeitos, Talentos, habilidades, Técnicas, condições, RD/resistências, treinamentos e equipamento | coleções vazias; não copiar catálogos ou exemplos como registros do personagem |
| Dinheiro, Popularidade e Pontos de Sucesso | `null`: nenhum saldo concedido/informado; pacote de equipamento inicial não aplicado |

No contrato específico de criação, as coleções são estritamente vazias e escolhas estritamente `null`; futuras operações de edição deverão estender/versionar o contrato com elementos concretos. Não usar `unknown[]`, `any` ou JSON livre para antecipar conteúdo cujo domínio não foi fechado. O renderer inicial lê esse estado e mostra escolhas pendentes e valores não informados; não anuncia personagem concluído nem oferece edição fora do RQ.

## Evidência exigida e sequência de execução

1. Domínio puro e contratos: tabela de XP/limiares, inicializador sem dados de exemplo, ausência de escolhas/efeitos automáticos, nomes iniciais e invariantes da matriz. Casos negativos recusam payload com ator/Owner/estado RPG forjados e estado inicial adulterado.
2. Integração de base: incorporar a implementação revisável do RQ-003. Snapshot de 47 arquivos incorporado em 2026-10-28, com [manifesto de origem/hashes](../sources/rq003-dependency-snapshot-2026-10-28.json). A origem permanece não commitada e preservada; a composição com futuras tabelas de Sheet ainda deve ser provada.
3. Banco/RPC: schema declarativo, migration, reset LOCAL, tipos gerados, testes de grants/RLS, atomicidade, idempotência concorrente, retirada/revogação e isolamento. Nenhuma credencial real ou reset remoto.
4. UI: catálogo autorizado, Nova ficha, retorno à Sheet e renderer inicial compilado nos viewports aprovados, com loading/erro/foco/teclado e evidência visual. Não usar raster do Penpot como formulário funcional.

A etapa 1 pode começar após o fechamento do RQ. O sucesso dela não conclui os critérios de persistência, segurança integrada ou UX das etapas seguintes.
