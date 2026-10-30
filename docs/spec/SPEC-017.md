# SPEC-017 — Design System

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Penpot legado é RPG System Individualidades / Sheet UI Character Sheet. A nova página CORE PLATFORM / APP SHELL tem 50 boards REVIEW, incluindo login/recuperação, conforme autorização explícita do usuário para criar design. [Design Architecture](../CORE_UX_DESIGN_ARCHITECTURE.md) documenta propostas e limites. Componentes específicos não se tornam shared/ui por semelhança visual; proposta desenhada não é baseline aprovada.

Status: DRAFT — propostas visuais atuais de Core e Individualidades foram aprovadas em 2026-10-27 (DECISION-024); handoff de tokens, acessibilidade validada e referência determinística ainda não estão concluídos.

## Objetivo

Definir como a evidência visual e de interação do Penpot será convertida em especificação verificável para o produto web: referências aprovadas por capacidade, tokens, componentes, estados, regras responsivas, assets e baselines visuais. A especificação preserva a distinção entre protótipo, conteúdo editorial e UI aprovada.

## Entradas

- Arquivo Penpot conectado e suas páginas/boards: [DESIGN_SYSTEM](../DESIGN_SYSTEM.md).
- Comentários originais e interpretações: [PENPOT_NOTES](../PENPOT_NOTES.md).
- Decisões de produto e pendências: [BUSINESS_RULES](../BUSINESS_RULES.md) e [OPEN_DECISIONS](../OPEN_DECISIONS.md).
- Mapa do domínio, catálogo e política de automação: SPEC-003, SPEC-011 e [CONTENT_MODEL](../CONTENT_MODEL.md).
- Evidências arquivadas e datadas: [SOURCES](../SOURCES.md) e `docs/sources/`.

## Saídas obrigatórias por capacidade

1. Registro de frames aprovados com `file_id`, `page_id`, `node_id`, revisão/captura, nome, estado, dimensão do board e responsável/data de aprovação.
2. Inventário ligado ao Penpot: token/style ou valor observado → node de origem → token CSS → componente/feature consumidora → evidência visual. Valor sem token confirmado permanece observação, não token oficial.
3. Tipografia (família, pesos, licença/origem e carregamento), cores, espaçamentos, grids, bordas, elevação, ícones/assets e componentes/variantes/estados, apenas quando encontrados e aprovados.
4. Comportamento responsivo aprovado por viewport e estado; não inferir viewport a partir da dimensão do board.
5. Comentários pertinentes reconciliados e associados a PENPOT-xxx, Business Rule/SPEC e futuro RQ; comentário não resolvido que altera comportamento bloqueia o RQ afetado.
6. Referência visual reproduzível: frame/estado, viewport, escala, fontes carregadas, fixture estável, captura aprovada e critério/tolerância de comparação.

## Estados de evidência

- `CAPTURED`: observada no Penpot ou em snapshot datado; não implica validação.
- `REVIEW`: protótipo em revisão; não implementar como visual final.
- `PENDING`: falta decisão, comentário ou evidência necessária.
- `APPROVED`: aprovação explícita rastreada para o frame/capacidade e estado. Nome da página, sufixo “Approved”, comentário resolvido ou aparência plausível não bastam isoladamente.

O estado precisa ser registrado por capacidade/frame, não extrapolado para a página inteira. Materiais editoriais 6×9 são referências do livro e não definem breakpoints da SPA.

## Método

1. Confirmar arquivo, página, revisão e IDs via MCP em leitura; guardar data e escopo da captura.
2. Inventariar boards e componentes candidatos sem alterar o Penpot. Distinguir boards de ficha, componentes reutilizáveis e arte editorial.
3. Consultar comentários e preservar texto original/respostas em PENPOT_NOTES; mapear cada comentário relevante para nó e regra/SPEC. Não substituir evidência histórica quando um comentário for resolvido ou supersedido.
4. Extrair estilos/tokens e suas referências; confirmar fontes e assets antes de propor CSS. Resolver conflitos como DECISION-REQUIRED.
5. Solicitar/aplicar aprovação visual explícita por capacidade, incluindo estados, responsividade e viewports.
6. Só após aprovação, definir captura automatizada determinística e referência de regressão visual.

## Regras para a implementação futura

- Radix fornece comportamento acessível; aparência segue tokens e componentes aprovados, via CSS Modules e CSS Variables.
- Não introduzir fontes, cores, espaçamentos, grids, ícones, breakpoints ou variantes por inferência.
- Cálculos só entram no inventário de automação quando a ficha/design identifica explicitamente entrada, saída e momento de atualização; registrar CALC-xxx e a fonte. A presença de números ou fórmulas num frame não autoriza automatização.
- Baseline exige viewport aprovado, densidade/escala registrada, fonte local carregada, dados estáveis e estado reproduzível. Tolerância deve ser explicada por artefato, não usada para ocultar divergência.
- Relacionar referências com SPEC/RQ; nunca atribuir `RQ-xxx` visto no Penpot como ID de requisito deste repositório.

## Pendências e dependências

- DECISION-015: resolvida para desktop/laptop/tablet landscape; mobile completo fica fora do escopo visual atual.
- DECISION-016: viewports/fonte/espaçamento aprovados; escala/tolerância de baseline pendentes.
- DECISION-024: resolvida para designs atualmente apresentados; novos estados/capacidades exigem aceite próprio.
- DECISION-025: validação/versionamento das referências editoriais externas.
- DECISION-029: efeitos condicionais/manuais relacionados a automação.
- DECISION-032: cobertura de comentários por página via API do plugin.

Estas decisões bloqueiam somente as capacidades visuais/automáticas a que se aplicam; não impedem documentar evidências já capturadas nem bootstrap técnico sem UI final.

## Critério de conclusão

Para cada capacidade incluída no RQ: frames/estados e comentários relevantes rastreados; tokens e assets aprovados ou explicitamente não aplicáveis; responsividade/viewports decididos; conflito/pendência que afeta comportamento resolvido; referência visual e aceite reproduzíveis. Não declarar SPEC inteira concluída enquanto houver capacidades de UI ainda sem decisão visual. O bootstrap documental permanece válido com esta SPEC em DRAFT.

## Aceite posterior da concisão da ficha — 2026-10-28

Registrado em [PENPOT_NOTES](../PENPOT_NOTES.md) para as cópias atuais. Aprovação visual deixa de ser gate desse material, sem transformar exemplos em defaults, raster em renderer ou dispensar testes de acessibilidade/integração do RQ-005.
