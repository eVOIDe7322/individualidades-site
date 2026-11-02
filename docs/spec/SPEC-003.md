# SPEC-003 — Mapa de domínio

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

O mapa específico de personagem/atributos/Técnicas abaixo pertence exclusivamente a systems/individualidades. As relações genéricas e a direção Core ← módulo estão em DOMAIN_MODEL e ADR-018. Não derivar agregado universal desse mapa.

Status: DRAFT — mapa conceitual do primeiro fluxo; não define tabelas nem fecha o domínio RPG completo.

## Objetivo

Descrever conceitos, fronteiras, relações e invariantes antes de qualquer modelo físico. Separar conceitos de acesso/produto das regras mecânicas do livro e distinguir campos descritivos de automações candidatas.

## Fronteira do fluxo

O primeiro fluxo proposto liga quatro contextos conceituais: acesso à aplicação; governança/seleção de template; arquivo colaborativo de ficha; revisão e persistência. Os dados RPG da ficha são conteúdo do domínio, mas o recorte de criação não dá licença para modelar todo o sistema de regras.

O mapa de fluxo abaixo é detalhado para a proposta do primeiro recorte. Para não confundir esse recorte com o domínio inteiro, os demais contextos conhecidos do produto são registrados em “Contextos do domínio completo” e terão relações detalhadas nas SPECs responsáveis.

## Mapa conceitual

```mermaid
flowchart LR
  Person[Pessoa] --> Identity[Identidade autenticada: user_id]
  Identity --> Account[Conta e estado]
  Allowlist[Autorização prévia de acesso] -. valida .-> Identity
  Admin[Autorização de admin] -. administra .-> Allowlist
  Admin -. governança pendente .-> TemplateVersion[Versão de template oficial]
  Template[Template oficial] --> TemplateVersion
  TemplateVersion -->|origina| File[Ficha / arquivo]
  File --> Member[Membro e papel]
  Identity --> Member
  File --> Profile[Dados do personagem]
  File --> Revision[Revisões e histórico]
  Member -->|autoriza conforme papel| File
```

Linhas tracejadas representam responsabilidade conceitual com autoridade ainda pendente. O diagrama não determina FKs, cardinalidade física, mecanismo de login ou schema.

## Conceitos e invariantes

| Conceito | Responsabilidade | Relações/invariantes conhecidos | Pendências / fonte |
| --- | --- | --- | --- |
| Pessoa e identidade autenticada | Representar ator humano validado, com identificador persistente `user_id`. | Email não é chave de propriedade; autenticação não concede automaticamente acesso ao app. | Vínculo do provedor e allowlist: DECISION-018; AUTH-001/002 |
| Allowlist | Expressar autorização prévia de acesso ao app. | Distinta de membership de ficha, permissão de IA e admin; verificação server-side. | Fluxo de identidade: DECISION-018; ACCESS-001/002 |
| Conta | Estado operacional da identidade. | ACTIVE pode usar o app se autorizado; DISABLED preserva dados e bloqueia acesso; DELETED depende de política. | ACCOUNT-001/002; revogação de sessões detalhada em SPEC-004/014 |
| Admin de sistema | Autoridade administrativa persistida. | Pode realizar apenas operações administrativas explicitamente especificadas; não é Owner por implicação. | Primeiro admin: DECISION-019; ACCESS-003, CHAR-004 |
| Template | Definição oficial autorizada para originar ficha. | Deve existir ao menos um; ficha comum não é duplicável arbitrariamente. | Autoridade/publicação e responsáveis: DECISION-022; TEMPLATE-001/002 |
| Versão de template | Identidade imutável da definição selecionada para criação. | Ficha preserva template_id e template_version; nova versão não muda ficha existente silenciosamente. | Retirada/seleção e migração: DECISION-006/022; TEMPLATE-002/003 |
| Ficha/arquivo | Recurso colaborativo com proveniência, membros, dados do personagem e revisões. | Pode ter múltiplos Owners; estado ACTIVE/TRASHED; não há arquivamento. | Owner inicial: DECISION-034; autoridade de membros: DECISION-001–005; CHAR-001–005 |
| Membro | Relação entre identidade e ficha, com papel. | Papéis mínimos OWNER/EDITOR/VIEWER; Owner edita/exclui, Editor edita/não exclui, Viewer consulta. Owner gere Editor/Viewer em RQ-022; gestão/saída de Owner e links seguem DECISION-001/002/017. | CORE-SHARE-005; CHAR-001–003 |
| Dados do personagem | Informações RPG representadas pela ficha. | Livro inclui identidade, sete atributos, variante, personalidade e objetivo; abas Penpot compartilham o mesmo personagem. | Campo Objetivo: DECISION-026; domínio RPG integral em SPEC-011 iterativa; BOOK-007–017, PENPOT-001/002/004 |
| Campos básicos do recorte | Nome e campanha como textos editáveis compartilhados; nível como entrada numérica; sete atributos como valores editáveis onde comentário os declara. | Nomes não definem comportamento novo; atributo é o bônus do personagem, sem duplicar em campo “outros” segundo comentário. | PENPOT-001/002/003/008; campos obrigatórios e validação de atributo ainda precisam SPEC-011 |
| Revisão da ficha | Base de concorrência para aceitar alteração e compor histórico atribuível. | Eixos de versão independentes; revisão desatualizada não deve sobrescrever silenciosamente estado atual. | UX de conflito: DECISION-007; retenção/granularidade: DECISION-008; VERSION-001–003, SAVE-002/004 |
| Fila local | Alterações duráveis não confirmadas no servidor. | Permanece até sincronizar; ordem e autorização precisam ser verificadas antes de aplicar. | Concorrência offline/revogação: DECISION-009/030; SAVE-003/004, SPEC-013/014 |

## Contextos do domínio completo

Estes contextos são parte do produto conhecido, mesmo quando não entram na proposta inicial. A lista funciona como mapa de cobertura para as SPECs seguintes; não constitui aprovação de escopo de release.

| Contexto | Conceitos relevantes | Relação/invariante já conhecida | SPEC/gate |
| --- | --- | --- | --- |
| Acesso e administração | identidade, estado de conta, allowlist, papel administrativo, permissão de app/IA, consumo | identidade estável é `user_id`; autorização de app, IA e admin são independentes; admin não ganha ownership automaticamente | SPEC-004/014; DECISION-018/019/020 |
| Fichas e colaboração | ficha, membro, papel, estado ACTIVE/TRASHED, ator da ação | pode haver vários OWNERs; EDITOR não exclui; não existe arquivamento; direitos adicionais não podem ser inferidos | SPEC-005/006; DECISION-001–005/034 |
| Templates | template oficial, versão publicada, ficha originada | só templates criam fichas; a ficha preserva a versão de origem; nova publicação não altera ficha antiga silenciosamente | SPEC-008/012; DECISION-006/022 |
| Compartilhamento | concessão por membro/link, senha, expiração, sessão, revogação | senha não vai no URL nem é persistida em texto puro; política de link versus allowlist continua em aberto | SPEC-006/007/014; DECISION-017/023 |
| Conteúdo oficial | definição oficial, estado/publicação e versões de conteúdo | catálogo é derivado do livro; só conteúdo validado é oficial; política de versão e vínculo na ficha ainda não foram fechados | SPEC-009/011/012; DECISION-021 |
| Conteúdo privado | biblioteca por criador, instância/snapshot associada à ficha | privacidade da origem não se transfere aos membros; edição da origem não altera instância em ficha silenciosamente | SPEC-010/014/015 |
| Regras de RPG | catálogo, entidade mecânica, progressão, requisito, efeito, estado de sessão, decisão do Mestre | fonte primária é o livro; somente automação indicada por design/SPEC pode virar cálculo, após validar regra e casos-limite | SPEC-011 incremental; BOOK-001–052; DECISION-026–029/033 |
| Revisão e sincronização | revisão, snapshot histórico, comando offline, conflito, retenção | revisão de ficha, versão de template, ruleset, schema e conteúdo são eixos independentes; conflito não pode sobrescrever estado atual sem detecção | SPEC-012/013/014; DECISION-007–009/030 |
| Operação e portabilidade | ambiente, hosting, exportação/importação, auditoria | LOCAL usa dados sintéticos; testes nunca usam produção; hosting e export/import continuam sem decisão | SPEC-014/018/019; DECISION-010/013/014 |

### Relações entre contextos que exigem atenção

- Acesso ao aplicativo não é acesso a uma ficha. A ficha autoriza por membership ou por mecanismo de compartilhamento ainda sujeito a DECISION-017.
- A biblioteca privada do criador e a instância de conteúdo na ficha têm fronteiras de autorização distintas; vínculo da instância não concede leitura da biblioteca.
- Uma ficha referencia a versão de template usada na criação. Isso não determina se conteúdo oficial atualizado passa a ser referenciado ou copiado; essa política depende de SPEC-009/012 e DECISION-021.
- Desabilitar uma conta, remover um membro, revogar um link e colocar uma ficha na lixeira são eventos distintos. Efeitos sobre sessões e dados locais dependem de SPEC-006/007/013/014 e decisões abertas.
- Uma revisão é a base para concorrência e histórico; uma operação offline pode carregar revisão desatualizada e precisa revalidar autorização e base antes de sincronizar. Política de resolução segue pendente.
- A definição de uma regra RPG, a informação estruturada guardada na ficha e a execução automática dessa regra são responsabilidades distintas. Não deduzir uma da outra.

## Relações conceituais do fluxo

- Uma pessoa pode ter uma identidade persistente; provedor pode oferecer email mutável, que não deve ser usado como identidade de propriedade.
- Uma identidade pode ter estado de conta e autorizações de aplicação independentes; detalhes de cardinalidade/entidades são deliberadamente deixados para a especificação de dados.
- Uma versão de template pode originar muitas fichas; cada ficha registra uma versão de origem específica.
- Uma ficha tem um conjunto de membros e papéis; quantidade mínima, criação do Owner inicial e transições de papel aguardam decisões.
- Uma ficha contém dados de um personagem RPG compartilhados entre suas abas. O modelo não presume que cada aba seja um personagem separado.
- Cada gravação aceita precisa manter ator e revisão; mecanismo de snapshot/histórico ainda depende de SPEC-012/013.

## Classificação de execução do recorte

| Dado/regra | Classificação candidata | Justificativa e limite |
| --- | --- | --- |
| Nome e campanha | STRUCTURED_DATA | Comentário declara textos editáveis; validação e limites ainda não especificados. |
| Nível | STRUCTURED_DATA + VALIDATION | Entrada numérica manual; faixa válida e comportamento de XP não definidos nesta SPEC. |
| Identidade, allowlist e papéis | VALIDATION | Acesso exige enforcement server-side; implementação depende de SPEC-004/006/014. |
| Template e sua versão | STRUCTURED_DATA + VALIDATION | Proveniência obrigatória e versão selecionada; governança ainda pendente. |
| Sete atributos | STRUCTURED_DATA | Comentários indicam valor editável; fórmulas derivadas dependem de fonte, exceções, arredondamento e CALC aprovado. |
| Proficiência, máximos PV/PE e habilidades básicas liberadas | AUTOMATIC_CALCULATION indicada | PENPOT-003/005/006/009 e CALC-101/102/104/111; cálculos estão marcados `NOT_IMPLEMENTATION_READY`. |
| Objetivo | GM_DECISION segundo o inventário; persistência/visibilidade pendente | Livro e Penpot estão em conflito sobre presença no formulário; não eliminar a regra narrativa. |
| Revisão e autoria | STRUCTURED_DATA + VALIDATION | Controle de concorrência e trilha de autoria exigidos; protocolo ainda não fechado. |
| Autosave/offline | SESSION_STATE + validação de persistência | Estados SAVE-001/003; não é regra RPG e não se implementa antes da SPEC-013. |
| Fórmula no livro sem indicação de UI | Não classificada como AUTOMATIC_CALCULATION | CALC-001; fórmula sozinha não autoriza cálculo executável. |

Esta classificação é do domínio de produto/dados do recorte, não uma garantia de implementação. `AUTOMATIC_CALCULATION indicada` significa que há intenção explícita em comentário para avaliar um cálculo; não significa que regra, entradas, exceções, arredondamento, autorização ou testes já estejam validados. O estado individual de cada cálculo é a ficha correspondente em [CALCULATIONS](../CALCULATIONS.md).

## Conceitos RPG deliberadamente não modelados aqui

Este fluxo não fecha entidades de Individualidade, Base, Técnicas, Talentos, progressão, perícias, equipamentos, condições ou catálogos. O inventário inicial [BOOK](../book/INVENTORY.md) registra 52 conceitos em 10 capítulos, com cobertura semântica parcial. SPEC-011 deve verificar capítulo e seção de cada capacidade antes do modelo completo. `BOOK-007–017` são as principais entradas do primeiro personagem; referenciá-las não significa que todo o conteúdo esteja transcrito ou validado.

## Fora do modelo físico

Não definir tabelas, colunas, enums fechados, JSON versus relacional, RPC, RLS, índices ou migrações. Não afirmar que ficha/Personagem precisa ser uma tabela ou agregado físico único. A decisão física só vem após permissões, versionamento, conteúdo e segurança fechados (SPEC-006/010/012/014/015).

## Entradas, dependências e saídas

Entradas: SPEC-002; SPEC-011 iterativa; BUSINESS_RULES; PENPOT-001/002/003/004/008; BOOK-007–017; OPEN_DECISIONS; ARCHITECTURE. Dependências: SPEC-002 e leitura incremental de SPEC-011. Saída: conceitos, relações, classificações e conflitos que instruem SPEC-006/012/014/015.

## Critério de conclusão

Para cada conceito do RQ alvo, registrar fonte, definição, relação, permissão, versão e classificação de execução; dependências do livro verificadas com cobertura declarada; contextos do produto conhecidos localizados; conflitos pendentes ligados a decisões; nenhum schema ou cálculo derivado escolhido por inferência. O domínio RPG completo permanece incremental até SPEC-011 verificar as seções pertinentes à capacidade de cada RQ.
