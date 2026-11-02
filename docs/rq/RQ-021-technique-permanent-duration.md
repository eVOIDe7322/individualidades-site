# RQ-021 — Duração Permanente em Técnicas

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW — migration applied to LOCAL; `pnpm typecheck` and `pnpm check:docs` pass. Functional tests were not run.

## Objetivo

Permitir que a duração de uma Técnica seja registrada como Permanente no editor e exibida no resumo e na ficha.

## Critérios

- O seletor de duração inclui Permanente.
- Selecionar Permanente grava `duration_kind = permanent` e preenche o valor exibido como “Permanente”; não exige texto livre adicional.
- Ao trocar de Permanente/Instantânea para outra duração, o campo textual volta a aparecer vazio para registrar a duração escolhida.
- Contrato, domínio e validador do banco aceitam o novo valor tipado; entradas existentes permanecem válidas.
- A opção apenas registra a escolha na Técnica. Não define custos, cancelamento, ativação, pagamento, permanência fora da ficha ou efeitos mecânicos adicionais.

## Fonte e limite

Pedido explícito do usuário em 2026-11-01. O Livro atual §4.12 enumera Instantânea, Duradoura, Sustentada e Concentrada, sem uma regra para duração Permanente. A opção solicitada é adicionada como escolha de registro; nenhuma regra além do rótulo e do valor persistido é inferida.
