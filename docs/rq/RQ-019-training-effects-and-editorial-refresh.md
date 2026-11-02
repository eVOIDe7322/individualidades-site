# RQ-019 — Efeitos automáticos e revisão editorial dos Treinamentos

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW.

## Objetivo

Deixar os textos oficiais dos 18 Treinamentos mais claros e aplicar automaticamente os efeitos de evolução cujo alvo e valor podem ser identificados de forma tipada na ficha.

## Regras aplicadas

- Atualizar somente a descrição oficial, por item_id e com guarda sobre o texto anterior. Preservar requisitos, custos, fonte, edição do usuário, dados de compra, snapshots privados e histórico.
- Melhorar Atributo solicita o atributo na confirmação da compra. Cada registro oficial soma +1 ao atributo efetivo, sem alterar o valor-base editável. O bônus entra em perícias, combate, expressões, alcance e recursos calculados.
- Casca Grossa soma `2 × CON` aos PV máximos; Vitalidade Exponencial soma `5 × NVL`. Valores acompanham automaticamente os atributos e o nível correntes.
- Ao uma compra ou ajuste de Treinamento elevar PV/PE máximos, a operação ajusta os atuais pela diferença, preservando dano/gasto. PT continuam sendo informados e registrados manualmente.
- Expansão de Reserva segue RQ-018 e soma +2 ao PI Máximo por aquisição oficial.
- Efeitos são escolhidos pelo vínculo oficial tipado, nunca inferidos do nome ou da prosa. Conteúdo personalizado não executa esses efeitos.
- Aprender Técnica, Aprimorar Técnica e Mobilidade Avançada mantêm as decisões específicas em seus registros atuais; esta execução não cria relação estrutural nem bloqueio de compra para esses casos.

## Fontes

Livro atual de Individualidades: capítulos 2.3, 5.1–5.6, páginas impressas 8 e 74–78; SHA-256 `1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57`. As descrições revisadas e suas fontes antes/depois ficam em [RQ-019 training improvements](../sources/rq019-training-improvements.json). A edição preserva regras e custos estruturados no catálogo.

## Dados e implementação

- Campo tipado `attribute_increase` na instância de treinamento; nulo para os demais treinamentos.
- IDs oficiais para Melhorar Atributo, Casca Grossa e Vitalidade Exponencial. A identidade da instância segue o vínculo `instance_id` / `official_item_id`.
- Cálculos derivados no domínio Individualidades; ajuste transacional de PV/PE atuais quando aquisições ou alterações de atributos aumentam seus máximos.
- PT, quantidade máxima de aumentos por nível, teto de atributo e seleção/registro de Aprimoramentos continuam fora dos cálculos automáticos implementados neste RQ.
- Aplicado somente no Supabase LOCAL, sem reset: `20261101200140_training_effects.sql`, `20261101200645_training_effects_followup.sql` e `20261101221500_training_improvements.sql`. Nenhum projeto remoto, usuário, cargo ou ficha de outra pessoa foi alvo.

## Validação

`pnpm typecheck` passou após regenerar os tipos DB. As três migrations locais foram aplicadas sem reset; nenhuma suíte de testes foi executada.
