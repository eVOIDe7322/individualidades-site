# RQ-028 — Atualização do livro de regras para V1.0

Scope: SYSTEM/INDIVIDUALIDADES.

**Fonte:** [Individualidades V1.0](../../references/individualidades/v1.0/Individualidades-V1.0.pdf)

**Base de comparação:** [RQ-027 · V0.9](RQ-027-book-v09-refresh.md)

## Catálogos e cálculos

| Item | Dano V1.0 | Preço V1.0 |
| --- | ---: | ---: |
| Pistola | 4d8 | $ 2.500 |
| Submetralhadora | 4d8 | $ 5.000 |
| Espingarda | 6d8 | $ 4.500 |
| Rifle de Assalto | 5d8 | $ 8.000 |
| Rifle de Precisão | 5d10 | $ 12.000 |
| Munição leve (30) | | $ 120 |
| Cartuchos de espingarda (12) | | $ 120 |
| Munição longa (60) | | $ 300 |
| Munição pesada (10) | | $ 250 |

Dano na p. 127. Preços nas pp. 130–131. O catálogo também passa a informar que o preço da arma improvisada depende do objeto.

- Sete entradas existentes de treinamento recebem texto, requisitos ou custos revisados nas pp. 84 e 87–89. Seis entradas novas das pp. 89–90 elevam o total de treinamentos para 24.
- Vitalidade Exponencial concede 3 PV por nível. Reserva de Fôlego concede 2 PE por compra oficial vinculada, com máximo de 8 PE. Os cálculos do navegador e do servidor seguem os mesmos valores.
- Reserva de Fôlego conserva custo variável no texto, com sequência de 10, 15, 20 e 25 PT nos níveis mínimos 1, 4, 7 e 10. O campo de PT da ficha registra o custo efetivamente pago. As escolhas e demais efeitos de treinamento seguem o fluxo manual existente.
- A seção [Regras atuais](../systems/individualidades/CURRENT_RULESET.md) documenta a criação, Dor, Ferimentos Brutais, Analisar Ameaça e os ajustes nas regras de combate e de equipamento. Esses procedimentos continuam sob resolução da mesa.

## Proveniência e compatibilidade

O [manifesto de diferenças](../sources/rq028-v10-changes.json) registra os dados alterados. O gerador valida o PDF e os contratos, corrige referências de página e produz uma migração para as 319 entradas oficiais existentes e as seis novas. Cada entrada oficial existente conserva seu ID, e cada ficha mantém suas instâncias, snapshots e valores persistidos. A apresentação dos valores derivados usa as regras atuais a partir da atualização.

Novos rascunhos e inicializadores usam o hash V1.0. Fichas e templates publicados continuam aceitando V0.9 e a edição de outubro. Uma ficha criada a partir de uma versão publicada conserva o hash dessa versão.

## Validação

- Executar `node scripts/build-rq028-book-refresh.mjs --check` para verificar a origem e a reprodução da migração de dados.
- Verificar os casos de compatibilidade na criação de ficha, os cálculos de treinamentos oficiais e os valores do catálogo.
- Conferir a migração em um banco descartável e repetir a aplicação para verificar a preservação de IDs, as referências e a ausência de duplicação.

O build web, a verificação de tipos, o gerador e os 90 testes Node passaram. A validação com banco descartável, pgTAP e Playwright ficou pendente porque o Supabase CLI não conseguiu iniciar o banco temporário sem o Docker Engine.
