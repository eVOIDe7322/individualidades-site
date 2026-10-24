# SPEC-008 — Templates

Status: DRAFT — invariantes conhecidas; governança do template oficial pendente.

## Objetivo

Especificar catálogo, versão publicada, seleção e criação de fichas a partir de templates.

## Regras definidas

- Somente template pode gerar ficha; não há duplicação arbitrária de fichas comuns (TEMPLATE-001).
- Deve existir ao menos um template oficial Individualidades (TEMPLATE-002).
- A criação registra `template_id` e `template_version` efetivamente selecionados.
- Nova versão não altera silenciosamente fichas existentes; migração, se criada, será operação explícita (TEMPLATE-003).
- `template_version` é independente de `character_revision`, `ruleset_version`, `schema_version` e `content_version` (VERSION-001).

## Fluxo proposto

1. Pessoa autorizada consulta versões publicadas e elegíveis.
2. Seleciona uma versão específica.
3. Sistema valida autorização e disponibilidade da versão no servidor.
4. Cria ficha e registra proveniência e membro(s) inicial(is), após fechamento de DECISION-022 e DECISION-034.

## Pendências bloqueadoras

- DECISION-022: quem aprova, publica e mantém o template oficial; como versões anteriores ficam selecionáveis.
- Definir condições de disponibilidade/retirada de versão sem apagar proveniência.
- Definir Owner(s) inicial(is) relacionados à criação (DECISION-034; gestão posterior conforme DECISION-001/002/003).
- Migração de versão permanece fora do primeiro fluxo e requer SPEC/RQ explícito.

## Proposta de governança para revisão

Para a primeira versão, limitar publicação a `System Admin` persistido; autoria/curadoria sem papel novo. Isso é recomendação alinhada ao painel administrativo já previsto, não decisão aprovada. Cada publicação cria identidade de versão imutável; retirada de elegibilidade não apaga proveniência nem atualiza fichas existentes. Confirmar no RQ de template que uma versão pode ser desativada para novas criações e definir se versões antigas continuam selecionáveis.

## Cenários de aceite futuros

- Versão inexistente, não publicada ou não elegível não pode originar ficha.
- Criação bem-sucedida guarda a versão selecionada mesmo depois de nova publicação.
- Dados/estrutura mantêm snapshot ou proveniência conforme modelo fechado em SPEC-003/012/015.
- Operação repetida não cria duplicata acidental; política de idempotência aguarda definição.

## Limites e conclusão

Não catalogar aqui todos os campos da ficha nem selecionar schema físico. Concluir após governança da publicação aprovada, modelo de proveniência especificado e autorização de criação fechada.
