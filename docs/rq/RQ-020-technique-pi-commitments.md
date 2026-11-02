# RQ-020 — Compromissos de PI das Técnicas

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW — migration applied to LOCAL; `pnpm typecheck` passes. Automated tests were not run.

## Objetivo

Consolidar os compromissos de PI mantidos em um único total de PI Reservado na página Técnicas, acompanhar ativações de efeitos reservados e descontar o total do PI Máximo em Jogo e do máximo do recurso na Ficha Geral.

## Critérios

- PI Reservado mantém o ajuste manual existente e soma o custo Básico das Técnicas não Passivas com pagamento Reserva que estejam ativas, além das Passivas em modo Reserva.
- Cada Técnica tipada com pagamento Reserva, exceto Arquétipo Passiva em modo Reserva, tem um controle ativo/inativo. Novo estado e registros legados sem estado iniciam inativos.
- Arquétipo Passiva em modo Reserva compromete automaticamente o custo Básico em PI Reservado; não tem toggle. A interface pode discriminar esse subtotal junto às Técnicas ativas.
- PI Passivo é apenas a discriminação do custo de Passivas em Reserva dentro do PI Reservado; não aparece como uma segunda reserva nem é descontado uma segunda vez.
- Outras Passivas (Natural/Livre, Condicional, Reativa ou Automática) não entram automaticamente no total de PI Reservado. Pagamentos condicionais continuam fora do compromisso enquanto não houver uma regra tipada de ativação.
- Custos são derivados das saídas já calculadas para Intensidade Básica, incluindo ajustes de fórmula da ficha. Não criar novo custo, derivação ou consumo.
- A apresentação de Intensidade identifica a forma tipada de pagamento: Consumo, Reserva ou Consumo Contínuo; este último mostra o intervalo configurado ou permanece pendente. O benefício apresentado segue a aplicação calculada da Técnica.
- PI Máximo em Jogo = PI Máximo − PI Reservado total. O mesmo resultado é usado como máximo do recurso PI na Ficha Geral.
- Se um custo de compromisso aplicável estiver pendente, os totais dependentes exibem Pendente em vez de subcontar silenciosamente.
- Ajustes com a mesa podem sobrescrever as fórmulas do subtotal de Passivas em Reserva, do PI Reservado total e do PI Máximo em Jogo, conforme a autorização anterior do usuário; o valor manual de reserva permanece um dos componentes do PI Reservado.
- Dados operacionais de outras páginas e campos são preservados ao alternar o estado.

## Fonte e decisão

Confirmação explícita do usuário em 2026-11-01: Técnicas reservadas ativas contribuem para PI Reservado; Passiva em modo Reserva contribui automaticamente usando o custo Básico. Esclarecimento posterior: todos esses compromissos podem ser consolidados em PI Reservado, sem um segundo card/total PI Passivo.

Fonte mecânica: Livro atual de Individualidades, §4.13, texto preservado em `docs/sources/rq015-technique-book.json` nos parágrafos 130818–131420. A regra do livro define Passiva em Reserva como benefício relevante com PI comprometido e metade do equivalente ativo (piso final). CALC-128 fornece custos de PI; RQ-015 autoriza a saída de custo por Intensidade. Este RQ soma somente o custo Básico persistido/derivado, sem aplicar metade ao custo em PI.

## Limites

- Não debita PI atual, não automatiza recuperação nem altera custos em PT. A etiqueta por Intensidade explica o pagamento; somente PI Reservado é refletido nos valores máximos.
- A interface não infere reserva por prosa, nome, técnica antiga sem configuração, nem por `payment` textual. Só considera campos tipados da configuração.
- Passivas condicionais que reservem PI após gatilho não são somadas automaticamente; exigem regra/estado adicional em RQ futuro.
- Nenhuma alteração no Core ou em outros sistemas.
