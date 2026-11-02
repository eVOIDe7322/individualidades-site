# RQ-018 — PI máximo base e bônus automáticos

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW.

## Objetivo

Manter a capacidade informada na Montagem da Base como valor-base único e exibir em Técnicas o PI Máximo total, somando os bônus oficiais de Treinamentos identificados por vínculo de catálogo. O PI máximo em jogo continua descontando o PI reservado.

## Critérios

- O PI máximo base é editável na página Montagem da Base.
- Na página Técnicas, “PI Máximo” é somente leitura e representa o PI máximo base mais bônus oficiais aplicáveis.
- Expansão de Reserva oficial soma +2 PI Máximo por aquisição registrada na ficha, identificada pelo ID do conteúdo vinculado, nunca por nome ou texto livre.
- PI reservado mantém o ajuste manual e soma os compromissos das Técnicas ativas, conforme RQ-020.
- PI máximo em jogo desconta PI Reservado total e PI Passivo automático, sujeito às fórmulas de saída existentes.
- Ficha Geral continua exibindo o máximo em jogo como informação do recurso; nenhum valor é duplicado ou sincronizado por duas entradas.
- A regra automática segue Individualidades atual, §2.3, p. 8, e §5.5, p. 76. Custos em PT, teto de aquisições por Reserva e outros requisitos continuam sem automação nesta mudança.

## Fonte e decisão

Pedido explícito do usuário em 2026-11-01: definir PI máximo na Montagem da Base, mostrar em Técnicas o PI Máximo com bônus de Treinamentos aplicados automaticamente e distinguir a capacidade total do máximo em jogo após reserva. O campo persistido da Base segue sendo a referência inicial; bônus derivados não são gravados novamente.
