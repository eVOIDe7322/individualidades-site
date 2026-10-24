# Modelo de dados — etapa conceitual

Status: **DRAFT; nenhum esquema de tabelas aprovado ou implementado**. Ordem obrigatória: livro → glossário → entidades → regras → relações → permissões → versionamento → modelo de dados → schema.

## Áreas candidatas

Identidade/perfil/estado; access_allowlist; papéis administrativos; fichas e membros; templates/versões; conteúdo oficial; conteúdo privado por owner_id; snapshots de conteúdo da ficha; revisões/histórico; links/sessões; consumo/auditoria.
Essas áreas sugerem organização futura de supabase/schemas por domínio, não nomes finais de tabelas ou enums SQL.

## Invariantes que o desenho deve suportar

- Ficha com N owners via relação de membership; não characters.owner_id como autorização única.
- Biblioteca privada com user_id validado no banco e RLS inclusive na alteração do dono.
- Snapshot de conteúdo independente, preservando semântica e versão, sem JOIN que revele biblioteca alheia.
- template_id/template_version preservados e revisão concorrente independente.
- trashed_at/trash_expires_at/trashed_by e auditoria de exclusão.
- Operação atômica de revisão/autoria e idempotência quando houver retry.
- Link e N sessões revogáveis, sem senha plaintext.
- Tipo de conteúdo composto não corresponde necessariamente a uma tabela por formulário.

## Entregáveis da SPEC-015

Dicionário de entidades/campos, tipos/nullability/unidades, chaves/constraints, política de exclusão, índices justificáveis, escopos API, grants, RLS por ação, transações/RPC, migrações de payload, retenção e testes de isolamento. Escolher normalização/JSON apenas após padrões de edição e consulta conhecidos.
Não adicionar SQL, enums ou dados oficiais para preencher diretórios. Bibliotecas Postgres e boas práticas deverão ser carregadas antes de escrever schema/políticas.
