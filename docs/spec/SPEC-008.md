# SPEC-008 — Templates

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Template pertence a RpgSystem e TemplateVersion pertence a Template. Sheet preserva os três vínculos consistentes. O Core governa criação/proveniência; estrutura interna é do módulo. Primeiro template oficial é de Individualidades.

Status: DRAFT geral. O recorte de gestão autoral RQ-024 está concluído e integrado localmente em `main` nos commits `7a4d654` e `3b1b950`; o usuário encerrou sua revisão em 2026-11-02. O aceite visual cobre somente desktop 1440×960 nos frames 55–58; outros viewports e teclado/foco não foram validados. DECISION-062/068–073 permanecem registradas. A autoria do conteúdo tipado de Individualidades continua especificada separadamente no RQ-025.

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

Governança atual conforme DECISION-062: autor designado controla concessões e gestão/criação de versões; System Admin não herda autoria. DECISION-022 é histórico e foi substituída. Versões publicadas são imutáveis e retirada afeta novas criações. Pela DECISION-036, a versão imutável permanece retida enquanto houver Sheets que a referenciem. Se o autor ficar inelegível, gestão suspende até recuperação administrativa explícita e auditada, sem transferência automática.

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

## Recorte proposto — gestão autoral de acesso e versões

Scope: **CROSS-CUTTING**. O Core governa identidade, concessões, autoria, permissões e proveniência de TemplateVersion. Cada módulo de RPG fornece o editor tipado do conteúdo interno de suas versões. Esta proposta não cria builder universal nem editor de regras no Core.

### Acesso e descoberta

- O autor designado pode abrir a área de gestão do Template e administrar seus grants mesmo quando não possui grant de uso para criar uma Sheet. Gestão autoral e uso são capacidades distintas.
- Cada grant concede apenas o direito de listar/selecionar aquele Template e solicitar uma Sheet a partir de uma versão elegível. É binário e individual por `user_id`; não concede papel de Editor/Viewer, acesso a Sheets existentes, acesso ao sistema inteiro nem acesso geral à plataforma.
- System Admin não recebe autoria ou uso implícito. Membership em outra Sheet, grant em outro Template e pertencer ao mesmo RPG também não conferem acesso.
- Para consumir o Template, a pessoa precisa manter conta ACTIVE, autorização atual de acesso à plataforma e grant vigente. Remover o grant bloqueia descoberta e novas criações daquele Template; não remove Sheets, memberships ou conteúdo já criado.
- A interface separa “Templates que posso usar” de “Templates que gerencio”. O primeiro segue concessão explícita; o segundo identifica somente Templates em que o usuário é `author_user_id`.
- A tela apresenta lista de pessoas concedidas e ação de remover. O modal concede uma capacidade sem papéis adicionais e deixa explícito que não envia convite de acesso à plataforma.

### Autoria e versões

- Somente o autor designado do Template pode criar e gerir versões e conceder/remover grants. Cada TemplateVersion registra autoria. System Admin não pode substituir o autor por causa do cargo.
- Uma versão em edição pode ser alterada pelo autor antes da publicação. Publicar torna seu conteúdo imutável; alteração posterior exige outra versão. Não presumir aprovação separada por Admin ou por curador.
- Retirar uma versão impede novas criações com ela e preserva a versão enquanto houver Sheets que a referenciem. Nenhuma Sheet ou membership existente é migrada/removida automaticamente.
- A lista pode expor separadamente estado da versão, autoria e disponibilidade para novas criações. “Atual” é uma indicação de produto/UX a fechar; não é sinônimo de maior número nem elimina outras versões publicadas elegíveis.
- A ação “Criar nova versão” abre o editor fornecido pelo módulo associado ao Template. Dados e validações específicos continuam tipados no módulo. O Core não interpreta conteúdo RPG.

### Autorização e segurança

- Toda leitura administrativa do Template e toda mutação é autorizada no servidor contra sessão atual, conta/allowlist, `author_user_id`, Template alvo e versão alvo. O cliente não fornece ator, autor, proprietário, cargo, sistema ou publicação confiável.
- A consulta de concessões limita-se ao Template autorizado. IDs de outro Template, `user_id` forjado, Admin sem autoria e Editor/Viewer de Sheet são recusados sem revelar se o alvo existe.
- Revogação de grant e retirada de versão são serializadas com criação de Sheet. Se a revogação/retirada confirma primeiro, uma nova criação falha; se a criação confirma primeiro, a Sheet permanece válida com sua proveniência.
- Escrita de versão e transição de publicação são atômicas. Versão publicada não pode ser atualizada no lugar; reenvio concorrente não publica ou cria duas versões acidentalmente.
- A definição imutável permanece retida enquanto referenciada por Sheets. Estratégia relacional/híbrida, constraints, RLS, grants SQL, idempotência e formato físico de `TemplateVersion` pertencem ao RQ, sob SPEC-014/015/016 e ADR-018.

### Critérios para o RQ de implementação

1. Autor vê e administra somente os Templates em que é o autor designado; Admin sem autoria e usuários com grant de uso não veem operações autorais.
2. Autor adiciona e remove grant individual para o Template correto. A mutação de grant não convida à plataforma e não altera nenhuma Sheet existente.
3. Conta sem acesso ativo à plataforma, sem grant, desabilitada ou revogada não lista/seleciona o Template nem cria Sheet. A revogação concorrente com criação respeita a ordem definida acima.
4. Usuário com grant não pode gerir versões/grants. Admin não obtém essa autoridade por cargo. User ID ou Template ID forjado falha fechado.
5. Autor cria uma versão em edição, altera apenas conteúdo ainda não publicado e publica atomicamente. Depois de publicada, qualquer tentativa de mutação direta é recusada.
6. Retirada bloqueia novas criações sem quebrar Sheets existentes; a versão continua consultável por elas e não muda de conteúdo.
7. Falhas/concorrência não deixam versão parcialmente publicada, grant parcial ou resultado inconsistente. Testes negativos cobrem autorização, enumeração e isolamento entre Templates.
8. O editor de conteúdo específico é o compilado pelo `system_id`; nenhum campo mecânico de Individualidades entra no Core.

### Design Penpot — aprovado visualmente em desktop

Na página `CORE PLATFORM / APP SHELL`, os frames 55–58 são uma proposta nova e separada. Os frames 31 e 54 aprovados permanecem inalterados e seus comentários PENPOT-197/199 continuam limitados ao visual dos frames originais. Comentários novos e seus frames: PENPOT-268/55, PENPOT-269/57, PENPOT-270/56 e PENPOT-271/58. O usuário aprovou os frames 55–58 somente para o visual desktop 1440×960 em 2026-11-02; isso não aprova outros viewports nem substitui os contratos de implementação.

- 55: lista de grants do Template e remoção individual.
- 57: diálogo de concessão, deixando claro que o grant não envia convite e não dá acesso a Sheets existentes.
- 56: lista de versões, autoria, disponibilidade e retirada.
- 58: preparação de uma nova versão e passagem ao editor do módulo.

Comentários anexados aos quatro frames registram comportamento e fronteiras. Os dados de demonstração continuam sem valor de regra/default.

### Fechamento para o próximo RQ

DECISION-062/068–072 e aceite visual desktop estão fechados. Todas as versões publicadas e não retiradas são elegíveis; autor escolhe “Atual” explicitamente; retirada é terminal. Múltiplos rascunhos com IDs próprios são permitidos. O RQ implementa serialização de publicação e concorrência de grant/revogação/publicação/criação, sem alterar essas regras.

A capacidade não escolhe estratégia física de persistência. O RQ deve justificar migration, constraints, RLS/RPC ou serviço confiável, retenção das versões referenciadas e testes negativos conforme SPEC-014/015/016 e DECISION-036. Auditoria aplica o envelope de CORE-AUDIT-001: somente mutações concluídas; ator, alvo opaco, operação, instante UTC, motivo obrigatório e resultado; atomicidade no mesmo banco; retenção de 90 dias; leitura por operador externo autorizado. Design aprovado não aprova teclado, responsividade, implementação nem estados não representados.

### Critérios mínimos do RQ vertical

1. Somente conta existente, ativa, autorizada à plataforma e com grant explícito pode descobrir/selecionar o Template e criar Sheet; sem grant, admin ou grant em outro Template não concede acesso.
2. Somente o autor designado administra grants e versões. Recuperação de autoria exige operação explícita/auditada por System Admin autorizado, sem transferência automática.
3. Grant aceita email completo e não oferece diretório/autocomplete. Conta inexistente, inativa e não autorizada têm resultado indistinguível; mutação revalida elegibilidade e limita/audita tentativas.
4. Revogar grant bloqueia novas seleções/criações, sem remover Sheets, memberships, revisions ou proveniência existentes.
5. Nova versão copia uma publicação escolhida para rascunho independente. Rascunhos não recebem rótulo publicado; publicar atribui inteiro sequencial único por Template, ordenado numericamente e nunca reutilizado.
6. Versão publicada é imutável; retirada bloqueia nova criação e preserva referências existentes. Mudanças concorrentes falham fechadas ou são serializadas sem estado parcial.
7. Provas cobrem isolamento por Template, não enumeração, replay/idempotência, corrida entre revogar grant e criar Sheet, corrida entre publicar/retirar/criar e preservação das referências antigas.
8. UX e implementação usam os boards 55–58 aprovados, com RQ incluindo viewport, teclado/acessibilidade e comportamento dos estados não desenhados antes de declarar cobertura visual completa.

Este handoff fecha as decisões de produto e o visual representado. O usuário autorizou iniciar a implementação local na branch isolada `rq/024-template-access-versioning`; isso não autoriza aplicação em produção.

### Recorte de execução RQ-024 — DECISION-073

RQ-024 implementa exclusivamente grants e ciclo de versões no Core. A nova versão copia a definição publicada sem alterá-la. Não existe editor do payload nesta entrega; cada sistema receberá um RQ próprio para o editor tipado. Isso evita introduzir um builder universal ou contrato de edição RPG no Core.
