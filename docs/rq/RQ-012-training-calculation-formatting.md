# RQ-012 — Cálculos nos treinamentos

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW. Branch: rq/012-training-calculation-formatting.

Pedido explícito: aplicar aos treinamentos a formatação de RQ-010/011 (IND-DESC-001/CALC-123). Fonte: 18 treinamentos do catálogo inicial preservado, edição atual do livro, pp. 74–78.

- Nove definições possuem fórmulas de atributos/PROF/NVL conversíveis. Overlay antes/depois em [manifesto](../sources/rq012-training-formatting.json); requisitos, custos e condições permanecem.
- Reserva/Grau, número de compras anteriores e variáveis de outra criatura não são atributos da ficha. Preservar expressões contextuais por inteiro; não calcular parcialmente `10 + 5 × número de Expansões anteriores`. Coordenação continua sendo calculada para cada participante.
- Mostrar a descrição calculada na prévia do catálogo, abaixo do nome na tabela de treinamentos e no formulário de dados da instância. Resolver por instance_id, sem inferir descrição de registros antigos pelo nome. Reutilizar resultados destacados/tooltips e contexto corrente de XP/atributos.
- Compra confirma somente os PT informados e registro existente; cálculo textual não concede PV/PE nem repete compra. Atualizar XP não altera PT pagos. Snapshots personalizados permanecem independentes.
- Migration editorial somente de dados, com guarda por campo anterior, versão incremental e replay inócuo. Sem mudança no schema/grants/RLS/tipos/Core; sem autor administrativo fictício. Aplicar somente LOCAL sem reset após fixture isolada.

## Validação

[Integração](../sources/rq012-training-integration-2026-10-29.json): 168 verificações pgTAP e 12 jornadas Chromium passaram, incluindo compra, tooltip na prévia/tabela/formulário, XP e recarga sem alterar PT. API confirmou definição oficial atual e proteção de edição divergente; replay da migration não muda versões novamente. pnpm check passou em seus gates, com 63 testes Node e 45 web, além de documentação/fronteiras/lint/tipos/build/scan. Diff declarativo sem alterações; nenhum tipo novo. Capturas em tmp/rq012-ui foram inspecionadas, sem baseline visual nova.

[Aplicação LOCAL](../sources/rq012-local-application-2026-10-29.json) concluída: nove treinamentos atualizados, nenhum campo conflitante, sem reset. Usuários/fichas, snapshots/biblioteca privada, revisões históricas, Vault e cargos preservados. Fontes originais e evidências anteriores mantidas; nenhuma alteração remota, commit ou mudança no Penpot.
