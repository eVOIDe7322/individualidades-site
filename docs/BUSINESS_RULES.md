# Regras de negócio

Escopo multi-RPG aprovado em 2026-10-26. Regras genéricas são CORE; mecânicas e UX do Penpot de Individualidades são IND. [Mapa canônico e aliases](core/RULE_NAMESPACES.md) preserva todos os IDs antigos; novos RQs usam os nomes qualificados. Não reclassificar fórmulas do livro como Core.

Status: regras de produto abaixo aceitas pelo contexto; não equivalem a SPECs aprovadas nem schema implementado. IDs são estáveis; não renumerar ao inserir. Fonte: seções do contexto registradas em SOURCES.

## Core — autenticação (CORE-AUTH; aliases AUTH)

| ID | Regra | Origem |
| --- | --- | --- |
| AUTH-001 | Sem cadastro público; Google OAuth e email/senha. Google enquanto não houver custo relevante. | Produto §10 |
| AUTH-002 | Identidade e propriedade vinculadas ao user_id, nunca ao email. | Produto §10 |
| AUTH-003 | Recuperação de senha pelo fluxo seguro do provedor. | Produto §13 |
| AUTH-004 | Provisionamento híbrido: email/senha por convite administrativo confiável; OAuth somente após allowlist server-side e email confirmado. Comparar endereço completo case-insensitive após trim; nunca remover ponto ou `+tag`. | DECISION-018 (2026-10-24) |
| AUTH-005 | Identidades só são associadas por email confirmado coincidente ou ação explícita em sessão autenticada; conta preexistente não pode ser duplicada nem vinculada por metadata do cliente. | DECISION-018 (2026-10-24) |
| CORE-AUTH-006 | Falhas públicas de autenticação/recuperação não revelam existência, allowlist ou estado da conta; callback OAuth rejeitado não cria sessão nem repete mutação automaticamente; recuperação confirma sucesso apenas após validação/retorno do provedor. Timeout falha fechado. Política de senha, valor de timeout e efeito sobre outras sessões seguem configuração documentada do provedor, sem valor universal imposto pelo Core. | Aprovação explícita do usuário, 2026-10-27 |

## Core — acesso (CORE-ACCESS; aliases ACCESS)

| ID | Regra | Origem |
| --- | --- | --- |
| ACCESS-001 | Somente emails previamente autorizados por administrador podem acessar. Enforçar no servidor/Auth/RLS, não só na UI. | Produto §11 |
| ACCESS-002 | can_access_app, can_use_ai e is_system_admin são permissões independentes. | Produto §12 |
| ACCESS-003 | Administração persistida/segura; proibido email de admin hardcoded no frontend. | Produto §14 |
| ACCESS-004 | Registrar consumo pago por usuário; integração de IA fora da fase inicial. | Produto §12 |
| ACCESS-005 | Allowlist revogada bloqueia novas sessões e operações protegidas consultam autorização/estado atuais; JWT válido isoladamente não autoriza operação. Falha de verificação falha fechada. | DECISION-018 (2026-10-24) |
| ACCESS-006 | Nenhuma conta ganha administração por ordem de cadastro; primeiro admin e recuperação são concedidos por procedimento controlado de operador, dirigido a user_id e auditável. | DECISION-019 (2026-10-24) |
| CORE-ACCESS-007 | System Admin ativo pode consultar no servidor o diretório de emails autorizados e estado geral da autorização/conta/convite. Esse diretório não concede acesso a fichas e não inclui eventos/motivos de auditoria. | Pedido explícito do usuário, 2026-11-01; RQ-023 |

## Core — auditoria administrativa do acesso

| ID | Regra | Origem |
| --- | --- | --- |
| CORE-AUDIT-001 | No recorte RQ-003, registrar somente mutações concluídas de allowlist, convites, estado da conta e concessões administrativas. Para RQ-024, aplicar o mesmo envelope às concessões/revogações de Template e recuperação de autoria. Cada evento tem identificador, instante UTC do servidor, operação, ator confiável, referência opaca do alvo, motivo obrigatório e resultado; nunca credenciais, tokens, cookies, URL OAuth, email ou payload integral/conteúdo RPG. Mudança e evento confirmatório são atômicos quando persistidos no mesmo banco; integrações externas exigem contrato de idempotência/resultado confirmado. Expirar e remover eventos aos 90 dias por processo confiável. Leitura somente por operador externo autenticado; System Admin não recebe leitura por implicação. DML de auditoria não é exposto ao browser. Não altera histórico de fichas ou logs de infraestrutura. | DECISION-013; usuário aprovou o recorte de RQ-003 em 2026-10-27 e sua aplicação a RQ-024 em 2026-11-02 |

## Core — contas (CORE-ACCOUNT; aliases ACCOUNT)

| ID | Regra | Origem |
| --- | --- | --- |
| ACCOUNT-001 | Estados conceituais ACTIVE, DISABLED, DELETED. DISABLED mantém dados e impede acesso. | Produto §13 |
| ACCOUNT-002 | Pedido do usuário deve preferencialmente desabilitar; admin pode reativar. Remoção definitiva administrativa depende da política futura. | Produto §13 |

## Core — Sheet (aliases CHAR)

| ID | Regra | Origem |
| --- | --- | --- |
| CHAR-001 | Ficha pode ter múltiplos OWNERs; usar relação de membros, sem owner único implícito. | Produto §15 |
| CHAR-002 | OWNER edita e pode excluir; EDITOR edita e não exclui; VIEWER só visualiza. | Produto §16 |
| CHAR-003 | Não inventar outras diferenças OWNER/EDITOR fora de decisões específicas. No recorte RQ-022, Owner gere memberships Editor/Viewer; link de compartilhamento está fora do escopo atual. | Produto §16; CORE-SHARE-005; DECISION-017 |
| CHAR-004 | Admin pode executar operações administrativas especificadas sem tornar-se OWNER. | Produto §16 |
| CHAR-005 | Não há arquivamento. Estados da ficha: ACTIVE e TRASHED. | Produto §21 |
| CHAR-006 | Criação normal atribui OWNER ao usuário solicitante; criação administrativa em nome de terceiro exige Owner(s) alvo explícitos e não torna o admin membro automaticamente. | DECISION-034 (2026-10-24) |
| CORE-SHARE-005 | Somente Owner de Sheet ACTIVE pode listar membros e adicionar/remover/trocar papel de contas ativas e autorizadas entre EDITOR e VIEWER. Owner não pode gerir Owner nem o próprio vínculo. | RQ-022; DECISION-003 (parcial) |
| CORE-SHARE-006 | O compartilhamento ativo de Sheets usa membership de contas existentes e autorizadas. Links públicos/privados e sessões derivadas de link estão fora do escopo atual; sem membership, o acesso à Sheet é negado. | DECISION-017 (2026-11-03); PRODUCT |

## Core — compartilhamento (CORE-SHARE; aliases SHARE)

SHARE-001–004 abaixo são preservados como histórico da proposta antiga de links; não são requisitos ativos e estão supersedidos por CORE-SHARE-006.

| ID | Regra | Origem |
| --- | --- | --- |
| SHARE-001 | Suportar membros e links com senha/expiração/persistência opcionais e revogação; detalhes de acesso pendentes. | Produto §17 |
| SHARE-002 | Senha de link fora do URL e nunca em plaintext; validar server-side e emitir sessão após sucesso. | Produto §18 |
| SHARE-003 | Sessões persistentes expiram, são revogáveis e usam token seguro; evitar exposição ao JS quando possível. | Produto §18 |
| SHARE-004 | Preparar revogação de todas as sessões associadas ao link. | Produto §18 |

## Core — templates (CORE-TEMPLATE; aliases TEMPLATE)

| ID | Regra | Origem |
| --- | --- | --- |
| TEMPLATE-001 | Somente templates geram fichas; ficha comum não pode ser duplicada arbitrariamente. | Produto §19 |
| TEMPLATE-002 | Preservar system_id, template_id e template_version consistentes; o primeiro módulo possui ao menos um template oficial Individualidades. | Produto §§19–20 |
| TEMPLATE-003 | Nova versão não atualiza fichas existentes silenciosamente; migração futura explícita. | Produto §19 |
| TEMPLATE-004 | Somente o autor designado do Template pode gerir o acesso de usuários e criar/gerir suas versões. Versões publicadas são imutáveis; nova versão não altera fichas existentes. System Admin não herda autoria. | DECISION-062 (2026-10-27), substitui DECISION-022 |
| CORE-TEMPLATE-006 | Usuário lista/seleciona um Template e cria Sheet a partir dele somente se tiver conta ativa, acesso geral à plataforma e concessão explícita para aquele Template; concessão não se herda do sistema nem de papel administrativo. | DECISION-062 (2026-10-27) |
| CORE-TEMPLATE-007 | Cada Template possui autor designado. Só esse `user_id` gerencia as concessões e cria/gerencia versões do Template; cada versão registra autoria. Publicação de versão mantém imutabilidade. Se o autor ficar inelegível, gestão é suspensa até recuperação explícita e auditada por System Admin autorizado, sem transferência automática. | DECISION-062 (2026-10-27, atualizada em 2026-11-02) |
| CORE-TEMPLATE-008 | Autor pode manter vários rascunhos com IDs distintos, cada qual copiado de versão publicada escolhida. Publicação atribui rótulo inteiro sequencial por Template; publicados/não retirados são elegíveis, “Atual” é escolha explícita do autor e retirada é terminal. | DECISION-068/069/071/072 (2026-11-02) |

## Core — lixeira (CORE-TRASH; aliases TRASH)

| ID | Regra | Origem |
| --- | --- | --- |
| TRASH-001 | Exclusão comum move para TRASHED por 30 dias, depois exclusão permanente; manter trashed_at/trash_expires_at/trashed_by. | Produto §21 |
| TRASH-002 | Restaurar antes da expiração; acesso de membros durante lixeira permanece DECISION-REQUIRED. Links/sessões estão fora do escopo atual (DECISION-017). | Produto §21; DECISION-017 |
| TRASH-003 | OWNER pode pedir exclusão permanente; exigir digitar exatamente nome mostrado em CAPS antes de habilitar ação. | Produto §22 |
| TRASH-004 | Registrar executor, timestamp e origem da exclusão permanente; admin pode excluir no painel conforme regras administrativas. | Produto §22 |

## Core — governança e propriedade de conteúdo (CORE-CONTENT; aliases CONTENT)

| ID | Regra | Origem |
| --- | --- | --- |
| CONTENT-001 | Conteúdo oficial é administrado e pertence a um sistema; categorias são definidas pelo módulo. Em Individualidades vêm do livro, sem inventar catálogos. | Produto §23 |
| CONTENT-002 | Conteúdo personalizado pertence exclusivamente ao criador; RLS impede outro usuário de listar/consultar sua biblioteca. | Produto §24 |
| CONTENT-003 | Inserir conteúdo privado em ficha cria snapshot/instância no escopo da ficha; membros veem instância, não biblioteca de origem. | Produto §25 |
| CONTENT-004 | Editar origem privada não propaga silenciosamente; atualização futura explícita. | Produto §26 |
| CONTENT-005 | Reutilizar editores base quando fizer sentido entre official/custom/sheet instance; contexto decide destino. | Produto §§23,39 |

## Individualidades — condições (aliases COND)

| ID | Regra | Origem |
| --- | --- | --- |
| COND-001 | Definição do catálogo e instância ativa por personagem são conceitos distintos; registrar identidade, nome/efeito e origem/duração por instância conforme UX aprovada. | BOOK-052; PENPOT-019/020/177 |
| COND-002 | Acrescentar, editar ou encerrar/remover uma instância preserva as demais; encerrar uma instância não apaga a definição do catálogo. | PENPOT-019/176–178 |
| COND-003 | Efeitos, agravamento e acúmulo seguem a regra específica aprovada para cada condição/origem; não interpretar penalidades automaticamente nem assumir motor universal. | BOOK-052; PENPOT-019/020; CALC-001 |

## Core — política de automação (CORE-AUTOMATION; aliases CALC desta página)

| ID | Regra | Origem |
| --- | --- | --- |
| CALC-001 | Automatizar somente cálculos explicitamente indicados por design/especificação; fórmula no livro não autoriza automação. | Produto §§6,29,58 |
| CALC-002 | Cada cálculo precisa fonte/página, entradas, saída, atualização, arredondamento, casos-limite e teste correspondente. | Produto §29 |

## Core — salvamento (CORE-SAVE; aliases SAVE)

| ID | Regra | Origem |
| --- | --- | --- |
| SAVE-001 | Estados clean, dirty, saving, offline, error. Enquanto dirty, tentar salvar a cada 10 s; sem mudança não enviar autosave. | Produto §30 |
| SAVE-002 | Sucesso limpa dirty somente para alterações efetivamente salvas; nunca perder edições posteriores à request. | Produto §30; consequência necessária da persistência de alterações |
| SAVE-003 | Alterações offline devem sobreviver ao fechamento até sincronização; preferir IndexedDB e ordem de sincronização. | Produto §31 |
| SAVE-004 | Detectar conflito por revisão antes de sobrescrever; política final deve ser especificada. | Produto §§31,34 |

## Core — versionamento (CORE-VERSION; aliases VERSION)

| ID | Regra | Origem |
| --- | --- | --- |
| VERSION-001 | Separar template_version, sheet_revision, ruleset_version, schema_version e content_version. | Produto §33 |
| VERSION-002 | Histórico próprio por ficha; snapshot registra sheet_id, revisão, data e autor. | Produto §32 |
| VERSION-003 | Retenção aproximada de 30 dias; sem snapshots permanentes/fixados sem novo requisito. | Produto §32 |

## Core — governança de design (CORE-DESIGN; aliases DESIGN)

| ID | Regra | Origem |
| --- | --- | --- |
| DESIGN-001 | Pixel-perfect formal após design final: IDs, tokens, viewport, screenshots e regressão Playwright. | Produto §37 |
| DESIGN-002 | Radix fornece comportamento; aparência vem do Penpot. Sem tema pronto que impeça fidelidade. | Produto §38 |
| DESIGN-003 | Comentários são especificação formal. Ler antes do frame; vincular a feature, regra, SPEC e RQ. Contradições exigem decisão. | Produto adendo Penpot |
| DESIGN-004 | Comentário prevalece para comportamento e frame para visual. Protótipo/placeholder não confirma implementação ou regra RPG. | Produto adendo Penpot |

## Core — ambientes (CORE-ENV; aliases ENV)

| ID | Regra | Origem |
| --- | --- | --- |
| ENV-001 | LOCAL e PRODUCTION inicialmente; nunca usar produção para testes automatizados ou seeds. | Produto §§52,54 |
| ENV-002 | Backend inicial Supabase Cloud; hosting frontend pendente, SPA portável. | Produto §53 |

## Individualidades — comportamento Penpot (aliases UX)

Estas regras indicam intenção explícita de UX/automação, com validação mecânica ainda parcial. Não promovê-las a fórmulas executáveis antes de confrontar o livro. Registros individuais estão em [PENPOT_NOTES](PENPOT_NOTES.md).

| ID | Comportamento | Evidência |
| --- | --- | --- |
| UX-001 | Cinco abas compartilham um personagem e especialização; amostras não são dados finais. | PENPOT-001, 004, 018 |
| UX-002 | Campos manuais/seleção/leitura mantêm seus papéis; efeitos de Talentos, escolhíveis, Variante e Personalidade são manuais. | PENPOT-050, 162 |
| UX-003 | Modais preservam rascunho/contexto, foco e teclado; Esc cancela; clique externo não fecha. | PENPOT-160, 163 |
| UX-004 | Criar opção privada não equivale a adquirir, comprar, usar ou pagar recurso. | PENPOT-070, 089, 104, 159 |
| UX-005 | Condições/RD são listas por registro; exemplos visuais não limitam quantidade. | PENPOT-019, 164–169, 176–178 |
| UX-006 | Básicas/Estilo têm automáticos aplicáveis por nível, escolhas internas e gatilhos; não automatizar outros textos livres. | PENPOT-035, 050, 053, 058 |
| UX-007 | PI máximo base é informado na Montagem da Base; bônus oficiais tipados de Treinamentos podem ser aplicados automaticamente; PI máximo em jogo desconta reserva uma vez; temporários ficam separados. | Livro atual §2.3 p. 8, §5.5 p. 76; RQ-018; PENPOT-007, 036, 078–080, 170–179 |
| UX-009 | Melhorar Atributo aplica +1 ao atributo escolhido; Casca Grossa e Vitalidade Exponencial atualizam PV máximos; bônus reconhecidos por vínculo oficial e recalculados com CON/NVL atuais. | Livro atual pp. 8, 74, 78; RQ-019 |
| UX-008 | Grau informado pelo jogador; quatro etapas compartilham rascunho e validam capacidade antes de salvar. | PENPOT-081, 082, 095, 106, 141–154 |

Não criar testes que cristalizem mecânica pendente. Regras SEC-001 em diante estão exclusivamente em [SECURITY](SECURITY.md); cálculos individuais estão em [CALCULATIONS](CALCULATIONS.md).

## Regras multi-RPG aprovadas — 2026-10-26

Fonte: mudança explícita de produto, itens 1–42, em SOURCES. Estes IDs complementam os aliases existentes.

| ID | Regra | Origem |
| --- | --- | --- |
| CORE-SYSTEM-001 | Core Platform separado dos módulos de RPG; Core não importa um módulo específico. Individualidades é o primeiro módulo oficial. | Itens 1–3, 11, 16 |
| CORE-SYSTEM-002 | Registry inicial contém metadados essenciais; renderers e validadores específicos são ligados pela composição, sem engine universal ou plugins externos. | Itens 13–15, 39 |
| CORE-SHEET-007 | Sheet é genérica; preserva system_id/template_id/template_version do mesmo sistema e usa tipo definido pelo módulo. Character só existe como conceito específico. | Itens 4–5, 34 |
| CORE-SHEET-008 | Para Individualidades com `sheet_type = character`, a composição inicializa o nome do personagem com o nome informado para a Sheet; após criação, os dois nomes são independentes. Outros tipos seguem inicialização definida pelo módulo. | DECISION-061 (2026-10-27) |
| CORE-TEMPLATE-005 | Cada Template pertence a um RpgSystem; versões pertencem ao Template. Core governa origem; módulo define estrutura interna. | Itens 5–6, 29 |
| CORE-CONTENT-006 | Conteúdo oficial tem sistema/tipo/versão; conteúdo privado tem criador/sistema/tipo. Não há enum global de todos os tipos. | Itens 7–8, 28 |
| CORE-CONTENT-007 | Inserção exige sistema consistente e cria SheetContentSnapshot; leitura da Sheet nunca concede acesso à biblioteca privada de origem. | Itens 8–9 |
| CORE-HISTORY-004 | Owner e Editor consultam histórico de alterações da ficha; Viewer não. Descrição específica pode vir do módulo; revisão/autor/tempo são Core. | Decisão de histórico de 2026-10-26; item 30 |
| CORE-EXPERIENCE-001 | Dashboard identifica sistema e filtra Todos/sistema; biblioteca é contextualizada por sistema; Admin agrupa templates/versões/oficial por sistema. | Itens 19–21 |
| IND-TEMPLATE-001 | Individualidades possui o primeiro template oficial, com conteúdo/validação/design próprios; não define estrutura universal de ficha. | Itens 6, 22, 29 |
| IND-CONTENT-001 | Tipos/catálogos/mecânicas de Individualidades são do módulo; livro e Penpot atuais não definem mecânicas ou design geral do Core. | Itens 2, 7, 22–23 |

## Direção Core UX — 2026-10-26

Fonte: pedido Design Architecture (itens 1–53 e instrução adicional da nova página). Direção aceita; paleta, copy final, viewports e frames continuam REVIEW em CORE_UX_DESIGN_ARCHITECTURE. Não aprova backend nem permissões ainda abertas.

| ID | Regra | Origem |
| --- | --- | --- |
| CORE-UX-001 | Usar familiaridade operacional de Drive/Docs/Sheets com identidade própria; não copiar branding, logos, cores oficiais ou layout pixel-perfect Google. | Direção principal; itens 47–50 |
| CORE-UX-002 | Core neutro e funcional; ficha e modais específicos podem ser expressivos. Identidade de um RPG não altera Auth, permissões, sharing, histórico ou navegação geral. | Itens 1–2, 24–27 |
| CORE-UX-003 | Drive Shell oferece busca, sidebar, lista/grid e ações contextuais; Sheets normais não oferecem Duplicar. Criação passa por sistema/template. | Itens 3–8 |
| CORE-UX-004 | Editor Shell fornece top bar, toolbar, painel e abas inferiores. Template define páginas; módulo fornece conteúdo/ações; Core mantém navegação e mesma Sheet. | Itens 9–14 |
| CORE-UX-005 | Save normal é discreto e contínuo. Salvo depende de confirmação do servidor; salvo neste dispositivo depende de persistência local; mostrar erro/fila sem aparentar sucesso. | Itens 11, 36–37 |
| CORE-UX-006 | Painel consulta/navega; modal cria/edita/configura; página trabalha. Preservar identidade e exceções documentadas dos modais do RPG. | Itens 16–18; PENPOT-114/160/161/163 |
| CORE-UX-007 | Usar Proprietário, Editor e Leitor na interface para OWNER/EDITOR/VIEWER. Admin e operações administrativas são condicionados a permissão, sem ownership implícito. | Itens 19–20, 28 |
| CORE-UX-008 | Busca/biblioteca e Usado em só revelam recursos autorizados. Inserção de snapshot não abre biblioteca alheia, inclusive no painel rápido. | Itens 16, 22; CORE-CONTENT-007 |
| CORE-UX-009 | Preparar empty/loading/error/offline com ações úteis, acessibilidade por teclado/foco/labels e estados não dependentes apenas de cor. Viewports são aprovados por capacidade. | Itens 34–42 |
| CORE-UX-010 | Login neutro, sem signup público; negação pós-auth clara sem detalhe interno de allowlist; recuperação/respostas públicas não enumeram contas. | Itens 32–33; AUTH-001/003; RQ-003 |
| CORE-UX-011 | Desenhar Core em página separada do mesmo arquivo Penpot; preservar frames/comentários de Individualidades e registrar novos comentários Core somente nessa página. | Instrução adicional do usuário |
| CORE-HISTORY-005 | Restaurar uma versão cria nova revisão e preserva as posteriores. Autoridade de restauração e demais políticas de snapshot exigem fechamento próprio. | Item 15; DECISION-008 |

## Regras atuais de Individualidades — edição recebida em 2026-10-28

| ID | Regra | Fonte |
| --- | --- | --- |
| IND-SPEC-001 | Especialização de combate é Ofensiva, Tática ou Suporte; não classifica a Base. Cada especialização fornece seus próprios Enfoques. | Livro atual §4.2, p. 24; PENPOT-236/240 |
| IND-SPEC-002 | Enfoque único recebe estágios nos níveis 1/6/12; seis básicas em 1/3/5/7/9/12 e onze escolhas em 2–12. Recebimento não aplica efeitos automaticamente. | Livro atual §§3.3/4.2/4.3, pp. 15/25/48; PENPOT-242/243/244 |
| IND-PROG-001 | Experiência acumulada é editável; nível é derivado do maior limiar de XP atingido, sem edição direta. Proficiência segue a mesma linha da tabela. | Decisão explícita do usuário; PENPOT-249/252; CALC-122 |
| IND-DESC-001 | Expressões entre chaves em descrições calculam com atributos/PROF/NVL atuais, piso no resultado final e tooltip com sigla(valor). Texto original permanece editável; não executar efeitos. Parser restrito e critérios em RQ-010. | Pedido explícito do usuário; CALC-123; RQ-010 |
| IND-TEMPLATE-001 | Primeiro Template oficial vazio inicia XP 0, atributos 1, 25 PT e escolhas pendentes; exemplos de personagem não são defaults. | DECISION-063 |

[Fonte atual e cobertura](systems/individualidades/CURRENT_RULESET.md). Regras históricas de Emissora/Estilo permanecem evidência da edição anterior; não governam a versão atual.

## Fechamento de conteúdo — 28/10/2026

| ID | Regra | Fonte |
| --- | --- | --- |
| CORE-CONTENT-008 | Conteúdo oficial incorporado acompanha a definição corrente publicada; preservar dados operacionais da instância. Conteúdo privado permanece snapshot independente. | Decisão explícita do usuário; RQ-007; DECISION-021 parcial |
| IND-TRAIN-008 | Confirmar treinamento pode gerar saldo de PT negativo para ajuste da mesa; criar/pré-selecionar não compra e retry não duplica gasto. | Decisão explícita do usuário; RQ-007 |

| ID | Regra | Fonte |
| --- | --- | --- |
| IND-CONTENT-002 | A aquisição de conteúdo não é bloqueada por elegibilidade de RPG (nível, especialização, enfoque, vagas ou repetição) e não exige checkbox de conferência. Autoridade Core e integridade/privacidade continuam vigentes. | Instrução explícita posterior do usuário; RQ-007 |

## Modificações de Técnica — MD-01

| ID | Regra | Fonte |
| --- | --- | --- |
| IND-MOD-001 | Criação compacta e rascunho único; catálogo de 24 referências por intenção; detalhes e campos contextuais. Custos de classe, orçamento com origem e desconto explícito; nenhuma transação de PT/PI. Alcance original e área separados; Ataque/CD compartilhados. | Pedido explícito; PENPOT-253–261; CALC-124/125; RQ-014 |

## IND-TECH-002 — Editor MD-02

Scope: SYSTEM/INDIVIDUALIDADES. Fonte: pedido explícito de implementação, PENPOT-262–267 e livro online preservado em [RQ015 book](sources/rq015-technique-book.json). Um editor, Arquétipos abertos como referências e seletores claros; benefício depende da aplicação. Modificações, Limitações, Aprimoramentos e Qualidades mantêm papéis distintos. Qualidade precisa de vínculo e justificativa; não conceder o mesmo benefício duas vezes. Reusar Ataque/CD da ficha. Não debitar PT/PI/PV/PE na criação nem executar texto. Configuração versão 1 contém apenas entradas tipadas do módulo; resultado deriva dos atributos atuais. Rascunho e registros antigos são preservados. Calcular apenas CALC-126–128; desconhecido fica pendente ou manual com origem.

O usuário reafirmou o piso universal final em 31/10/2026, inclusive RD de Reforço e distâncias. Essa decisão explícita supera os exemplos com arredondamento diferente da MD-02/livro, sem reescrever a fonte histórica.

## IND-PI-002 — Compromissos de PI das Técnicas

Scope: SYSTEM/INDIVIDUALIDADES. Técnicas não Passivas pagas por Reserva comprometem o custo Básico quando o jogador as ativa no toggle. Passiva em modo Reserva compromete automaticamente o custo Básico em PI Reservado. Passiva Natural/Livre e modos por gatilho não entram nesse total. PI Reservado total soma o ajuste manual existente, as Técnicas reservadas ativas e Passivas em Reserva. PI Máximo em Jogo e o máximo PI na Ficha Geral descontam PI Reservado total. Resultados pendentes não subcontam. O cálculo de custo usa as saídas existentes em CALC-128 e pode receber override por ficha.

Fonte: confirmação explícita do usuário em 2026-11-01; livro atual §4.13 e RQ-020.

## IND-TECH-003 — Registro de duração Permanente

Scope: SYSTEM/INDIVIDUALIDADES. A ficha de Técnica pode registrar `duration_kind = permanent`, exibido como “Permanente”. Essa escolha não altera automaticamente pagamento, manutenção, encerramento ou outras regras. A edição atual do Livro do Jogador não define essa categoria; a opção existe por solicitação explícita do usuário e não amplia as regras mecânicas.

Fonte: pedido explícito em 2026-11-01; RQ-021.
