# SPEC-002 — Glossário

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Sheet substitui Character no recurso colaborativo. RpgSystem é o sistema de RPG; System Admin é capacidade da plataforma. Termos do livro ficam no glossário do módulo.

Status: DRAFT — vocabulário canônico de produto consolidado; inventário mecânico segue incremental com SPEC-011.

## Objetivo

Estabelecer nomes sem ambiguidade entre identidade/acesso, arquivo de ficha, personagem RPG, template e os diferentes eixos de versão. O glossário não escolhe schema, UX adicional ou regra mecânica.

## Termos do fluxo

| Termo | Definição neste domínio | Não confundir com | Fonte/estado |
| --- | --- | --- | --- |
| Pessoa/usuário | Ator humano que usa o sistema. Após autenticação, é identificado pelo `user_id`. | Email, ficha ou papel de membro | AUTH-002 |
| Identidade autenticada | Principal validado pelo provedor de autenticação e representado por `user_id`. | Registro de allowlist ou perfil editável | AUTH-001/002; vínculo concreto pendente em DECISION-018 |
| Allowlist | Autorização prévia do email para tentar acessar o aplicativo. | Cadastro público, membership de ficha ou papel OWNER | ACCESS-001 |
| Permissão de aplicativo | Direito de usar o app, independente de permissão de IA ou admin. | Autorização para uma ficha | ACCESS-002 |
| Conta | Estado de uso associado à identidade: ACTIVE, DISABLED ou DELETED. | Sessão/token; exclusão lógica da ficha | ACCOUNT-001/002 |
| System Admin | Papel/capacidade administrativa persistida; não implica membership/ownership de ficha. | OWNER | ACCESS-003, CHAR-004 |
| Sheet / arquivo de ficha | Recurso colaborativo genérico com system_id, origem de template, membros e revisões; seus dados/tipo são definidos pelo módulo RPG. | Personagem como conceito do livro ou template | CHAR-001, TEMPLATE-002 |
| Personagem RPG (Individualidades) | Entidade conceitual do livro, descrita por escolhas e atributos; sua representação digital pertence a uma ficha. | Arquivo, conta ou proprietário | BOOK-007; Livro §2.1, PDF p. 8 |
| Membro | Vínculo de um `user_id` com uma ficha e um papel nela. | Allowlist, admin ou destinatário de link | CHAR-001/002 |
| OWNER / EDITOR / VIEWER | Papéis de membro. Owner edita e pode excluir; Editor edita e não exclui; Viewer só consulta. | Administrador de sistema | CHAR-002/003 |
| Template | Modelo aprovado que pode originar fichas. | Ficha comum duplicável | TEMPLATE-001/002; governança em DECISION-022 |
| Versão de template | Versão imutável/identificável do modelo usada na criação. | Revisão da ficha ou versão das regras | TEMPLATE-002/003, VERSION-001 |
| Revisão da ficha | Marcador de concorrência/histórico de alterações daquela ficha. | Nível RPG, template_version ou schema_version | SAVE-004, VERSION-001/002 |
| Campanha | Texto editável de identificação associado à ficha e compartilhado entre abas. Sem comportamento adicional definido. | Catálogo de campanha ou mecânica do livro | PENPOT-001/002 |
| Nome do personagem | Texto editável de identificação associado à ficha. | Nome da conta/usuário | PENPOT-001/002 |
| Atributo/característica | Um dos sete valores bônus: FOR, VEL, INT, CAR, CON, TEC ou POD. Valores de atributo têm outras distinções e limites no livro; esta definição não autoriza cálculo. | Bônus situacional, perícia ou atributo escolhido para técnica | BOOK-008/009; Livro §2.2, PDF pp. 8–9; PENPOT-003/008 |
| Objetivo | Conceito do livro que orienta recompensas pelo Mestre. Comentário Penpot informa remoção do campo da ficha. | Campo atualmente aprovado para UI ou cálculo | BOOK-015; Livro §2.5, PDF p. 17; PENPOT-002; DECISION-026 |
| Dado manual | Valor explicitamente editável por pessoa usuária. | Valor automaticamente recalculado | PENPOT-003/008; não determina por si só origem/autoria ou validação |
| Cálculo automático | Resultado recalculado pelo sistema só quando design/especificação o indicar e CALC for fechado. | Fórmula meramente presente no livro | CALC-001/002 |
| `ruleset_version` | Edição/conjunto de regras de RPG contra o qual dados são interpretados. | template_version, sheet_revision, schema_version, content_version | VERSION-001; sem política de atribuição definida |
| `schema_version` | Versão do formato persistido da aplicação/banco. | Edição do livro ou template | VERSION-001 |
| `content_version` | Versão de definição oficial de conteúdo usada por uma ficha/instância, quando aplicável. | Revisão do arquivo ou versão do template | VERSION-001; escopo a fechar em SPEC-009/012 |
| Snapshot de conteúdo | Instância/copiação de conteúdo personalizado vinculada à ficha, isolada da biblioteca privada de origem. | Snapshot histórico da ficha | CONTENT-002–004 |
| Snapshot histórico | Registro de estado/revisão da ficha, autoria e data, sujeito à retenção definida. | Snapshot de conteúdo | VERSION-002/003 |
| Offline queue | Alterações estruturadas duráveis no dispositivo, pendentes de sincronização ordenada. | Histórico confirmado no servidor | SAVE-003; protocolo em SPEC-013 |

## Termos transversais do produto

| Termo | Definição neste domínio | Não confundir com | Fonte/estado |
| --- | --- | --- | --- |
| Acesso ao aplicativo | Autorização para usar o produto após autenticação e verificação de acesso. | Acesso a uma ficha, permissão de IA ou papel administrativo | ACCESS-001/002; vínculo técnico em DECISION-018 |
| Acesso à ficha | Capacidade resultante de membership ou de concessão de compartilhamento definida pelo produto. | Allowlist, que autoriza acesso ao aplicativo | CHAR-001/002; SHARE-001; interação entre link e allowlist em DECISION-017 |
| Owner / proprietário | Papel de membro da ficha com edição e autoridade de exclusão descritas. Uma ficha pode ter múltiplos owners. | Dono de biblioteca de conteúdo ou System Admin | CHAR-001/002; gestão de owners em DECISION-001/002/034 |
| Compartilhamento | Concessão de acesso a uma ficha por membro ou link conforme política a especificar. | Allowlist ou cópia da ficha | SHARE-001; SPEC-007 |
| Link de compartilhamento | Meio de apresentar uma ficha a um destinatário segundo senha/expiração opcionais e política de acesso pendente. | URL que contém senha ou membership permanente | SHARE-001/002; DECISION-017 |
| Sessão de compartilhamento | Autorização temporária resultante de validação de link protegido, sujeita a expiração/revogação. | Sessão de autenticação da conta | SHARE-002/003/004; armazenamento seguro em DECISION-023 |
| Conteúdo oficial | Definição administrada pelo sistema e disponibilizada conforme publicação/governança. | Conteúdo personalizado ou instância já inserida na ficha | CONTENT-001/005; publicação/versionamento em DECISION-021 |
| Conteúdo personalizado | Conteúdo criado por pessoa usuária e privado à sua biblioteca. | Conteúdo oficial ou conteúdo copiado para ficha | CONTENT-002; acesso protegido por RLS |
| Instância de conteúdo na ficha | Snapshot de conteúdo privado inserido no escopo da ficha, visível a quem pode acessar a ficha. | Biblioteca privada original ou revisão histórica | CONTENT-003/004 |
| Lixeira / TRASHED | Estado temporário da ficha após exclusão comum; a retenção é de 30 dias. | Arquivamento ou exclusão permanente | CHAR-005, TRASH-001/002; permissões em DECISION-004/005 |
| Exclusão permanente | Remoção destrutiva confirmada pelo procedimento explícito de nome; executor e horário devem ser registrados. | Mover para lixeira ou desabilitar conta | TRASH-003/004; normalização da confirmação em DECISION-031 |
| Estado de salvamento | Estado operacional clean, dirty, saving, offline ou error da edição local. | Revisão persistida ou estado da conta | SAVE-001/002; SPEC-013 |
| Conflito de revisão | Divergência detectada quando a revisão persistida mudou desde a base da edição local. | Erro genérico de rede ou merge já decidido | SAVE-004; resolução em DECISION-007/009 |

Os termos acima descrevem o vocabulário do produto e não definem estrutura de tabelas, protocolo de rede, autoridade de permissão além das regras citadas, nem política ainda pendente. Recomendações nas decisões permanecem sugestões.

## Regras de uso do vocabulário

- Usar “Ficha” para o recurso colaborativo da aplicação e “personagem RPG” para o conceito representado.
- Usar “membro” para relação com a ficha e “destinatário de link” para acesso por compartilhamento; não presumir que um se converta no outro.
- Usar `user_id` para identidade técnica; não usar email como chave de propriedade ou permissão persistente.
- Sempre qualificar “versão” pelo eixo: template, revisão da ficha, regras, schema ou conteúdo.
- Sempre qualificar “snapshot” como histórico ou instância de conteúdo.
- Não usar “campanha” como se houvesse catálogo, associação ou permissão adicional.
- Não chamar de cálculo automático uma fórmula só porque aparece no livro.
- “Objetivo” continua conceito do livro, apesar da remoção do campo indicada pelo Penpot; manter DECISION-026 até acordo sobre dados e UX.
- Usar “instância de conteúdo na ficha” para o snapshot acessível aos membros; nunca chamar isso de acesso à biblioteca privada do criador.
- Usar “exclusão” com qualificador: mover para lixeira, exclusão permanente da ficha ou desabilitação/exclusão da conta.
- “System Admin” é capacidade administrativa; não é papel de ficha nem owner implícito.

## Limites de cobertura

Os termos mecânicos permanecem em [GLOSSARY](../GLOSSARY.md), com origem por BOOK-ID e página. O inventário cobre 52 conceitos em 10 capítulos, mas declara leitura semântica ainda parcial. Esta SPEC não considera nomes de catálogos ou progressões completos. SPEC-011 deve atualizar o glossário incrementalmente e preservar nomes e distinções do livro; divergências ou termos de fonte ausente viram DECISION-REQUIRED, sem normalização mecânica por conveniência.

## Entradas, dependências e saídas

Entradas: SPEC-001, BUSINESS_RULES, GLOSSARY, BOOK-007/008/009/015/016, PENPOT-001/002/003/008, VERSION-001 e SOURCES. Dependência: SPEC-001. Saída: vocabulário do fluxo revisável e distinções para SPEC-003, contratos e RQs.

## Critério de conclusão

Agentes conseguem distinguir identidade, autorização de app, acesso à ficha, membership, ficha, personagem, template, conteúdo privado e sua instância, compartilhamento, salvamento e cada eixo de versão; termos pendentes têm fonte e DECISION ligada; nenhuma definição é confundida com decisão de schema ou execução. A cobertura do livro permanece explicitamente parcial até SPEC-011 declarar capítulos verificados.
