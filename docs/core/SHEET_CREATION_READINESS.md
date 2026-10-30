# Prontidão — criação de Sheet por Template

Scope: CROSS-CUTTING. Status: decisões arquiteturais aprovadas; preparar RQ de implementação em branch própria após isolar o worktree atual. Nenhuma funcionalidade foi implementada. Referências: ADR-018, CORE-SHEET, CORE-TEMPLATE, SPEC-005/006/008/011/015/016/017 e DATA_MODEL.

## Recorte candidato

Permitir que uma pessoa autenticada e autorizada consulte um Template oficial disponível, escolha uma versão e crie uma Sheet desse sistema. A criação preserva a proveniência `system_id`, `template_id` e `template_version` e atribui ao solicitante o Owner inicial conforme CHAR-006.

Fluxo conceitual:

```text
Templates disponíveis
  → selecionar sistema e TemplateVersion
  → servidor valida elegibilidade e consistência de sistema
  → cria Sheet e Owner inicial atomicamente
  → abre a Sheet pelo módulo correspondente
```

A elegibilidade deve ser revalidada no servidor no momento da criação; a seleção enviada pelo browser não é autoridade. A composição futura resolve a UI pelo `system_id`; o Core não interpreta payload nem regras de Individualidades.

## Exclusões do primeiro recorte

- Edição dos campos e mecânicas da ficha.
- Publicação, edição ou retirada de Templates pelo Admin; o recorte consumiria um Template oficial já publicado e aprovado.
- Adicionar/remover membros, alterar Owners depois da criação ou compartilhar por link.
- Histórico, restauração, lixeira, autosave, offline e migração entre versões.
- Criação administrativa em nome de terceiro.
- Builder visual, payload livre ou segundo módulo de RPG.

Isso deixa DECISION-001/002/003, 004/005 e 006 fora do RQ candidato, desde que as operações excluídas permaneçam indisponíveis.

## Regras já fechadas para o fluxo

- Toda Sheet nasce de Template; duplicação direta de Sheet comum não é permitida (TEMPLATE-001).
- A origem pertence ao mesmo sistema e a proveniência selecionada é preservada (TEMPLATE-002; ADR-018).
- Nova publicação não muda uma Sheet já criada silenciosamente (TEMPLATE-003).
- O fluxo inicial exige Template oficial publicado por System Admin persistido; publicação é imutável, retirada impede novas criações e não altera Sheets existentes (TEMPLATE-004 / DECISION-022).
- Criação normal atribui o Owner ao usuário solicitante; Admin não ganha membership implicitamente (CHAR-004/006).
- A autorização é do Core e continua independente do sistema; dados RPG são validados pelo módulo escolhido de forma confiável.

## Gates antes de criar o RQ de implementação

| Gate | Estado | Trabalho necessário |
| --- | --- | --- |
| DECISION-024 — aprovação visual | Resolvida para o material atual | Usuário aprovou os designs visuais existentes do Core App Shell e das fichas de Individualidades, nos viewports propostos. Conteúdo demonstrativo não vira default; comentários de comportamento permanecem fontes de regra. |
| DECISION-036 — versão exata do Template | Resolvida conceitualmente | Sheet referencia TemplateVersion publicada, imutável e retida enquanto houver vínculos. Snapshot adicional somente para artefato necessário fora da versão imutável. Forma física fica para o RQ de dados. |
| DECISION-057 — dados por RPG | Resolvida arquiteturalmente | Estratégia híbrida por agregados tipados do módulo, com dados relacionais quando integridade/consulta/ciclo de vida/autorização exigirem e payload estrito/versionado apenas quando justificado. Sem JSON irrestrito. |
| DECISION-061 — nomes | Resolvida para Individualidades | O nome inicial da Sheet também inicializa o nome do personagem; depois da criação, ambos são independentes e o módulo realiza a inicialização específica. |
| Preparação do RQ | Autorizada | Fechar o subconjunto de SPEC-005/006/008/011/015/016/017, matriz de casos negativos, dicionário mínimo e critérios técnicos. Numerar o RQ em branch própria; não misturar com o worktree sujo de RQ-003. |

DECISION-058 só bloqueia compatibilidade entre versões do módulo/ruleset se o recorte passar a interpretar dados antigos; não introduzir essa migração no primeiro fluxo. A estratégia física de TemplateVersion e dos dados RPG não deve ser misturada: são decisões relacionadas, mas distintas.

## Comparação preliminar para DECISION-036/057

O primeiro fluxo exige ao menos: listar Templates/versões elegíveis; consultar acesso por membership; gravar a proveniência selecionada e o Owner inicial; carregar o estado inicial do módulo. As consultas de catálogo/autorização/proveniência pertencem ao Core e favorecem relações explícitas. A forma do estado inicial e de futuras edições pertence a Individualidades.

| Opção | Integridade e consulta | Custo de validação/RLS/evolução | Avaliação para o primeiro módulo |
| --- | --- | --- | --- |
| Dados RPG em tabelas relacionais por agregado | Relações, filtros e constraints explícitos | Mais objetos, joins e policies; cada mutação da Sheet/revisão precisa continuar transacional | Boa para registros que têm relações próprias, ciclo de vida ou consulta independente; não implica uma tabela por campo ou formulário. |
| Todo estado RPG em um único JSONB | Carrega e grava o agregado com simplicidade | Consultas/constraints por campo ficam específicas; validação de banco/app e concorrência precisam ser demonstradas; maior risco de documento opaco | Não recomendado como atalho universal. Só seria aceitável com schema estrito/versionado e prova de consultas/RLS. |
| Híbrido por necessidade do domínio | Core e relações consultáveis estruturados; módulo define agregados próprios | Exige uma fonte única por valor e fronteira clara do que vira relação ou payload | Candidato mais promissor para avaliar: manter Sheet, membership, TemplateVersion e revisão no Core relacional; modelar dados do módulo por agregados tipados, usando JSON somente para subestruturas cujo acesso/consulta justifique. Ainda não aprovado. |

DECISION-057 foi aprovada em 2026-10-27: usar estratégia híbrida guiada por agregados tipados. O mapa de Individualidades indica possíveis agregados, mas não os obriga a entrar no primeiro RQ. Consultas, frequência de mutação, limites de revisão e regras de acesso de cada agregado ainda precisam ser extraídos do subconjunto aprovado e justificados no RQ; não há tabelas/campos físicos aprovados.

DECISION-036 foi aprovada em 2026-10-27: a Sheet preserva referência a TemplateVersion imutável, retida enquanto houver vínculos. Se um artefato indispensável ficar fora da versão, o RQ deverá justificar um snapshot adicional. A política não define chave física, foreign key nem mecanismo de backup.

Consequência prática: não criar Sheet apenas com metadados e chamar isso de ficha utilizável, nem escolher payload físico para avançar. O RQ inicial deve incluir estado inicial coerente com o TemplateVersion e o renderer do sistema, depois que a estrutura mínima e suas validações estiverem fechadas.

## Inspeção Penpot — 2026-10-27

Páginas identificadas: `CORE PLATFORM / APP SHELL` e `04 — Experiments` (sistema Individualidades). Comentários foram consultados antes da inspeção visual dos frames. Nenhum elemento foi editado, movido ou excluído.

### Core: catálogo e criação

| Frame | Estado / tamanho | Comentários e observação |
| --- | --- | --- |
| `30 / Drive / Nova ficha / APPROVED · visual desktop 1440×960` — `ef0556d9-3493-80a9-8008-d9dd92a63566` | APPROVED visual, 1440×960 | Sem threads anteriores. Mostra escolha de sistema, Template, versão e campo “Nome da ficha”, com ações Criar/Cancelar. “Akira Ren” permanece dado demonstrativo, não default de produção. |
| `31 / Drive / Templates / APPROVED · visual desktop 1440×960` — `ef0556d9-3493-80a9-8008-d9dd966e4a72` | APPROVED visual, 1440×960 | Sem threads anteriores. Mostra sistema, Template atual, versão 1.0 e versões anteriores. A nota coincide com TEMPLATE-003; DECISION-036 define retenção conceitual da versão imutável. |
| `54 / Admin / Templates e versões / REVIEW` — `ef0556d9-3493-80a9-8008-d9df534e639c` | REVIEW, 1440×960 | Sem thread própria; administração de template não entra no primeiro RQ candidato, que apenas consome uma versão oficial publicada. |

No frame 30, “Ficha de personagem” é a descrição do Template apresentado para Individualidades; não deve virar tipo global do Core. O campo “Nome da ficha” é uma propriedade de apresentação genérica. Se o módulo também inicializa o nome do personagem, a relação entre os dois nomes ainda precisa de regra explícita; o Core não deve interpretar o valor como personagem.

### Core: integração com Individualidades

`40 / Editor / Individualidades · integração / REVIEW` — `ef0556d9-3493-80a9-8008-d9de7eaebfd7`, 1600×1000, possui PENPOT-185, aberto. O usuário aprovou o visual no escopo amplo em 2026-10-27. O comentário classifica a integração como demonstração: exports da fonte são previews não editáveis; o recorte oculta somente a navegação superior legada para exibir as abas inferiores; os originais permanecem intactos; nenhuma mecânica ou campo foi redesenhado. As cinco abas confirmadas são Ficha Geral, Individualidade, Talentos e Habilidades, Técnicas e Evolução/Equipamento. Aprovação visual não transforma preview em implementação editável.

PENPOT-184, no frame `20 / Drive / Início / REVIEW`, registra comportamento e placeholder: lista/grid identificam sistema e proprietários; favoritos são atalhos pessoais; busca considera somente recursos autorizados; Outro RPG/veículo é fixture visual; criação usa Template e Sheet comum não tem Duplicar. Não trata do formulário de criação em detalhe.

### Originais de Individualidades

Os frames de origem permanecem na página `04 — Experiments`: `RQ-045 / Sheet / Ficha geral / Review` (`1078c1b9-eb75-8020-8008-d56a0759c8bb`, 1280×1920, 43 threads) e `RQ-045 / Sheet / Individualidade / Review` (`1078c1b9-eb75-8020-8008-d56a0c158e46`, 1280×2000, 21 threads). O usuário aprovou os designs visuais existentes em 2026-10-27; seus comentários continuam sendo a fonte de comportamento. As threads foram lidas. As relevantes ao primeiro estado da Sheet indicam que as cinco abas pertencem ao mesmo personagem; nome e campanha são editáveis e compartilhados; Objetivo e a antiga seção Identidade não devem ser recriados; especialização e Estilo são referências compartilhadas entre abas. Fórmulas, campos e controles da ficha permanecem `SYSTEM/INDIVIDUALIDADES`, não Core. Valores como Akira são exemplos segundo PENPOT-001 e PENPOT-043.

### Classificação, aprovação visual e lacunas

- **Comportamento/regra:** criação parte de Template; proveniência permanece; cinco abas compartilham o mesmo personagem; nome/campanha pertencem ao módulo Individualidades e são compartilhados entre suas abas.
- **Placeholder:** valores de exemplo (Akira Ren, sistema/Template de demonstração, versões mostradas) não são defaults de produção sem especificação.
- **Estado:** em 2026-10-27, após aprovação inicial de 30/31, o usuário aprovou os designs visuais existentes apresentados para Core App Shell e fichas de Individualidades, incluindo a estratégia de viewports proposta. Nenhum conteúdo demonstrativo passa a ser default. O frame 40 continua preview não editável conforme PENPOT-185. Comentários PENPOT-184/185 continuam preservados como fontes de comportamento e não foram resolvidos pela aprovação visual.
- **DECISION-061:** resolvida em 2026-10-27: Individualidades inicializa o nome do personagem a partir do nome informado à Sheet; após criação, os campos são independentes. Sistemas futuros definem a inicialização para seus próprios tipos.

## Esboço de casos de aceite

- Usuário autorizado consegue consultar somente Templates oficiais elegíveis.
- Usuário escolhe uma versão exata; o servidor recusa Template retirado, inexistente ou pertencente a sistema diferente.
- Criação preserva sistema, Template e versão confirmados, sem aceitar substituição de IDs pelo browser.
- A Sheet recebe o solicitante como Owner inicial e não adiciona Admin como membro.
- Falha durante criação não deixa Sheet sem Owner nem vínculo parcial.
- Abrir a Sheet seleciona a composição do sistema correspondente; não há fallback para Individualidades.
- Usuário sem acesso, conta desabilitada ou versão inelegível não cria nem descobre a Sheet/Template além do comportamento público aprovado.

Estes casos são candidatos, não critérios de RQ aprovados. Escopo de exposição da listagem e visibilidade do catálogo ainda deve ser reconciliado com SPEC-006/008.

## Próximo passo

Preparar o RQ de implementação do fluxo vertical de criação a partir de Template oficial. Deve fechar o subconjunto de SPEC-005/006/008/011/015/016/017, dicionário mínimo do estado inicial de Individualidades, validação do módulo, idempotência, transação Sheet+Owner+estado inicial e casos negativos. DECISION-036/057/061 fornecem direção arquitetural, sem escolher esquema físico ou autorizar SQL. Manter fora do RQ os ciclos de edição, compartilhamento, autosave, histórico, migração e gestão de conteúdo, salvo dependência mínima explicitamente justificada.
