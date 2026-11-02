# RQ-014 — Técnicas e Modificações, MD-01

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW (LOCAL). Branch: rq/014-technique-modifications.

Pedido explícito: implementar MD-01 preservando os demais fluxos. Penpot: arquivo db879e1e-2a0e-810a-8008-d4337802dd47, página d1632c30-3377-80de-8008-df1318e19413, estados 01–08/02b, comentários PENPOT-253–261. Substitui o assistente de PENPOT-082/097/108/112/118/150 neste recorte. ADR-018 e SPEC-010/011/017 continuam aplicáveis.

## Critérios

- Criação compacta com rascunho único entre editor, seletor, detalhes, configuração e personalizada. Cancelar não grava a Técnica; falha conserva dados e retry existente.
- Reutilizar as 24 referências preservadas, conferidas no PDF atual §4.9 pp.57–59. Intenções são agrupamentos de UX, sem novos efeitos. Busca por nome simples/original/efeito; detalhes recolhidos e campos contextuais.
- Compartilhar catálogo/RPC/criação privada existentes; classe define 1/2/3 Espaços, sem custo livre. Snapshot na Técnica não expõe a biblioteca privada. Nenhuma nova permissão.
- Construção tipada e limitada pertence à Técnica do módulo. Registros antigos e construction_review preservados, sem inferir Modificações pela prosa.
- Total = Grau + extras registrados com origem; usados = custos finais; livres = total − usados. Desconto exige escolha explícita da Qualidade, justificativa e limite do livro. Nenhum débito automático de PT/PI.
- Alcance ampliado dobra uma vez o alcance original já avaliável por número em metros ou pelo avaliador existente; não altera área. Remover restaura a leitura anterior. Não interpretar Pessoal/Toque ou prosa como distância.
- Ataque/CD reutilizam a leitura da Individualidade; Precisão afeta apenas a saída escolhida. Não criar cálculo de potência/dano/intensidade nem distâncias novas por Arquétipo.
- Onde não existe cálculo, conservar parâmetros editáveis e indicar a pendência. Não criar bônus livres ou interpretar descrições como efeitos executáveis.

## Verificação e limites

Contratos/domínio/UI e fixture isolada: persistência/reload/revisão, orçamento, alcance reversível, área preservada, detalhes sem seleção, busca/retorno, personalizada/cancelamento/retry e negativas de acesso. Checks gerais e conferência visual sem baseline inferida.

O levantamento inicial encontrou formulário manual de Técnica e catálogo documental; Espaços e o tipo modification ainda não estavam conectados ao produto. Este RQ conecta-os ao mesmo catálogo e formulário privado, sem biblioteca paralela. DECISION-064 registra os cálculos ausentes. Sem reset da base de uso ou operações remotas.

## Entrega local — 2026-10-31

Critérios implementados e conferidos contra MD-01. `pnpm check` aprovado (52 testes web, 72 Node, documentação/fronteiras/lint/tipos/build); runtime Edge validado isoladamente. Fixture: 188 assertions pgTAP, 14 jornadas Chromium e provas Data API de persistência/retry/privacidade/referências oficiais aprovadas; advisors sem findings warn/error. [Evidência](../sources/rq014-technique-modifications-validation.json).

As duas migrations foram aplicadas somente LOCAL, sem reset. Fingerprints de contas, metadados de fichas e Vault permaneceram iguais. A comparação declarativa terminou com “No schema changes found”. Quebras de linha foram normalizadas no corpo de save_character; não houve alteração mecânica nessa correção.

Arquivos, comportamento e cálculos ainda manuais: [relatório de implementação](../systems/individualidades/MD01_IMPLEMENTATION.md). Não houve commit, publicação ou alteração das páginas do Penpot.

Complemento solicitado em 2026-10-31: card informativo ao passar o mouse ou focar pelo teclado nas intenções, opções e escolhas. Mostra descrição, custo e referência; não seleciona nem altera Espaços. Escape fecha apenas o card. Verificados 53 testes web, tipos/lint e preview Chromium de hover/foco/Escape e limites de tela em 1440×960 e 1024×768. Sem mudança no banco ou nas regras.

Correção de descoberta do catálogo: todos os 11 grupos de intenção ficam visíveis, sem esconder seis deles em “Outras intenções”. “Lista completa” mostra cada referência pelo nome original; contador distingue livro/personalizados. Uma referência oficial sem grupo também permanece acessível. As 24 referências do livro foram reconferidas em §4.9 pp.57–59; nenhuma semente ou regra nova foi necessária.

Validação do complemento: 55 testes web e sete testes Node específicos aprovados; preview Chromium conferiu a presença das 24 opções, nomes originais, hover/foco/Escape e limites em dois viewports. Nenhuma mudança em schema, biblioteca privada ou cálculo.

Complemento G0: pedido explícito de adicionar “G0 — Manifestação Instintiva”, conforme livro atual §4.6–4.7 p.53. Opção disponível no mesmo seletor, com 0 PT/sem Espaços-base; mantém consumo de PI e demais parâmetros manuais. Não financia uma construção de Modificações. Trocar G1–G5 para G0 preserva escolhas no rascunho até remoção explícita ou retorno ao Grau anterior. Salva `construction: null`, já aceito pela operação existente; schema/API/permissões não mudaram. Não impõe nova contagem por personagem nem calcula PT. Dez testes do editor e oito testes Node específicos aprovados.
