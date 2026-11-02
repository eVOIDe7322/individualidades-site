# MD-02 — Editor de Técnicas

Scope: SYSTEM/INDIVIDUALIDADES. Execução em `rq/015-technique-editor`; [RQ-015](../../rq/RQ-015-technique-editor.md). O trabalho local de MD-01/RQ-014 foi preservado na mesma árvore. Não houve commit, push ou alteração no Penpot nesta implementação.

## Comportamento

Um único editor reúne Identificação, Funcionamento, Modificar Técnica e Resumo. Arquétipo é um seletor evidente com os 13 modelos do livro e aplicação personalizada; atributo é escolhido explicitamente. Seleção/configuração de Modificações e criação privada usam a mesma superfície e os fluxos existentes. O resumo acompanha as escolhas, com Intensidades e seis indicadores de Espaços. Mesa, regras completas e cálculos ficam recolhidos. O layout usa uma rolagem de conteúdo; abaixo de 900 px o resumo é recolhível no topo.

Trocar Arquétipo mantém dados comuns e sinaliza escolhas incompatíveis. Alternar modelos na mesma edição conserva os rascunhos específicos. Alterações em alcance não aumentam área. Ataque/CD vêm do cálculo já usado na Individualidade. Grau não multiplica efeito/PI. Consequência Extrema é independente do encerramento de um efeito sustentado. Criação não debita recursos nem PT.

Registros anteriores permanecem manuais até adoção explícita das referências; não há backfill ou inferência por nome/descrição. Configuração omitida por cliente anterior é preservada no servidor. Snapshot privado, referência oficial, revisão, retry e autorização são os mecanismos existentes.

## Regras e limites

- CALC-126–128 e IND-TECH-002 documentam as referências, ordem das operações e proveniência do livro online. O usuário reafirmou piso universal **somente no resultado final**, inclusive distâncias e RD de Reforço.
- Um valor sem escolha/dado suficiente aparece como Pendente. Aplicações particulares podem registrar resultados manuais com origem; não há parser de prosa, bônus livre ou executor de combate.
- O inventário ainda não contém dano normal de ataque estruturado. É possível vincular um item da própria ficha, mas a expressão de dano normal da arma/golpe exige registro manual. Não foi criada outra lógica de Ataque/CD.
- PI adicional com Eficiência permanece manual, conforme DECISION-065. Relação de Qualidade, impacto real de Limitação, propriedades particulares da Base, condições e bônus externos dependem de registro/conferência; não são deduzidos da descrição.
- Reação Repetível, pagamentos de manutenção, rolagens e aplicação de dano/condições não iniciam contadores ou débitos de sessão neste editor. PT permanece sob controle manual.

## Arquivos da MD-02

| Área | Arquivos principais |
| --- | --- |
| Domínio | `packages/domain/src/systems/individualidades/technique-archetypes.ts`, `technique-calculations.ts`, `index.ts` |
| Contratos | `packages/contracts/src/systems/individualidades/technique-configuration.ts`, `technique-construction.ts`, `editable-sheet.ts`, `index.ts` |
| Interface | `apps/web/src/features/systems/individualidades/sheet/TechniqueDialog.tsx`, `TechniqueEditorFields.tsx`, `TechniqueSummary.tsx`, `techniqueEditorState.ts`, `TechniqueDialog.module.css`, `EditableSheet.tsx` |
| Persistência | `supabase/schemas/sheet_editing.sql`, `supabase/migrations/20261031180952_technique_editor.sql`, `20261031234916_technique_extreme_consequence.sql` |
| Verificação | `TechniqueDialog.test.tsx`, `scripts/technique-editor.test.mjs`, `scripts/technique-editor-integration.mjs`, `supabase/tests/technique_editor.test.sql`, `tests/e2e/technique-editor.spec.ts` |
| Suíte existente adaptada | `tests/e2e/technique-modifications.spec.ts`, `sheet-catalogs.spec.ts`, `scripts/test-rq005-sheets-local.mjs`, `scripts/test-rq015-techniques-local.mjs`, `playwright*.config.ts`, `package.json` |
| Documentação | RQ-015, índice de RQs, BUSINESS_RULES, CALCULATIONS, OPEN_DECISIONS, DATA_MODEL, PENPOT_NOTES, SOURCES e este relatório |

Os demais arquivos locais de catálogo e componentes da MD-01 são a dependência anterior, sem uma segunda implementação de biblioteca/modificação. Tipos de banco são regenerados pela fixture, nunca editados manualmente.

## Evidência

Validação final concluída: `pnpm check` passou (docs, fronteiras AST, lint, tipos, 63 testes web, 84 testes Node, build e scan de secrets). A fixture completa passou com 206 pgTAP e 15 jornadas Chromium, incluindo casos negativos de autorização, referência de inventário de outra ficha, retry/revisão, troca de Arquétipo, configuração e recarga. Advisors de segurança sem achados; tipos regenerados e convergência declarativa sem diferenças. As duas migrations foram aplicadas LOCAL sem reset, com usuários/fichas/Técnicas/conteúdo/Vault preservados. [Suíte](../../sources/rq015-technique-editor-validation.json), [aplicação local](../../sources/rq015-local-application.json), [fechamento](../../sources/rq015-delivery.json).

Edge Functions e produção: N/A para execução nova; não foram alteradas funções Edge, contratos públicos de autenticação ou destinos remotos. O build conserva o aviso de chunk principal acima de 500 kB; o scan de secrets passou. As imagens de conferência ficam em `tmp/rq015-ui` (1440×960, 1280×800, 1024×768 e 768×1024); representam conferência de implementação, sem promover uma baseline visual nova. Livro com revisão preservada em [rq015-technique-book.json](../../sources/rq015-technique-book.json). Produção não é alvo desta execução.
