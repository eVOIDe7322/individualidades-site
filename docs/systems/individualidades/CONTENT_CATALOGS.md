# Catálogos e seleção — RQ-007

Scope: CROSS-CUTTING. Propriedade, vínculo de sistema, snapshots, autorização e revisão são Core; tipos, formulários e requisitos são SYSTEM/INDIVIDUALIDADES. Implementação em [RQ-007](../../rq/RQ-007-content-catalogs.md).

## Fonte atual — V0.9

Edição de 141 páginas fornecida em 05/11/2026, SHA-256 `2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57`. [Catálogo atualizado](../../sources/rq027-v09-individualidades-catalog.json), [habilidades básicas](../../sources/rq027-v09-basic-abilities.json) e [Modificações](../../sources/rq027-v09-modifications.json) preservam hash e página. O gerador `node scripts/build-rq027-book-refresh.mjs` valida os contratos e produz apenas a migration local versionada; não conecta nem aplica nada em banco remoto. A fonte RQ-007 de 28/10 e o gerador histórico permanecem preservados.

| Tipo | Opções | Páginas V0.9 |
| --- | ---: | --- |
| Variantes | 6 | 10 |
| Personalidades e habilidade vinculada | 17 | 10–14 |
| Talentos | 75 | 16–25 |
| Habilidades escolhidas | 81 | 33–53 |
| Habilidades básicas | 18 | 31–32, 39–40, 47–48 |
| Estágios de enfoque | 27 | 30–31, 38–39, 46–47 |
| Modificações | 24 | 65–66 |
| Equipamentos, suporte e munições | 44 | 124–130 |
| Treinamentos e aquisições de desenvolvimento | 18 | 84–89 |
| Condições | 36 | 137–141 |

Habilidades escolhidas: 27 por especialização; no conjunto de cada especialização há nove opções comuns e seis por enfoque. Nos níveis 2, 6 e 10, cada faixa oferece três comuns e duas opções por enfoque. O catálogo e os estágios foram revisados para V0.9, inclusive o nome Flanqueador; o identificador persistido antigo `escaramucador` permanece como chave compatível. O seletor disponibiliza opções sem bloquear por nível, especialização, enfoque ou pré-requisitos. Texto não é uma linguagem executável.

## Fluxo

Abrir → buscar/filtrar → pré-selecionar → ler prévia/requisitos → confirmar. Pré-selecionar não grava Sheet. Criar personalizado → validar e persistir biblioteca privada → voltar ao seletor com busca preservada → confirmar aquisição separadamente. Cancelar/Esc não confirma, clique externo não fecha e foco volta ao acionador. Se a nova opção ficar fora dos filtros, a prévia informa isso.

Fonte: [comentários e geometria do Penpot](../../sources/rq007-penpot-catalogs-2026-10-28.json), especialmente PENPOT-155–160/163. O rótulo histórico “Criar e usar” conflita com PENPOT-159: prevalece “Criar e voltar”. Não houve alteração nem remoção de comentários/frames.

Equipamento na tabela abre seleção; quantidade, peso, estado e notas são dados da instância. Peso desconhecido permanece nulo. Não há débito automático de dinheiro. Condição é instância ativa com origem e duração; sua prosa não aplica outros efeitos.

Qualidades e defeitos têm criação direta conforme PENPOT-98/122/123. Técnicas seguem identificação → parâmetros de uso → descrição → revisão manual, conforme PENPOT-108/112/118 e 126–140, nos boards `1078c1b9-eb75-8020-8008-d57150b2af51`, `1078c1b9-eb75-8020-8008-d57156a3b8cc` e `1078c1b9-eb75-8020-8008-d5715cb8f67e`. Os campos de alcance/área, atributo do efeito, alvo, pagamento, gatilho e frequência ficam separados e tipados. Revisão manual não é um calculador de construção; exemplos de personagens/Técnicas não são sementes oficiais.

## Atualização e privacidade

Decisão explícita de 28/10/2026: conteúdo oficial acompanha a definição corrente publicada no catálogo. O vínculo guarda identidade oficial estável; cada leitura resolve sua versão atual. Quantidade, peso ajustado, estado, notas, usos, duração e PT pagos continuam pertencendo à instância. O app reconsulta em 30 segundos quando não há alterações pendentes e ao recuperar foco; editar/sincronizar não é sobrescrito por polling.

Publicação de catálogo ocorre por mudança revisada e migration com versão/proveniência. Trocar um arquivo PDF no disco não publica conteúdo automaticamente. UI administrativa de publicação e consulta de versões históricas do catálogo continuam fora deste RQ. O histórico existente registra a operação confirmada e o texto normalizado na ocasião; atualização de catálogo não fabrica uma edição por um membro da ficha.

Conteúdo personalizado continua só do criador. Selecioná-lo copia definição e versão no escopo da Sheet, sem expor ID da biblioteca ou owner no DTO/histórico compartilhado. Atualizar/excluir origem não altera snapshot; nenhum JOIN à biblioteca de outro usuário é usado para renderizá-lo. Registros manuais antigos não recebem origem inventada a partir de nomes.

Treinamentos: criação/prévia não gasta PT. Confirmação registra o gasto em uma revisão atômica; retry reutiliza comando e não duplica compra. O usuário autorizou saldo negativo para ajuste da mesa. Expansão de Reserva, Melhorar Atributo, Casca Grossa e Vitalidade Exponencial aplicam seus valores automáticos quando a aquisição tem vínculo oficial e os parâmetros necessários; demais textos continuam descritivos.

## Banco

`content_private.items` tem sistema, tipo, owner, versão e proveniência relacionais; definição limitada/validada pelo módulo. `sheet_content` tem FKs de sistema/origem e snapshot privado independente. `selection_commands` guarda recibos privados de idempotência; não é endpoint de histórico compartilhado. Todos forçam RLS e negam DML direto ao browser. RPCs revalidam allowlist/conta/membership, lock e revisão antes de gravar. Usuário envia contexto, nunca owner/autor confiável.

Qualidade/aplicações, Defeito/gatilho e parâmetros de Técnica são colunas do módulo. Nenhuma coluna de regra RPG foi adicionada à tabela central de Sheet. A forma híbrida deste recorte não fecha antecipadamente a estratégia de todos os sistemas futuros.

## RQ-008 — publicação de habilidades

Organização editorial [RQ-013](../../rq/RQ-013-structured-ability-text.md): básicas, escolhíveis e talentos usam os campos do formulário Admin, com efeito separado dos cabeçalhos de ação/custo/frequência/requisitos. Informações condicionais permanecem no efeito; não inventar campos ausentes. O [overlay principal](../../sources/rq013-structured-abilities.json) e a [revisão de três edições existentes](../../sources/rq013-reviewed-existing-edits.json) preservam proveniência. Cards exibem requisitos e parâmetros para os três tipos, por snapshot/vínculo da instância. Não foi ampliado o catálogo editável pelo endpoint administrativo nem alterado o mecanismo de autorização.

Treinamentos: [RQ-012](../../rq/RQ-012-training-calculation-formatting.md) revisou as fórmulas descritivas; [RQ-019](../../rq/RQ-019-training-effects-and-editorial-refresh.md) revisou os textos das 18 entradas e aplica efeitos tipados de evolução. Descrições continuam informativas; custos PT não são recalculados nem cobrados outra vez. Expansão de Reserva soma +2 PI Máximo por aquisição ([RQ-018](../../rq/RQ-018-individuality-pi-maximum-source.md)); Melhorar Atributo soma +1 ao atributo selecionado; Casca Grossa e Vitalidade Exponencial alteram PV máximos por CON/NVL. O vínculo oficial é conferido pelo ID e pela instância; texto livre e biblioteca privada não executam esses efeitos.

Estado editorial posterior: [RQ-011](../../rq/RQ-011-ability-calculation-formatting.md) aplica a sintaxe de [RQ-010](../../rq/RQ-010-description-calculations.md) aos cálculos explícitos das definições oficiais e dos enfoques. Dados iniciais citados acima permanecem históricos; o [overlay atual](../../sources/rq011-ability-formatting.json) registra antes/depois e campos guardados. Atributos da Técnica escolhida, rolagens e requisitos não viram valores da ficha por inferência. Bibliotecas e snapshots privados permanecem independentes. Textos mudam de versão sem fabricar revisões de jogadores ou recibos de autoria administrativa para a migration editorial.

O administrador do sistema edita habilidades básicas e escolhíveis em /admin/official-abilities. A página independe de acesso a Sheet e lista somente conteúdo oficial desses dois tipos. As 18 básicas preservam os resumos já aprovados; versões publicadas passam a alimentar a ficha e o modal de especialização. O fallback compilado atende respostas antigas sem o novo campo.

Publicação valida versão esperada e definição, grava antes/depois/autor/data/comando e incrementa a versão na mesma transação. Repetir comando não duplica a publicação; conflito mantém rascunho. Básicas preservam seus níveis/especialização estruturais. Campos operacionais da ficha e snapshots privados não mudam. Reconsulta automática por foco/polling traz o conteúdo atual sem recriar a ficha. [RQ-008](../../rq/RQ-008-official-abilities.md).
