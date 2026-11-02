# SPEC-008 — Templates

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Template pertence a RpgSystem e TemplateVersion pertence a Template. Sheet preserva os três vínculos consistentes. O Core governa criação/proveniência; estrutura interna é do módulo. Primeiro template oficial é de Individualidades.

Status: DRAFT — governança de autor e concessões por Template definida em DECISION-062; disponibilidade, transferência de autoria e persistência física ainda exigem RQ.

## Objetivo

Especificar catálogo, versão publicada, seleção e criação de fichas a partir de templates.

## Regras definidas

- Somente template pode gerar ficha; não há duplicação arbitrária de fichas comuns (TEMPLATE-001).
- Deve existir ao menos um template oficial Individualidades (TEMPLATE-002).
- A criação registra `template_id` e `template_version` efetivamente selecionados.
- Nova versão não altera silenciosamente fichas existentes; migração, se criada, será operação explícita (TEMPLATE-003).
- `template_version` é independente de `sheet_revision`, `ruleset_version`, `schema_version` e `content_version` (VERSION-001).
- Somente o autor designado do Template pode gerir concessões e criar/gerir suas versões; versões publicadas são imutáveis e retirada impede novas criações sem alterar fichas existentes (TEMPLATE-004 / DECISION-062).
- Consulta/seleção e criação por usuário exigem concessão explícita para o Template, além de acesso ativo à plataforma (CORE-TEMPLATE-006).
- Penpot não é prova automática de aprovação: designs atuais têm aceite explícito em DECISION-024; novas versões/capacidades exigem aprovação própria.

## Conceitos e ciclo de publicação

Template é uma origem permitida para novas fichas; `template_version` identifica a versão selecionada na criação. O produto exige ao menos um template oficial Individualidades. A criação registra a proveniência por referência a uma versão imutável retida enquanto houver Sheets vinculadas (DECISION-036). Se artefato indispensável ficar fora dessa versão, o RQ deverá justificar materialização/snapshot adicional.

| Conceito/etapa | Invariante conhecido | Questões ainda abertas |
| --- | --- | --- |
| Definição do template | Deve ser oficial e aprovado antes de originar ficha | DECISION-062 define autor/concessões; DECISION-024 registra somente o aceite visual dos frames originais |
| Versão publicada | Ficha nova registra identificador e versão efetivamente escolhidos | Referência imutável retida; integridade física no RQ (DECISION-036) |
| Elegibilidade de criação | Somente versões publicadas/disponíveis para novas criações, quando o usuário possui concessão explícita e o sistema é suportado | Rótulos de estado, disponibilidade e mecanismo de concessão ainda precisam de critérios por RQ |
| Ficha existente | Nova publicação não atualiza silenciosamente ficha nem proveniência | Referência imutável retida; snapshot adicional somente para artefato necessário fora dela (DECISION-036) |
| Migração | Não ocorre automaticamente | Processo explícito, impacto em dados, reversão e histórico; DECISION-006 |

Rótulos como `DRAFT`, `PUBLISHED`, `RETIRED` ou “selecionável” são estados de workflow possíveis, não enums aprovados. Esta SPEC não fixa seus nomes nem o significado de retirar versão do catálogo.

## Fluxo proposto

1. Pessoa autorizada consulta versões publicadas e elegíveis.
2. Seleciona uma versão específica.
3. Sistema valida autorização e disponibilidade da versão no servidor.
4. Cria ficha e registra proveniência e membro(s) inicial(is) conforme CHAR-006.

Cada etapa precisa falhar fechada: versão ausente, inelegível, não aprovada ou removida antes da criação não pode ser aceita pelo cliente como autorização. Validação e gravação devem usar a mesma versão confirmada pelo servidor, evitando troca de identificador entre seleção e criação. Atomicidade e idempotência serão detalhadas em SPEC-015/016 após decisão, sem definir endpoint/schema aqui.

## Pendências bloqueadoras

- DECISION-024: resolvida para os designs atualmente apresentados; novos estados/capacidades requerem aceite.
- Definir em SPEC/RQ os estados de disponibilidade/retirada sem apagar proveniência.
- DECISION-036: política conceitual resolvida; integridade referencial e retenção física serão critérios do RQ de dados.
- Gestão de Editor/Viewer por Owner de Sheet ACTIVE segue CORE-SHARE-005/RQ-022; gestão/saída posterior de Owners e autoridade sobre links seguem DECISION-001/002/017. Autoria inicial está fechada em CHAR-006.
- Migração de versão permanece fora do primeiro fluxo e requer SPEC/RQ explícito.

## Proposta de governança para revisão

Governança atual conforme DECISION-062: autor designado controla concessões e gestão/criação de versões; System Admin não herda autoria. DECISION-022 é histórico e foi substituída. Versões publicadas são imutáveis e retirada afeta novas criações. Pela DECISION-036, a versão imutável permanece retida enquanto houver Sheets que a referenciem. Transferência do autor continua pendente.

## Cenários de aceite futuros

- Versão inexistente, não publicada ou não elegível não pode originar ficha.
- Criação bem-sucedida guarda a versão selecionada mesmo depois de nova publicação.
- Alterar uma versão publicada não pode mudar o conteúdo efetivamente usado por fichas existentes; a referência imutável deve permanecer resolvível enquanto houver fichas vinculadas (DECISION-036).
- Versão retirada da seleção para novas fichas mantém a proveniência das fichas existentes; possibilidade de republicá-la exige operação administrativa explícita conforme TEMPLATE-004.
- Dados/estrutura mantêm proveniência da versão imutável; eventual snapshot adicional deve ser justificado pelo RQ conforme SPEC-003/012/015/DECISION-036.
- Repetir ou reenviar solicitação de criação não cria duplicata acidental; idempotência do comando será fechada em SPEC-016/RQ.

## Limites e conclusão

Não catalogar aqui todos os campos da ficha nem selecionar schema físico. Concluir após governança/aprovação/retirada fechadas; conteúdo da versão e compatibilidade das fichas existentes garantidos; seleção, criação e autoria inicial autorizadas; falha/idempotência definida; critérios e fontes ligados ao RQ. Nenhuma ficha pode depender de mutação silenciosa de versão publicada.

## Recorte executável RQ-005 — 2026-10-28

O [contrato de criação](../core/SHEET_CREATION_CONTRACT.md) fecha somente catálogo/eligibilidade, proveniência, estado inicial, atomicidade, idempotência e validação necessários ao [RQ-005](../rq/RQ-005-create-sheet-from-template.md). Detalhes físicos e provas locais são entregáveis de execução. As demais capacidades desta SPEC conservam seus gates. Transferência de autoria e UI de publicação não fazem parte do consumo de versão existente.
