# RQ-009 — Cards dos estágios do enfoque

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW. Branch: rq/009-focus-ability-cards.

Pedido explícito: mostrar as habilidades automáticas do enfoque em três cards na ficha. Fontes: livro atual (PDF pp. 27–28, 34–35, 41–42), progressão documentada em [CURRENT_RULESET](../systems/individualidades/CURRENT_RULESET.md) e estilo já aplicado às habilidades básicas em RQ-008.

## Critérios

- Na página Talentos e Habilidades, seção própria com Inicial/nível 1, Avançado/6 e Máximo/12, em três colunas no desktop e empilhados na largura reduzida existente.
- O enfoque selecionado determina os textos, preservados do livro atual para os nove enfoques. Trocar enfoque substitui a apresentação; o nível calculado pelo XP determina recebido/futuro, com indicação textual além da cor.
- Sem enfoque, manter os três cards em estado pendente. Sem seleção manual, duplicação de registros, escrita na Sheet ou execução automática dos efeitos descritos.
- Reutilizar o estilo de recebidas/futuras das básicas. Nenhuma alteração em Core, banco, catálogo administrativo ou permissões; os estágios são textos compilados do módulo, fora dos 99 itens editáveis do RQ-008.

## Validação

Tipos, lint, 21 testes web e build passaram; documentação e fronteiras AST também. Testes cobrem troca de enfoque, estados sem escolha e recebimento nos níveis 1/6/12. Preview isolado no navegador conferiu três colunas em 1440×960 e empilhamento em 740×960; capturas inspecionadas em tmp/rq009-ui. Não constitui teste ponta a ponta da ficha autenticada nem baseline visual aprovada. Sem alteração no Penpot, banco ou produção.
