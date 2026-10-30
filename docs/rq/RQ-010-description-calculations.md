# RQ-010 — Cálculos nas descrições

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW. Branch: rq/010-description-calculations.

Fonte: pedido explícito do usuário para expressões entre chaves, siglas de atributo em maiúsculas, PROF e NVL; tooltip com substituições como FOR(2). ADR-018: módulo específico; não é engine de efeitos, builder ou DSL geral do Core.

## Critérios fechados — CALC-123

- Descrições de registros/qualidades/defeitos, básicas, enfoque, variante/personalidade, Técnicas e previews de catálogo dentro da ficha interpretam somente expressões delimitadas por `{}`. O editor conserva a expressão original; a leitura mostra resultado destacado.
- Campos de texto multilinha editados diretamente na ficha também alternam para leitura calculada quando contêm chaves. O lápis reabre o texto original; falha de persistência mantém o rascunho disponível para retry.
- Entradas: FOR/VEL/INT/CAR/CON/TEC/POD dos atributos atuais; PROF e NVL da progressão já calculada por XP. Siglas são sensíveis a maiúsculas. Mudanças na ficha recalculam a apresentação sem persistir resultados ou alterar efeitos/recursos.
- Operações: `+`, `-` (também `−`), `*`/`×`, `/`/`÷`, parênteses, sinais unários e números decimais com ponto ou vírgula. Precedência aritmética usual; piso somente no resultado final, conforme decisão explícita do sistema. Exemplo: `{VEL / 2 * 2}`, VEL 3 → 3; `{-3 / 2}` → -2.
- Resultado focável por teclado; hover/foco exibe expressão expandida e resultado: `FOR(2) + PROF(2) = 4`. Escape fecha tooltip. Texto sem contexto de ficha permanece literal.
- Expressão inválida, variável desconhecida, divisão por zero, número não finito ou limite excedido permanece como texto original. Não executar JavaScript: parser restrito, sem eval/Function, chamadas ou acesso a propriedades. Limites: 256 caracteres, 128 tokens, profundidade 32 e magnitude 10¹² nas entradas/intermediários/saída.
- Nenhuma conversão automática da prosa existente nem imposição de requisitos. Banco, permissões e persistência da descrição permanecem nos fluxos já existentes.

## Validação

43 testes web passaram, incluindo parser (precedência, piso final, siglas, expressões inválidas/limites), renderização/recalcular/tooltip e edição inline com falha de save. Tipos de todos os packages, lint, build/scan do bundle e fronteiras AST passaram. Preview isolado no Chromium provou hover, foco, Escape, edição da expressão original e recomputação ao mudar atributo. Capturas tmp/rq010-ui/hover.png e updated.png foram inspecionadas. Não é teste autenticado de persistência nem baseline visual aprovada. Sem alteração no Penpot, banco, permissões ou remoto.
