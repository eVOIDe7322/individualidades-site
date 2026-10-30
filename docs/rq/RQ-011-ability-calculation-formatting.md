# RQ-011 — Formatação de cálculos no conteúdo oficial

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW. Branch: rq/011-ability-calculation-formatting.

Pedido: ajustar todas as habilidades à sintaxe aprovada em [RQ-010](RQ-010-description-calculations.md). Revisão de 191 entradas oficiais (18 básicas, 81 escolhíveis, 75 talentos, 17 personalidades) e 27 estágios dos nove enfoques. Mecânicas/PDF e fontes originais permanecem preservados.

## Critérios

- Substituir cálculos explícitos da própria ficha por expressões entre chaves, com FOR/VEL/INT/CAR/CON/TEC/POD/PROF/NVL; preservar pré-requisitos, custos, frequências, mínimos/máximos, alvo e condições.
- Dados permanecem aleatórios/literais: `2d4 + {CON}`, não `{2d4 + CON}`. Atributo escolhido por uma Técnica, valor de outro alvo e substituição de atributo continuam contextuais; não tratar a palavra Técnica em um custo como TEC.
- 64 itens de catálogo (67 campos) e sete estágios possuem cálculos explícitos conversíveis. As outras entradas foram revisadas e não recebem expressões artificiais em números fixos ou requisitos.
- Vitalidade Avançada: texto histórico de PE com teto conflita com a decisão explícita do usuário de piso em todo o sistema. Aplicar `{NVL / 2}` conforme essa decisão; registrar antes/depois e não reescrever fonte original.
- Overlay editorial rastreável em [manifesto](../sources/rq011-ability-formatting.json); originais dos enfoques em [fonte preservada](../sources/rq011-focus-original.json). Tooling não é interpretação dinâmica de regras em runtime.
- Migration somente de dados gerada com `supabase migration new`: schema, grants/RLS/tipos inalterados. DML não é capturado pelo diff declarativo ([documentação oficial](https://supabase.com/docs/guides/local-development/declarative-database-schemas#data-manipulation-language)). Atualizar só campos oficiais cujo texto anterior ainda coincide; incrementar versão uma vez por item e preservar outras edições administrativas. Repetição é inócua. Não fabricar autor/recibo de publicação por usuário: proveniência é a migration editorial e o manifesto versionados.
- Fichas com vínculo oficial recebem o texto atual por leitura/polling já existente. Bibliotecas e snapshots privados e revisões históricas não são reescritos; o proprietário pode editar sua própria cópia no fluxo atual.
- Testar em fixture isolada antes de aplicar LOCAL sem reset. Sem remoto, concessão de cargo ou mudança em Core.

## Validação

[Integração](../sources/rq011-integration-2026-10-28.json): 163 verificações pgTAP, replay idempotente, proteção de edição administrativa e aquisição/avaliação de fórmula pela Data API passaram em fixture descartável. As 11 jornadas Chromium passaram, incluindo tooltip real em estágio de enfoque; captura inspecionada. pnpm check passou em seus gates: documentação/fronteiras/lint/tipos, 43 testes web, 61 testes Node e build/scan. Diff declarativo sem alterações; não há novos tipos para gerar por esta mudança de dados.

[Aplicação LOCAL](../sources/rq011-local-application-2026-10-28.json) concluída sem reset: 64 itens de catálogo, sete estágios compilados, nenhum campo conflitante encontrado. Hashes das bibliotecas privadas, vínculos/snapshots e revisões históricas foram preservados, assim como usuários, fichas, Vault e cargos. Nenhum projeto remoto alterado, commit ou baseline visual nova. O histórico original das fontes e a evidência anterior de RQ-008 foram preservados.
