# Prontidão — criação de Sheet por Template

Scope: CROSS-CUTTING. Status: RQ-005 IN PROGRESS em 2026-10-28; domínio/contratos implementados; matriz, estado inicial e protocolo fechados em [SHEET_CREATION_CONTRACT](SHEET_CREATION_CONTRACT.md). A criação persistida e a UI de Sheet ainda não foram implementadas. Referências: ADR-018, CORE-SHEET, CORE-TEMPLATE, SPEC-005/006/008/011/015/016/017 e DATA_MODEL.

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
- O fluxo inicial exige Template oficial publicado pelo autor designado e concessão explícita ao usuário; publicação é imutável, retirada impede novas criações e não altera Sheets existentes (TEMPLATE-004 / DECISION-062 / DECISION-036).
- Criação normal atribui o Owner ao usuário solicitante; Admin não ganha membership implicitamente (CHAR-004/006).
- A autorização é do Core e continua independente do sistema; dados RPG são validados pelo módulo escolhido de forma confiável.

## Gates antes de criar o RQ de implementação

| Gate | Estado | Trabalho necessário |
| --- | --- | --- |
| DECISION-024 — aprovação visual | Resolvida para o material atual | Usuário aprovou os designs visuais existentes do Core App Shell e das fichas de Individualidades, nos viewports propostos. Conteúdo demonstrativo não vira default; comentários de comportamento permanecem fontes de regra. |
| DECISION-036 — versão exata do Template | Resolvida conceitualmente | Sheet referencia TemplateVersion publicada, imutável e retida enquanto houver vínculos. Snapshot adicional somente para artefato necessário fora da versão imutável. Forma física fica para o RQ de dados. |
| DECISION-057 — dados por RPG | Resolvida arquiteturalmente | Estratégia híbrida por agregados tipados do módulo, com dados relacionais quando integridade/consulta/ciclo de vida/autorização exigirem e payload estrito/versionado apenas quando justificado. Sem JSON irrestrito. |
| DECISION-061 — nomes | Resolvida para Individualidades | O nome inicial da Sheet também inicializa o nome do personagem; depois da criação, ambos são independentes e o módulo realiza a inicialização específica. |
| RQ-005 | IN PROGRESS | Gates semânticos fechados no contrato do recorte; domínio/contratos entregues. Próxima etapa: persistência/RLS/operação e depois UI. |

DECISION-058 só bloqueia compatibilidade entre versões do módulo/ruleset se o recorte passar a interpretar dados antigos; não introduzir essa migração no primeiro fluxo. A estratégia física de TemplateVersion e dos dados RPG não deve ser misturada: são decisões relacionadas, mas distintas.

## Comparação preliminar para DECISION-036/057

O primeiro fluxo exige ao menos: listar Templates/versões elegíveis; consultar acesso por membership; gravar a proveniência selecionada e o Owner inicial; carregar o estado inicial do módulo. As consultas de catálogo/autorização/proveniência pertencem ao Core e favorecem relações explícitas. A forma do estado inicial e de futuras edições pertence a Individualidades.

| Opção | Integridade e consulta | Custo de validação/RLS/evolução | Avaliação para o primeiro módulo |
| --- | --- | --- | --- |
| Dados RPG em tabelas relacionais por agregado | Relações, filtros e constraints explícitos | Mais objetos, joins e policies; cada mutação da Sheet/revisão precisa continuar transacional | Boa para registros que têm relações próprias, ciclo de vida ou consulta independente; não implica uma tabela por campo ou formulário. |
| Todo estado RPG em um único JSONB | Carrega e grava o agregado com simplicidade | Consultas/constraints por campo ficam específicas; validação de banco/app e concorrência precisam ser demonstradas; maior risco de documento opaco | Não recomendado como atalho universal. Só seria aceitável com schema estrito/versionado e prova de consultas/RLS. |
| Híbrido por necessidade do domínio | Core e relações consultáveis estruturados; módulo define agregados próprios | Exige uma fonte única por valor e fronteira clara do que vira relação ou payload | Direção aprovada em DECISION-057: metadados Core e relações consultáveis estruturados; dados do módulo em agregados tipados, com payload estrito/versionado somente para subestruturas justificadas. O RQ ainda deve fechar quais agregados entram no primeiro fluxo e seu dicionário mínimo. |

DECISION-057 foi aprovada em 2026-10-27: usar estratégia híbrida guiada por agregados tipados. O mapa de Individualidades indica possíveis agregados, mas não os obriga a entrar no primeiro RQ. Consultas, frequência de mutação, limites de revisão e regras de acesso de cada agregado ainda precisam ser extraídos do subconjunto aprovado e justificados no RQ; não há tabelas/campos físicos aprovados.

DECISION-036 foi aprovada em 2026-10-27: a Sheet preserva referência a TemplateVersion imutável, retida enquanto houver vínculos. Se um artefato indispensável ficar fora da versão, o RQ deverá justificar um snapshot adicional. A política não define chave física, foreign key nem mecanismo de backup.

Consequência prática: não criar Sheet apenas com metadados e chamar isso de ficha utilizável, nem escolher payload físico para avançar. O RQ inicial deve incluir estado inicial coerente com o TemplateVersion e o renderer do sistema, depois que a estrutura mínima e suas validações estiverem fechadas.

## Inspeção Penpot — 2026-10-27

Páginas identificadas: `CORE PLATFORM / APP SHELL` e `04 — Experiments` (sistema Individualidades). Comentários foram consultados antes da inspeção visual dos frames. Em 2026-10-27, somente nomes de estado foram atualizados e comentários de aprovação adicionados; conteúdo e geometria dos designs não foram redesenhados, movidos ou excluídos.

### Core: catálogo e criação

| Frame | Estado / tamanho | Comentários e observação |
| --- | --- | --- |
| `30 / Drive / Nova ficha / APPROVED · visual desktop 1440×960` — `ef0556d9-3493-80a9-8008-d9dd92a63566` | APPROVED visual, 1440×960; PENPOT-196 | Thread com aprovação visual inicial e complemento posterior. Mostra sistema, Template, versão e campo “Nome da ficha”; “Akira Ren” continua demonstrativo, não default. |
| `31 / Drive / Templates / APPROVED · visual desktop 1440×960` — `ef0556d9-3493-80a9-8008-d9dd966e4a72` | APPROVED visual, 1440×960; PENPOT-197 | Thread com aprovação visual inicial e complemento posterior. Mostra sistema, Template atual, versão 1.0 e versões anteriores. A nota coincide com TEMPLATE-003; DECISION-036 define retenção conceitual da versão imutável. |
| `54 / Admin / Templates e versões / APPROVED · visual 1440×960` — `ef0556d9-3493-80a9-8008-d9df534e639c` | APPROVED visual, 1440×960; PENPOT-199 | Original preservado como evidência histórica do desenho anterior; a aprovação visual não inclui a governança de autoria decidida depois. |
| `55 / Templates / Autoria e acesso / REVIEW · desktop 1440×960` — planejado | REVIEW; cópia ainda não criada | A cópia deve mostrar autor do Template, concessão individual e criação de versão exclusiva do autor; preservar o original aprovado. |
| `56 / Templates / Gerenciar acesso / REVIEW · modal 600×560` — planejado | REVIEW; modal ainda não criado | Concessões por pessoa e Template; nomes/e-mails demonstrativos devem ser fictícios. |

Em 2026-10-27, foram criadas cópias REVIEW dos designs de Individualidades para completar affordances de edição, preservando originais e comentários. Frame `RQ-045 / Sheet / Ficha geral / REVIEW · affordances editáveis 1280×1920` (`a7fff720-3585-80bf-8008-db3bc4ef0ef6`) adiciona lápis a Nome da ficha, Campanha e Nível conforme PENPOT-002/003. Frame `RQ-034 / Sheet / Evolução e equipamento / REVIEW · affordances editáveis 1280×1664` (`a7fff720-3585-80bf-8008-db3bc675166f`) marca Item como seleção e Quantidade, Peso, Estado e Observação como entradas manuais nas linhas preenchidas. Linhas vazias continuam sem controles e peso não recebe cálculo automático. Comentários PENPOT-202/203 registram a interpretação; as cópias não estão aprovadas e não alteram mecânicas.

No frame 30, “Ficha de personagem” é a descrição do Template apresentado para Individualidades; não deve virar tipo global do Core. O campo “Nome da ficha” é uma propriedade de apresentação genérica. Se o módulo também inicializa o nome do personagem, a relação entre os dois nomes ainda precisa de regra explícita; o Core não deve interpretar o valor como personagem.

### Core: integração com Individualidades

`40 / Editor / Individualidades · integração / APPROVED · visual preview 1600×1000` — `ef0556d9-3493-80a9-8008-d9de7eaebfd7`, comentário de aprovação 198 e PENPOT-185 aberto. O comentário original classifica a integração como demonstração: exports da fonte são previews não editáveis; o recorte oculta somente a navegação superior legada para exibir as abas inferiores; os originais permanecem intactos; nenhuma mecânica ou campo foi redesenhado. As cinco abas confirmadas são Ficha Geral, Individualidade, Talentos e Habilidades, Técnicas e Evolução/Equipamento. Aprovação visual não transforma preview em implementação editável.

PENPOT-184, no frame `20 / Drive / Início / REVIEW`, registra comportamento e placeholder: lista/grid identificam sistema e proprietários; favoritos são atalhos pessoais; busca considera somente recursos autorizados; Outro RPG/veículo é fixture visual; criação usa Template e Sheet comum não tem Duplicar. Não trata do formulário de criação em detalhe.

### Originais de Individualidades

Os frames de origem permanecem na página `04 — Experiments`: `RQ-045 / Sheet / Ficha geral / APPROVED · visual 1280×1920` (`1078c1b9-eb75-8020-8008-d56a0759c8bb`, 43 threads originais + aprovação 200) e `RQ-045 / Sheet / Individualidade / APPROVED · visual 1280×2000` (`1078c1b9-eb75-8020-8008-d56a0c158e46`, 21 threads originais + aprovação 201). O usuário aprovou os designs visuais existentes em 2026-10-27; comentários originais continuam fontes de comportamento. As threads foram lidas. As relevantes ao primeiro estado da Sheet indicam que as cinco abas pertencem ao mesmo personagem; nome e campanha são editáveis e compartilhados; Objetivo e a antiga seção Identidade não devem ser recriados; especialização e Estilo são referências compartilhadas entre abas. Fórmulas, campos e controles da ficha permanecem `SYSTEM/INDIVIDUALIDADES`, não Core. Valores como Akira são exemplos segundo PENPOT-001 e PENPOT-043.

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

Estes casos preliminares foram especializados pelos critérios do RQ-005 e pela matriz no contrato de criação. O texto de inspeção anterior permanece evidência datada.

## Próximo passo

Executar a etapa de persistência do RQ-005: schema/RLS/transação de Sheet + Owner + estado inicial + comando concluído; provar revogação, isolamento e idempotência. Depois ligar catálogo/criação e renderer inicial à UI aprovada. Edição, compartilhamento, autosave, histórico e migração continuam fora do recorte.

## Fechamento de 2026-10-28

DECISION-063 confirma ficha vazia com valores iniciais do livro atual. A fonte nova de 122 páginas foi preservada separadamente; mapeamentos antigos ficam históricos. O contrato do recorte fecha os gates de catálogo, dados iniciais, compatibilidade, transação e idempotência. Transferência de autoria não afeta o consumo e fica fora do RQ.

Domínio/contratos e CALC-122 foram implementados na branch rq/005-create-sheet-from-template. Base RQ-003 incorporada por snapshot de arquivos com hashes, sem alterar a origem. Próxima etapa autorizada: schema/RLS/RPC e UI conforme o contrato fechado; não existe bloqueio por aprovação visual desse material.

## Implementação integrada do RQ-005

O banco, as RPCs e a UI de criação/leitura foram implementados e testados em fixture isolada. Ver [entrega e limites](../rq/RQ-005-create-sheet-from-template.md#entrega-integrada--2026-10-28). Os próximos passos descritos acima são registros históricos da preparação; edição, autosave e histórico continuam fora deste recorte.
