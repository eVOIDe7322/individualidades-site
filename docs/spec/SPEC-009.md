# SPEC-009 — Conteúdo oficial

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Governança, identidade, system_id e versão são Core. Categorias do livro abaixo são de Individualidades. Tipos são definidos no namespace de cada sistema, sem enum global de todos os RPGs.

Status: DRAFT — categorias e critérios de curadoria identificados; catálogo e governança não aprovados.

## Objetivo

Definir como as definições de conteúdo do livro se tornam um catálogo oficial rastreável, revisável e versionado, e como conteúdo oficial é distinguido de aquisição/instância na ficha. Não transcrever o livro inteiro nem transformar texto de regra em comportamento executável automaticamente.

## Princípios e fronteiras

- O livro é a fonte de conteúdo e regra RPG; Penpot indica apresentação e comportamento da ficha, mas protótipos e exemplos visuais não são catálogo oficial (CONTENT-001; CALC-001).
- Toda entrada oficial precisa ter fonte precisa e revisão antes de publicação. Um intervalo de páginas ou item ilustrativo não certifica catálogo completo.
- Conteúdo oficial é diferente de conteúdo personalizado privado e de instância associada a ficha; regras de privacidade/snapshot permanecem CONTENT-002–005 e SPEC-010.
- Uma definição de catálogo não é uma escolha/adquisição do jogador: seleção, treinamento comprado, uso em sessão e inventário são conceitos separados conforme fonte do livro.
- Aprovação editorial, aprovação de regra e aprovação visual são controles distintos. DECISION-021/022 não substituem a aprovação de frames em DECISION-024.
- Registro estruturado de um campo não autoriza cálculo. Automação requer design/especificação explícitos, CALC validado e testes (CALC-001/002).

## Mapa inicial de categorias candidatas

As categorias abaixo vêm do mapeamento de domínio e do inventário inicial. São um backlog de cobertura; não são uma lista fechada de tabelas, catálogo pronto ou promessa de escopo de release. A fonte indicada deve ser refinada até seção/página e BOOK-ID antes do RQ de cada categoria.

| Categoria candidata | Fonte estrutural inicial | Distinções/revisão necessária | Prontidão |
| --- | --- | --- | --- |
| Variante Pessoal | BOOK-011; Livro §2.3, pp. 10–12 | Opções, requisitos, efeitos, escolhas e exceções; não inferir efeitos calculáveis | Indexada parcialmente |
| Personalidade/habilidade vinculada | BOOK-014; Livro §2.4, pp. 12–17 | Traço, escolha e efeito; relação com campo Objetivo não deve ser presumida | Leitura mapeada; catálogo a detalhar conforme RQ |
| Talento | BOOK-018; Livro §3.4, pp. 19–29 | Opções, requisitos, repetição/exceções; exemplos não são catálogo | Contagem estrutural; itens não catalogados |
| Tipos, especializações, básicas e Estilo | BOOK-019/020; Livro §4.1–4.3, pp. 30–56 | Tipo/especialização/progressão/efeito e escolhas condicionais distintos | Parcial; requer SPEC-011 |
| Qualidades e Defeitos | BOOK-021/022; Livro §4.4, pp. 56–59 | Graus, custos, benefícios/prejuízos reais e requisitos | Parcial |
| Arquétipos | BOOK-030; Livro §4.8, pp. 64–68 | Modelo de efeito, referência de atributo e casos condicionais | Parcial |
| Modificações | BOOK-031; Livro §4.9, pp. 68–71 | Categoria/grau/espaços, requisitos, excepcionais e referências externas | Parcial; DECISION-025 |
| Limitações | BOOK-032; Livro §4.10, pp. 72–73 | Prejuízo real, concessão e combinação permitida | Parcial |
| Aprimoramentos | BOOK-036; Livro §4.14/§5.4, pp. 77–78/90–92 | Definição, aquisição em PT e relação com Técnica existente | Parcial |
| Treinamentos e perícias | BOOK-038/039; Livro §§5.1–5.6/6.1, pp. 89–97 | Catálogo, requisitos, custo, aquisição confirmada e atributo | Estrutura parcial; detalhar por RQ |
| Equipamento, traje, itens de suporte e propriedades | BOOK-046–048; Livro §§8.1–8.7, pp. 130–144 | Definição, propriedade, quantidade/unidade e instância no inventário | Estrutura parcial |
| Condições | BOOK-052; Livro §10.1, pp. 147–152 | Definição/catalogação separada da aplicação ativa, origem, duração e encerramento | Leitura selecionada; catálogo incompleto |

Inventário, cobertura e próximos lotes são mantidos em [book/README](../book/README.md) e [book/INVENTORY](../book/INVENTORY.md). A categoria só entra em um RQ depois de o lote de fonte pertinente estar semanticamente verificado e as exceções relevantes documentadas.

## Registro e prontidão de cada item

Antes de classificar um item como oficial pronto para seed/publicação, seu registro de trabalho precisa conter:

| Campo de revisão | Evidência exigida |
| --- | --- |
| Identidade e categoria | BOOK-ID estável, nome do livro e categoria sem renomear mecanicamente |
| Fonte | Edição/hash, capítulo, seção e página física 1-based; trecho/fonte preservado no inventário sem cópia indiscriminada |
| Conteúdo | Definição resumida, opções, requisitos, valores, relações, efeitos, restrições e exceções verificadas |
| Classificação | DISPLAY_ONLY, STRUCTURED_DATA, VALIDATION, AUTOMATIC_CALCULATION, SESSION_STATE, GM_DECISION ou NOT_RELEVANT_TO_SHEET, conforme evidência |
| Automação | Se indicada, comentário Penpot/SPEC + CALC completo; estado `NOT_IMPLEMENTATION_READY` não entra como cálculo executável |
| Revisão editorial | Ambiguidades registradas em OPEN_DECISIONS; exemplos e referências externas distinguidos de conteúdo validado |
| Publicação | Autoridade, identificador/versão, data/ator e estado definidos em SPEC-014/015 e decisão de governança |
| Uso em ficha | Regra de versão/instância definida em SPEC-010/012 e rastreabilidade à origem preservada |

“Pronto para RQ” é relativo à capacidade e categoria solicitadas; não afirma que os dez capítulos foram integralmente catalogados.

## Fluxo conceitual de curadoria

1. Selecionar categoria e lote de páginas necessário ao RQ.
2. Extrair e conferir fonte — texto e tabela visual quando layout altera interpretação — mantendo edição/hash e página física.
3. Criar/atualizar entradas BOOK e registrar requisitos, exceções e ambiguidades.
4. Confrontar comportamento de ficha com comentários Penpot pertinentes; conflito mecânico/UX vai para DECISION-REQUIRED.
5. Fazer revisão editorial/mecânica do lote; a autoridade de quem pode aprovar/publicar permanece DECISION-021.
6. Versionar/publicar apenas após decisão de governança; seed futuro deve ser determinístico, rastreável e reproduzível.
7. Para uso numa ficha, aplicar política de fixação/snapshot definida em SPEC-010/012; atualização da fonte nunca propaga silenciosamente.

Este fluxo descreve gates; não cria estado `draft`/`published`, permissões de painel, workflow de revisão, pipeline automatizado de PDF, seed ou schema.

## Regras de produto relacionadas

- CONTENT-001: conteúdo oficial administrado, categorias derivadas do livro.
- CONTENT-005: editores base podem ser compartilhados entre origem oficial, privada e instância da ficha quando fizer sentido; destino e autorização continuam separados.
- TEMPLATE-001/002/003 e DECISION-022: governança de templates é relacionada, mas template da ficha não é sinônimo do catálogo de conteúdo RPG.
- DECISION-021: publicar/versionar e fixar ou referenciar conteúdo oficial na ficha.
- DECISION-024/025/029/033: aprovação visual, referências externas, campos condicionais/automação e fonte Livro do Mestre.

## Entradas e dependências

Livro/hash e [inventário BOOK](../book/INVENTORY.md); CONTENT-001/005; CALC-001/002; SPEC-003/010/011/012/014/015/017; DECISION-021/022/024/025/029/033; comentários Penpot e [SOURCES](../SOURCES.md).

## Cenários de aceite futuros

- Item publicado tem fonte verificável, revisão e versão/política de uso em ficha.
- Item cuja seção, requisito ou exceção não foi verificada fica fora do catálogo publicado da capacidade em questão.
- Exemplo do livro/design e referência externa não validada não é listado como conteúdo oficial.
- Conteúdo manual/narrativo não é convertido em efeito/cálculo automático.
- Alterar versão oficial não modifica silenciosamente ficha/instância existente.
- Permissão de criar/editar/publicar conteúdo oficial depende de autoridade explícita; usuário comum não publica por ser membro de ficha.
- Seed futuro, quando especificado, pode ser reproduzido a partir de entradas revisadas e não modifica arquivo-fonte.

## Critério de conclusão

Para cada categoria incluída no RQ: catálogo e cobertura delimitados; itens necessários revisados com BOOK-ID/seção/página; exemplos e omissões explícitos; autoridade de publicação resolvida; versão e fixação em ficha especificadas; conflitos encaminhados; seeds/tests e casos negativos definidos. Pendências de outras categorias podem continuar abertas. Nenhuma SPEC aprova por si só os catálogos dos dez capítulos.
