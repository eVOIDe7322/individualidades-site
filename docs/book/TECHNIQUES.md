# Técnicas, Grau e aquisição — mapeamento do livro

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: leitura textual e conferência visual de PDF pp. 63–64, §4.7. Fonte/hash em [SOURCES](../SOURCES.md). O catálogo de Arquétipos, modificações, limitações e usos fica nas seções seguintes e não está coberto por este lote.

## Conceito e orçamento por Grau

Técnica é uma aplicação aprendida da Base. O Grau representa dificuldade de desenvolvimento, define custo em PT e concede Espaços-base para personalização. Grau não aumenta diretamente dano, alcance ou duração; a sofisticação da Técnica não determina automaticamente intensidade do efeito.

| Grau | Referência | Custo em PT | Espaços-base |
| ---: | --- | ---: | ---: |
| G0 | Manifestação Instintiva única | 0 | — |
| G1 | Básica | 10 | 1 |
| G2 | Desenvolvida | 15 | 2 |
| G3 | Avançada | 20 | 3 |
| G4 | Especializada | 30 | 4 |
| G5 | Suprema | 40 | 5 |

G0 é a única Manifestação Instintiva (ver [MANIFESTATIONS](MANIFESTATIONS.md)); não é uma Técnica aprendida com orçamento de Espaços. Para Técnicas G1–G5, a quantidade de Espaços decorre do Grau, enquanto custo final de Modificações/Limitadores e disponibilidade para criar são dimensões separadas.

## Criação e aquisição

O livro orienta descrever o efeito, escolher um Arquétipo, registrar atributo coerente e personalizar com Modificações e Limitações. Se a Técnica reforça arma ou golpe desarmado, registrar qual; o dano final remete à regra de §4.8. O Mestre classifica Grau e requisitos de nível/Técnica segundo o Livro do Mestre §1.3; a pessoa paga PT quando os cumpre.

O Livro do Mestre citado não está no workspace (DECISION-033). Não inventar tabela de nível/requisito, julgamento de Grau, aprovação ou transação de PT a partir da descrição do Livro do Jogador.

## Campos da ficha de Técnica (§4.7, p. 64)

Registrar:

- Nome;
- Arquétipo;
- Grau e requisitos;
- Atributo;
- Ativação;
- Alcance/Área;
- Alvo;
- Efeito-base;
- Modificações;
- Limitações;
- Duração;
- Pagamento;
- Consequência Extrema;
- Descrição.

Técnicas reativas e automáticas acrescentam Gatilho, Momento e Frequência. Registrar Ataque/CD já calculados; eixos e contas de auditoria não pertencem à ficha. Em sessão, declarar Técnica/Intensidade, alvo e ação, pagar PI, rolar e aplicar o efeito. Atualizar valores fora da execução quando atributo, Proficiência ou treinamento mudar. Não preencher seis versões nem distribuir moeda de construção durante combate.

## Fronteiras de domínio e Penpot

- PENPOT-082 descreve criação em etapas com rascunho único ao avançar/voltar e afirma que cadastrar Técnica não executa efeito nem paga PI de uso.
- PENPOT-083 resume o registro por nome, conceito curto e Grau e lê os parâmetros do registro; lista/cartão e modal são consulta/criação, não execução.
- PENPOT-084 define seleção contextual manual de G1–G5 conforme treinamentos e decisão com Mestre; não derivar Grau do nível. Grau atualiza o registro de origem e fornece 1–5 Espaços-base, sem aumentar automaticamente dano, alcance ou duração.
- PENPOT-108/112 separam os campos de Identificação e Parâmetros. Etapa 1 inclui nome, Grau, Arquétipo, ativação, alcance/área, alvo, atributo do efeito e requisitos; etapa 2 inclui duração, pagamento/custo, Recarga, gatilho, momento/frequência e resistência do alvo. Efeito-base/Modificações e descrição ficam em etapas distintas conforme o comentário associado.
- PENPOT-081 trata quantidade disponível para criar como metadado manual, separado do Grau; o formulário não restaura campos de treinamento/PT/quantidade que foram retirados por decisão explícita do produto.
- PENPOT-077 indica lista/cartões de consulta rápida; criação, orçamento de Espaços e escolha de Modificações ocorrem em fluxos próprios. Frames seguem Review; não são aceite visual final.

Ataque e CD exibidos são tratados por CALC-110/113/114/115 e comentários correspondentes da Individualidade, sujeitos a DECISION-027 para casos pendentes. Esse cálculo de ficha não autoriza resolver o uso da Técnica nem seu efeito completo. A criação/compra também não executa PI. Relacionar regras de construção das seções 4.8–4.14 quando forem mapeadas.

## Classificação candidata e rastreabilidade

| Conceito | Tipo | Classificação candidata | Observações |
| --- | --- | --- | --- |
| Técnica | Entidade composta | STRUCTURED_DATA | Campos em §4.7 e no Penpot; modelo de persistência ainda não é definido aqui. |
| Grau | Enum/valor | STRUCTURED_DATA + VALIDATION | Seleção manual; G1–G5 vinculados a Espaços-base e custo PT do livro; não derivar de nível. |
| Requisitos e aquisição | Regra/estado | VALIDATION / GM_DECISION | Grau/nível/técnica são avaliados com base no Livro do Mestre ausente; registrar compra quando elegível, mas não inferir fluxo. |
| Ataque/CD registrado | Resultado calculado exibido | AUTOMATIC_CALCULATION apenas nos CALC especificados | Bases e efeitos de execução permanecem fora desta seção. |
| Execução | Estado de sessão | SESSION_STATE / manual | Declaração, pagamento, rolagem e aplicação são procedimentos da mesa; não automatizar sem RQ. |

Fontes: Livro §4.7 pp. 63–64; §4.6 p. 63 para G0; PENPOT-077, 081–084, 108 e 112; DECISION-027/033; CALC-110/113–115.
