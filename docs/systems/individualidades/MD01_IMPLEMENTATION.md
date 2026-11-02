# MD-01 — implementação do seletor de Modificações

Scope: SYSTEM/INDIVIDUALIDADES. Branch: `rq/014-technique-modifications`. Requisito: [RQ-014](../../rq/RQ-014-technique-modifications.md).

## Resultado

A criação de Técnica usa uma única tela compacta. “Adicionar modificação” troca o conteúdo do mesmo modal pelo seletor de intenções; detalhes, configuração e criação personalizada conservam o rascunho. Não há submodais empilhados. O resumo de Espaços e as escolhas permanecem visíveis, com adição, remoção e configuração imediatas.

Complemento: intenções, opções e Modificações escolhidas mostram um card de descrição/custo/referência em hover ou foco por teclado. Escape o dispensa sem sair do seletor; consultar não adiciona itens. O complemento passou nos 53 testes web e em preview Chromium de hover/foco/Escape e limites do viewport desktop/laptop.

Correção posterior de descoberta: os 11 grupos de intenção estão sempre disponíveis e “Lista completa” apresenta as 24 referências com seus nomes originais. O contador separa livro/personalizados; entradas oficiais sem mapeamento também são exibidas. Reconferência no livro pp.57–59 e cobertura de cada entrada em exatamente um grupo. Verificados 55 testes web, sete testes específicos de Modificações no Node e preview Chromium com as 24 opções. Cards informativos são exclusivos: hover/foco em uma opção dispensa o card anterior.

As 24 referências foram conferidas no livro atual, pp.57–59, e publicadas no catálogo já existente. A criação privada foi extraída para um componente compartilhado e usa a mesma operação, idempotência e biblioteca. A Técnica armazena snapshot privado sem ID da biblioteca; conteúdo oficial acompanha a referência oficial atual. Registros antigos permanecem compatíveis.

Alcance ampliado aplica uma única duplicação sobre o alcance original avaliável, conservado no registro. A área permanece independente. Precisão reutiliza o cálculo existente da Individualidade, com a escolha entre Ataque +2 e CD +1. PT e PI não são debitados automaticamente.

## Regras ainda manuais

- Potência, DP, dano e Intensidade; dimensões de área por Arquétipo; movimento, interceptação e aplicação de condições.
- Resolução de gatilhos, frequência e ações de manifestações. Os parâmetros podem ser registrados, sem execução de combate.
- Avaliação de Limitações/Aprimoramentos e compatibilidade da Qualidade usada para desconto. A origem e os limites são validados; a avaliação permanece humana.
- Alcance textual como “Pessoal”, “Toque” ou prosa não é convertido em metros. A interface informa a necessidade de ajuste manual.
- Grau é informado pelo usuário, incluindo “G0 — Manifestação Instintiva” (livro §4.6–4.7 p.53): 0 PT e sem Espaços-base, sem construção de Modificações. O consumo manual de PI permanece independente. Não foi criada progressão automática de Grau nem cálculo de PT.

Ver DECISION-064 em [OPEN_DECISIONS](../../OPEN_DECISIONS.md). Nenhuma fórmula ausente foi inventada.

## Verificação

`pnpm check`: documentação, fronteiras, lint, tipos, 52 testes web, 72 testes Node e build aprovados. `pnpm test:edge`: contratos/domínio resolvidos no runtime isolado, sem rede nem portas publicadas.

Fixture Supabase isolada: 188 assertions pgTAP, testes Data API de persistência/retry/referências oficiais/privacidade e 14 jornadas de navegador aprovados. Os advisors de segurança não retornaram findings warn/error. A fixture foi removida ao terminar; não houve reset da base de uso.

Evidência versionada: [validação](../../sources/rq014-technique-modifications-validation.json) e [proveniência das 24 referências](../../sources/rq014-modification-catalog.json). Capturas locais: `tmp/rq014-ui/`, nos estados editor, seletor, configuração e editor a 1024×768. Conferência visual contra MD-01, sem declarar uma baseline de regressão aprovada.

Executar novamente: `pnpm test:rq014` usa a fixture sintética e grava evidência própria deste RQ, sem sobrescrever relatórios históricos.

Aplicação em 2026-10-31: as duas migrations foram aplicadas somente à base LOCAL, sem reset. Fingerprints das contas, metadados de fichas e Vault permaneceram idênticos. A comparação declarativa terminou com “No schema changes found”; apenas as quebras de linha do corpo de save_character precisaram de normalização. Não houve operação remota.

## Arquivos alterados

Todos os caminhos abaixo são relativos à raiz do repositório.

Frontend, dentro de `apps/web/src/features/systems/individualidades/sheet/`:

- `TechniqueDialog.tsx`, `TechniqueDialog.module.css`: editor compacto, seletor, configurações e resumo.
- `modificationIntents.ts`: nomes e agrupamentos de UX, sem regras novas.
- `ModificationHint.tsx`, `ModificationHint.module.css`: card informativo acessível, posicionado dentro dos limites da tela.
- `CustomContentForm.tsx`, `contentCatalog.ts`: formulário e consulta compartilhados com o catálogo existente.
- `CatalogDialog.tsx`: reutilização do formulário e consulta compartilhados.
- `RecordDialog.tsx`: retirada do assistente antigo; campos existentes reutilizados.
- `EditableSheet.tsx`: integração do editor e leitura dos valores afetados.
- `TechniqueDialog.test.tsx`: testes de interação e preservação do rascunho.

Domínio e contratos:

- `packages/domain/src/systems/individualidades/techniques.ts`, `index.ts`.
- `packages/contracts/src/systems/individualidades/technique-construction.ts`, `editable-sheet.ts`, `catalog.ts`, `index.ts`.

`packages/database-types/src/database.types.ts` foi regenerado pela CLI após a aplicação local; o resultado não apresentou diferença em relação aos tipos anteriores, pois não houve nova API pública tipada.

Banco:

- `supabase/schemas/sheet_editing.sql`, `content_catalogs.sql`.
- `supabase/migrations/20261031010233_technique_modifications.sql`.
- `supabase/migrations/20261031011704_technique_official_references.sql`.
- `supabase/tests/technique_modifications.test.sql`, `content_catalogs.test.sql`, `ability_formatting.test.sql`.

Testes e comandos:

- `scripts/technique-modifications.test.mjs`, `technique-modifications-integration.mjs`.
- `scripts/test-rq014-techniques-local.mjs`, `test-rq005-sheets-local.mjs`, `catalog-integration.mjs`.
- `tests/e2e/technique-modifications.spec.ts`, `sheet-catalogs.spec.ts`.
- `playwright.config.ts`, `playwright.rq005.config.ts`, `package.json`.

Documentação:

- `docs/rq/RQ-014-technique-modifications.md`, `docs/rq/README.md`.
- `docs/BUSINESS_RULES.md`, `CALCULATIONS.md`, `DATA_MODEL.md`, `OPEN_DECISIONS.md`, `PENPOT_NOTES.md`.
- `docs/sources/rq014-modification-catalog.json`, `rq014-technique-modifications-validation.json`.
- Este relatório.

As páginas existentes do Penpot foram apenas consultadas; não foram alteradas nesta implementação.
