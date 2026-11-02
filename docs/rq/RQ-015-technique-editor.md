# RQ-015 — Editor de Técnicas, MD-02

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW. Branch: rq/015-technique-editor.

Pedido explícito: implementar a proposta MD-02, página Penpot 53019619-e2ed-8031-8008-dff5b6d1f6a6, arquivo db879e1e-2a0e-810a-8008-d4337802dd47. Comentários PENPOT-262–267. Depende das alterações locais de RQ-014, preservadas na mesma árvore sem commit.

## Critérios fechados

- Um rascunho e uma superfície: Identificação, Funcionamento contextual, Modificar técnica e Resumo acessível; sem wizard ou modais empilhados. Arquétipo e atributo são seletores evidentes.
- Os 13 modelos do livro orientam campos e referências. Preservar entradas anteriores e sinalizar escolhas incompatíveis após troca. Dados antigos não são reinterpretados pela descrição ou nome de habilidade.
- Refinamento da ficha: “+ Tipo de dano” abre um seletor com os 13 tipos enumerados na fonte vigente, §7.12; tipo já registrado aparece como adicionado. Selecionar cria a entrada da ficha e abre seus ajustes de RD, Resistência e Imunidade.
- Refinamento explícito do usuário: “Passiva” é somente Arquétipo, nunca uma opção de Ativação; a Passiva usa “Sem ação” por padrão (ou “Reação” quando o funcionamento for Reativa). Passivas apresentam um único resultado fixo, sem Intensidades Básica, Potencializada e Extrema. Registros antigos com ação “Passiva” são normalizados no rascunho aberto no editor.
- Calcular somente regras explícitas: DP, Maestria, benefício principal por Intensidade, distâncias, área, PI e capacidade. Reutilizar Ataque/CD existentes; não debitar recursos na criação. Grau não multiplica dano/PI; PT permanece manual.
- Decisão explícita do usuário em 31/10/2026: **manter piso universal anterior, no resultado final**, inclusive distâncias e RD de Reforço. Supera as exceções de arredondamento do livro online e dos exemplos MD-02. Os demais cálculos fora do editor não são alterados.
- Modificações/catálogo/formulário privado de RQ-014 permanecem únicos. Limitações padronizadas e capacidade de Aprimoramentos ficam em Ajustes com a mesa, opcionais. Qualidade é vinculada explicitamente à Modificação.
- Estado mecânico tipado/versionado do módulo; resultados são derivados dos dados atuais, sem JSON irrestrito, novo sistema de autorização ou segunda biblioteca. Campo antigo é conservado quando um cliente anterior não enviar a configuração.
- Modelos/efeitos particulares sem regra ou dados suficientes ficam Pendentes ou manuais com origem. Não interpretar prosa, inventar bônus ou extrair dano de equipamento por texto.
- Casos negativos de privacidade, Viewer, payload desconhecido, referências a equipamento de outra ficha, retry e concorrência; persistência/reload, testes de cálculo com frações e ramo arma/resistência exclusivo; visual e teclado aplicáveis.

## Limite conhecido

A ficha atual tem inventário, mas não um cadastro estruturado de ataques com dano. O editor poderá vincular um item da própria ficha; a expressão normal do golpe precisa de registro manual explícito enquanto essa fonte não existir. Não deduzir dano da narrativa do equipamento nem criar uma nova lógica de ataque.

Fonte mecânica: Livro do Jogador online indicado pelo usuário, §§2.2, 4.4, 4.6–4.14, 5.4, 7.12, revisão AHj4eMT9IIrzNrx06NwVKBPr0Z-STfQIh0V-UueyJEI_FtJDBcW1DVGaqVe4My0tIjAVDOv0h7W3nAXukcZbslYhD9_I5Dt08Ubostj7Uw0. Fontes históricas de RQ-014 permanecem intactas.

## Entrega local

Implementado e aplicado LOCAL sem reset, com usuários/fichas/Técnicas/conteúdo/Vault preservados. [Relatório e arquivos](../systems/individualidades/MD02_IMPLEMENTATION.md), [suíte isolada](../sources/rq015-technique-editor-validation.json), [aplicação local](../sources/rq015-local-application.json) e [fechamento](../sources/rq015-delivery.json). Não houve commit/push/deploy.
