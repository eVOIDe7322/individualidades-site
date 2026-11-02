# Conteúdo inicial de Templates — RQ-025

Scope: SYSTEM/INDIVIDUALIDADES, composto pelo ciclo Core.

Backend e interface de autoria estão implementados na branch `rq/025-template-authoring`, em REVIEW. Migrations e provas são locais; o banco de uso e produção não foram atualizados nesta execução.

## Persistência e autorização

`sheet_private.template_editorial_revisions` guarda identidade, versão, sequência, ator, instante e checksum. `TemplateVersion.head_revision_id` aponta uma única revisão corrente. O payload pertence a `individualidades_private.template_revision_definitions`, com FK para a revisão e validação pelo schema fechado do módulo. Referências oficiais são normalizadas em `template_revision_content`, com FKs de identidade/sistema/tipo para o catálogo.

O contrato Zod é projetado da matriz aprovada, sem estado de sessão, fórmulas locais ou biblioteca privada. O JSON Schema derivado é gerado por `node scripts/generate-template-definition-schema.mjs` e validado no banco com `pg_jsonschema`; refinamentos sem representação em JSON Schema são conferidos pelo validador do módulo. O limite operacional é 1 MiB por definição. Não há atualização direta de payloads: cada salvamento insere revisão e move o head na mesma transação.

As tabelas usam RLS forçada e não concedem acesso direto a `authenticated`, `anon` ou `service_role`. O papel de execução é `sheet_api`, sem login e sem bypass de RLS. As funções de composição revalidam acesso ativo e autoria designada; o cargo System Admin não concede leitura ou edição de conteúdo. Compartilhamento de Sheets não altera autoria de Templates.

## Operações

| RPC | Parâmetros / comportamento |
| --- | --- |
| `create_template` | `template_name`, `author_email`, `command_id`; somente System Admin ativo, autora existente/ativa/autorizada; cria entidade, draft e revisão inicial vazia atomicamente, sem grant de uso |
| `template_authoring` / `READ` | `template_id`, `version_id`; retorna a definição exata e `revisionId` |
| `template_authoring` / `HISTORY` | Retorna somente metadados de revisões da versão autorizada |
| `template_authoring` / `READ_REVISION` | `source_revision` deve pertencer à versão autorizada; retorna seu payload |
| `template_authoring` / `SAVE` | `command_id`, `expected_revision`, `definition`; escrita completa, CAS e idempotência; chave repetida com input diferente falha |
| `template_authoring` / `RESTORE` | Em draft, `source_revision` cria uma nova revisão corrente, preservando as posteriores |
| `template_authoring` / `COPY_REVISION` | Revisão de versão publicada/não retirada inicia um draft independente, com origem `EDITORIAL_REVISION` |
| `template_authoring` / `DISCARD` | Somente draft e head esperado; elimina versão, payloads e revisões atomicamente; recibo permite retry |
| `publish_template_revision` | `template_id`, `version_id`, `expected_revision`; congela exatamente o head confirmado usando o ciclo Core existente |

`create_template_draft` continua copiando a publicação escolhida. O fluxo existente recebe `headRevisionId` na listagem e usa a publicação com revisão esperada. Versões legadas sem revisão editorial conservam compatibilidade com o initializer compilado.

Locks seguem a ordem de acesso por email e depois Template. Publicar versus salvar respeita o commit que obteve o lock primeiro; o perdedor recebe conflito ou estado inelegível. Autorização é reavaliada dentro da transação.

Recibos de comandos guardam somente o hash do pedido e o resultado em IDs. Permanecem inclusive após descarte, para que reenvios antigos retornem o resultado original sem recriar payload ou produto. Não recebem a retenção de 90 dias da auditoria operacional.

## Criação de Sheet

A composição resolve a versão publicada autorizada, cria Sheet e primeiro Owner e materializa a revisão do módulo na mesma transação. Reutiliza `character_sheets`, perícias e coleções existentes. O nome vem do comando Core; usos começam sem consumo, fórmulas ficam vazias e os recursos da sessão mantêm o initializer vazio. A revisão inicial da Sheet continua zero.

Conteúdo oficial conserva os IDs selecionados e acompanha o catálogo corrente conforme RQ-007; a biblioteca privada nunca é importada. Estado de cada Sheet é independente: editar uma instância não modifica o Template ou outras fichas.

## Auditoria e evidências

Salvamentos e descarte registram metadados em `template_authoring_audit`, sem payload ou texto narrativo. Leitura é reservada a `access_operator`; retenção de 90 dias usa o job já existente de limpeza. Revisões editoriais permanecem durante a vida da versão e são removidas em cascata somente no descarte autorizado de draft.

Prova: [validação local](../../sources/rq025-template-authoring-validation.json), 44 assertions pgTAP, três corridas reais entre transações e regressão completa de banco com 250 assertions. A suíte cobre referências privadas/inválidas, separação Admin/autora, retry, conflito, restauração, publicação, materialização, rollback de falha do módulo, atualização oficial e descarte. Typechecks de contracts/web, lint dos arquivos alterados, 63 testes web, 89 testes Node, build, scan de secrets, documentação e fronteiras passaram; a convergência declarativa terminou com `No schema changes found`. Security Advisor da fixture não encontrou problemas. A jornada Chromium integrada passou; isso não substitui a comparação ao vivo com o Penpot, ainda indisponível pelo MCP.

Para reproduzir: `node scripts/rq005-local-fixture.mjs start`, `node scripts/rq005-local-fixture.mjs reset` e `node scripts/test-rq025-template-authoring.mjs`. O helper verifica projeto/portas da fixture; nunca usar esses comandos contra o ambiente de uso.

Fontes técnicas consultadas: [pg_jsonschema](https://supabase.com/docs/guides/database/extensions/pg_jsonschema) e [schemas declarativos](https://supabase.com/docs/guides/local-development/declarative-database-schemas). O manifesto `.pgdelta-export.json` explicita a ordem de carga para transferir ownership após a criação das funções; as migrations concedem CREATE temporariamente e revogam ao terminar.

## Interface e prévia

- `/admin/templates/new`: System Admin cria o Template e designa conta existente, ativa e autorizada. Não recebe grant ou autoria implicitamente.
- `/templates/:templateId/versions/:versionId/edit`: autor prepara identidade/base, XP, sete atributos, 23 perícias, combate e coleções. Reutiliza os seletores, catálogos oficiais e editor de Técnicas existentes; biblioteca privada e dados de sessão ficam excluídos.
- Prévia ao lado e ficha completa somente leitura usam os cálculos e componentes existentes. A prévia publicada consulta a definição da versão selecionada, em vez do initializer vazio. Versões com formato/chave/hash não suportados falham fechadas.
- Histórico consulta metadados e conteúdo mediante autoria. Restaurar draft acrescenta revisão; escolher revisão de publicação cria outro draft. Publicar confirma o head salvo. Descartar remove apenas draft e revisões.
- Campos não são substituídos por refetch ao trocar de aba. Navegação com edições pede confirmação, inclusive Back; `useBlocker` usa o data router público do React Router. `beforeunload` cobre saída do documento. Conflito preserva o formulário e exige recarga explícita; resposta perdida reenvia o mesmo comando.

`read_individualidades_template_catalog` exige autoria designada e retorna apenas conteúdo oficial. `read_individualidades_template_preview` exige acesso ativo, publicação elegível e grant explícito; ser autor ou Admin não basta. O materializador preserva nulos internos da configuração das Técnicas, omitindo somente nulos no nível do registro onde o schema existente exige defaults.

Prova UI: [jornada local](../../sources/rq025-template-ui-validation.json), screenshots em `tmp/rq025-ui`. Inclui Técnica com Modificação oficial, modal preservado ao trocar de aba, navegação protegida, duas abas em conflito, retry sem duplicação, histórico/restauração, descarte cancelado/concluído e criação independente de Sheet. Desktop 1440×960; 1024×768 valida apenas fluxo/overflow, sem inferir aceite visual responsivo. O MCP não conectou nesta execução; nenhum frame/comentário foi alterado.

Comando: `node scripts/test-rq025-ui-local.mjs`. O runner inicia/reset apenas a fixture guardada e encerra seus serviços ao terminar. Para depuração, `RQ025_KEEP_FIXTURE=1` preserva exclusivamente a fixture; `RQ025_REUSE_FIXTURE=1` evita reset. Nunca configurar produção. Sem testes de Edge Functions adicionais: o recorte usa RPCs Postgres, sem alterar código Edge.
