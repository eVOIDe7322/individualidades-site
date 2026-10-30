# RQ-007 — Seletores de conteúdo e biblioteca privada

Scope: CROSS-CUTTING. Status: REVIEW. Branch: rq/007-content-catalogs.

Pedido explícito posterior ao RQ-006: substituir inclusão manual pelos seletores do Penpot e conteúdo do livro. Fonte visual/comportamental: [inspeção preservada](../sources/rq007-penpot-catalogs-2026-10-28.json), comentários 85, 87, 89, 92, 94, 96, 98, 104, 107, 109, 110, 115–117, 121–123, 155–160, 163, 203 e 245–248. Livro atual: edição 2026-10-28, SHA256 1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57. ADR-018 e SPEC-009/010 governam fronteiras.

## Critérios

- Seletor com busca nome/descrição, origem, lista e prévia; pré-seleção não altera ficha. Confirmação explícita adiciona a instância.
- Criar personalizado persiste somente na biblioteca do autor e retorna ao seletor com contexto preservado. Comentário prevalece sobre o rótulo antigo “Criar e usar”: usar “Criar e voltar”. Cancelar/Esc não confirma; foco retorna ao acionador; clique externo não fecha.
- Variantes, personalidades, talentos, habilidades escolhidas, equipamentos, condições e treinamentos usam catálogos do módulo com referência à página. Personalidade mantém traço/passivas/habilidade juntos; relacionamento narrativo é preservado. Qualidades e defeitos continuam formulários diretos. Técnicas são construções, não exemplos promovidos a catálogo oficial.
- Usuário escolheu atualização automática do conteúdo oficial (DECISION-021); preservar quantidade, notas, estado, duração, usos e PT pagos da instância. Personalizados são snapshots independentes, sem acesso à biblioteca do criador e sem atualização automática.
- Usuário permitiu saldo negativo de PT na confirmação para ajuste da mesa. Criar/pré-selecionar não gasta PT; uma confirmação produz um recibo idempotente. Não interpretar benefícios como efeitos automáticos nem descontar dinheiro.
- Conteúdo e instância devem ter sistema compatível. Autoridade atual de acesso e membership prevalecem; Owner/Editor editam, Viewer consulta a ficha sem biblioteca alheia. Sem acesso administrativo implícito a conteúdo privado.
- Metadados/propriedade/referências são estruturados no Core. Definição limitada e validada pertence ao módulo; não armazenar a ficha inteira em JSON.
- Preservar registros legados sem inventar origem pelo nome. Repetições, requisitos textuais e custos variáveis exigem conferência explícita; validar nível/especialização/enfoque estruturados no servidor.

## Validação esperada

Contratos, conteúdo extraído e proveniência; casos negativos de biblioteca/Sheet/sistema/allowlist; snapshot privado vs atualização oficial; confirmação/retry/conflito; navegação e criação de personalizado com retorno; busca, cancelamento, teclado, reload e comparação visual com export Penpot. Fixture isolada, sem reset do ambiente de uso. Não declarar baseline visual aprovada por semelhança.

## Limites

Sem engine de efeitos, builder universal, publicação administrativa visual, fórmulas novas de Técnicas ou migração silenciosa de registros legados. Registros manuais existentes permanecem editáveis. Nenhuma alteração remota.

## Entrega local

### Ajuste visual posterior — Habilidades básicas futuras

Scope: SYSTEM/INDIVIDUALIDADES. Conferidos frame `ffbf9315-a4ea-806d-8008-dbfa41bf08f2`, comentário PENPOT-242 e propriedades dos cards `ffbf9315-a4ea-806d-8008-dbfa41bf0910`/`ffbf9315-a4ea-806d-8008-dbfa41bf0911`. Recebida: superfície #fbfaf7, título #171717 e status #b94132. Futura: superfície #e8e4dc, título/descrição #38352f e status #66625c. Borda #c9c2b5 preservada. Estado visual acompanha o nível já calculado; rótulos textuais permanecem, sem reduzir opacidade nem alterar mecânicas. Mudança restrita à apresentação; não exige migration ou novos testes de regra.

### Ajuste posterior — Variante e Personalidade

Scope: SYSTEM/INDIVIDUALIDADES. Pedido explícito do usuário: exibir os benefícios abaixo da Variante Pessoal, os passivos/condições abaixo da Personalidade e sua habilidade no terceiro card adjacente. Conferido o frame `ffbf9315-a4ea-806d-8008-dbfa41bf08f2` e o comentário PENPOT-242 antes da alteração. A habilidade acompanha o snapshot/definição selecionado, substituindo o conteúdo anterior quando a personalidade muda; usos e relação narrativa continuam manuais e preservados. Registros legados sem snapshot não recebem benefícios inferidos pelo nome. Sem alteração de banco, de permissões ou aplicação automática de bônus.

Validação: 11 testes web passaram, incluindo três casos novos de apresentação, troca de personalidade e leitura sem edição/origem inferida; typecheck e lint verificados. A conferência do frame não constitui nova baseline visual da implementação.

### Ajuste posterior — Especialização e Enfoque

Scope: SYSTEM/INDIVIDUALIDADES. Pedido explícito: substituir os selects pelo modal de especialização e abrir em seguida o modal de enfoque da especialização escolhida. Fontes conferidas: frames `ffbf9315-a4ea-806d-8008-dbfafd262cb2` e `ffbf9315-a4ea-806d-8008-dbfc01960e93`, comentários PENPOT-240/241 e padrão PENPOT-163. Textos de Ofensiva são do frame; Tática/Suporte seguem o livro atual, pp. 34–35 e 41–42. As referências somente leitura na Base permanecem referências.

O primeiro passo só altera o rascunho; o segundo salva especialização + enfoque em um único comando/revisão já autorizado. Voltar/Esc/fechar antes de confirmar mantém a seleção anterior. O botão de enfoque reabre diretamente as três opções da especialização atual. Nenhuma habilidade/talento já registrado é apagado e não se aplicam efeitos de prosa. Retry usa o comando pendente existente; erro não fecha o modal nem causa novo comando automático. A orientação da ficha passou a descrever a sequência e os níveis 1/6/12 em linguagem direta.

Sem mudança de schema, contratos ou permissões. Seis casos web novos cobrem sequência, grupos de enfoque, cancelamento e retry; a suíte web totaliza 17 casos. A jornada Chromium existente foi adaptada para confirmar o fluxo real, incluindo cancelamento e reabertura do enfoque.

Status: REVIEW. [Evidência final](../sources/rq007-delivery-2026-10-28.json): 277 definições verificadas contra a edição atual; 147 asserções pgTAP; 10 jornadas Chromium; 56 testes Node e 8 web; lint/tipos/build/fronteiras; prova Edge sem rede; convergência declarativa e zero achados warn/error do advisor de segurança local. Seis migrations aplicadas sem reset; usuários, Sheet e Vault preservados. Capturas em três viewports são evidências de conferência, não baseline visual aprovada. Nenhum commit/deploy ou mudança remota.

[Contrato, fluxos e limites](../systems/individualidades/CONTENT_CATALOGS.md). Publicação administrativa, gestão completa da biblioteca, efeitos automáticos e calculador de construção continuam fora do recorte.

[Validação dos modais de combate](../sources/rq007-combat-choice-2026-10-28.json): 17 testes web e 10 jornadas Chromium passaram; cancelamento antes da escolha final, três enfoques em contexto e reabertura direta foram conferidos na API local da fixture. Tipos/lint/docs/fronteiras passaram. Capturas inspecionadas ao lado do export Penpot; não são baseline visual aprovada. Nenhuma migration ou alteração no banco de uso.

### Ajuste posterior — remover contador da personalidade

Scope: SYSTEM/INDIVIDUALIDADES. Por instrução explícita do usuário, o card da habilidade da personalidade deixa de exibir “Usos restantes”; essa orientação substitui a apresentação do contador nos frames anteriormente consultados. Removidos controle, prop e CSS correspondentes. Nenhuma alteração de mecânica, schema ou dados já persistidos.

### Instrução posterior — aquisição sem elegibilidade automática

Scope: SYSTEM/INDIVIDUALIDADES. Por decisão explícita do usuário, removidos checkbox de conferência e bloqueios de aquisição por nível, especialização/enfoque, quantidade de escolhas e repetição. Todas as habilidades do módulo ficam disponíveis no seletor; os metadados do livro continuam informativos. Não adicionar aviso ou texto explicativo na interface. Esta instrução substitui os critérios anteriores de validação automática de elegibilidade deste RQ. Autorização Core, privacidade, sistema de origem, formato do comando, atomicidade, revisão e idempotência continuam obrigatórios. O campo legado requirements_confirmed é opcional e ignorado quanto à elegibilidade, para permitir retry de comandos existentes.

Validação desta alteração: 147 asserções pgTAP e 10 jornadas Chromium passaram, incluindo aquisição repetida e fora de nível/especialização, ausência do checkbox e preservação das negativas de autorização. Contratos/tipos/lint/docs/fronteiras passaram; migration aplicada somente LOCAL, sem reset e com usuários/Sheets/Vault preservados. Schema declarativo convergiu. Evidência: [aquisição](../sources/rq007-manual-acquisition-2026-10-28.json).
