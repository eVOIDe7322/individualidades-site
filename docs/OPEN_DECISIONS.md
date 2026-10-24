# Decisões pendentes

Todos os itens abaixo têm status **DECISION-REQUIRED (OPEN)**. Recomendações são propostas, não requisitos. Nenhum item bloqueia trabalho documental independente. Encerrar com resposta explícita, data, fonte e atualização da SPEC/ADR afetada; manter ID e histórico.

## DECISION-033 — Livro do Mestre ausente

- Question: Qual edição do Livro do Mestre governa criação de NPCs e classificação/requisitos de Técnicas?
- Context: livro principal PDF 9 remete à seção 2.2 do Livro do Mestre e PDF 64 à seção 1.3; arquivo não presente no workspace.
- Why it matters: requisitos delegados não podem ser completados por inferência do agente.
- When it must be decided: antes de RQ que valide esses requisitos ou crie NPCs.
- Possible options: incorporar edição identificada; fornecer decisão explícita para o subconjunto; adiar capacidade.
- Current recommendation: manter avaliação do Mestre descrita e não implementar validador de regra ausente.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-001 — Múltiplos owners

- Question: Quem pode adicionar/remover owners e um owner pode remover outro?
- Context: CHAR-001/003
- Why it matters: Evitar perda de controle e elevação.
- When it must be decided: Antes de SPEC-006.
- Possible options: Owner; consenso; admin.
- Current recommendation: Não implementar gestão até fechar a matriz.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-002 — Último owner

- Question: O último owner pode abandonar a ficha?
- Context: CHAR-001
- Why it matters: Evitar ficha órfã e perda de dados.
- When it must be decided: SPEC-006.
- Possible options: Impedir; transferir; intervenção admin.
- Current recommendation: Avaliar impedir saída sem sucessor, sem adotar ainda.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-003 — Compartilhamento por editor

- Question: Editor pode compartilhar e quem altera papéis/links?
- Context: CHAR-003
- Why it matters: Autoridade de colaboração indefinida.
- When it must be decided: SPEC-006/007.
- Possible options: Owner; owner/editor; permissão separada.
- Current recommendation: Matriz por ação; sem diferença nova silenciosa.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-004 — Lixeira e membros

- Question: Quem lê, restaura ou edita ficha TRASHED?
- Context: TRASH-002
- Why it matters: RLS depende do estado.
- When it must be decided: Antes de implementar trash.
- Possible options: Owners; membros; admin.
- Current recommendation: Especificar matriz própria.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-005 — Lixeira e links

- Question: Links/sessões ficam suspensos, revogados ou ativos ao entrar na lixeira?
- Context: SHARE-001; TRASH-002
- Why it matters: Não vazar ficha excluída.
- When it must be decided: SPEC-007.
- Possible options: Suspender; revogar; manter leitura.
- Current recommendation: Avaliar suspensão; confirmar restauração.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-006 — Migração de template

- Question: Como migrar ficha entre versões sem perder conteúdo?
- Context: TEMPLATE-003
- Why it matters: Compatibilidade e reversão.
- When it must be decided: Antes de RQ de migração.
- Possible options: Assistida; mapeamento; criar revisão explícita.
- Current recommendation: Adiar capacidade; nunca atualizar silenciosamente.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-007 — Conflito de edição

- Question: Qual UX e política de resolução após revision mismatch?
- Context: SAVE-004
- Why it matters: Evitar sobrescrita.
- When it must be decided: SPEC-013 antes de save.
- Possible options: Escolha humana; merge por campo; comandos.
- Current recommendation: Detectar conflito sempre; avaliar revisão assistida.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-008 — Snapshots

- Question: Qual granularidade, frequência, restauração e prazo exato da retenção aproximada?
- Context: VERSION-002/003
- Why it matters: Custo e história correta.
- When it must be decided: SPEC-012.
- Possible options: Por save; lote; por operação.
- Current recommendation: Definir com volume esperado, sem fixação permanente.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-009 — Offline concorrente

- Question: Como resolver fila antiga, revogação, logout e troca de conta?
- Context: SAVE-003/004
- Why it matters: Privacidade e ordem/idempotência.
- When it must be decided: SPEC-013/014.
- Possible options: Bloquear e revisar; merge; exportar rascunho.
- Current recommendation: Separar fila por identidade e parar em conflito; política pendente.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-010 — Hosting frontend

- Question: Qual provedor hospedará SPA e domínios?
- Context: ENV-002
- Why it matters: Deploy, cookies de link e OAuth.
- When it must be decided: SPEC-019.
- Possible options: Cloudflare; outro hosting estático.
- Current recommendation: Manter build portátil até ADR.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-011 — Extração administrativa

- Question: Quando separar /admin em apps/admin?
- Context: ADR-016
- Why it matters: Isolamento futuro e custo.
- When it must be decided: Se surgir necessidade.
- Possible options: Continuar junto; extrair.
- Current recommendation: Manter junto inicialmente como já decidido; critério futuro aberto.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-012 — IA e quota

- Question: Quais provedores, quotas, limites, custo e política de consumo por usuário?
- Context: ACCESS-002/004
- Why it matters: Custo e abuso.
- When it must be decided: Antes da integração paga.
- Possible options: Limite fixo; orçamento; concessão admin.
- Current recommendation: Sem chamadas pagas até fechar.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-013 — Auditoria

- Question: Quais eventos, detalhes, retenção e acesso aos logs?
- Context: TRASH-004; SEC-014/016
- Why it matters: Rastreabilidade sem vazar secrets.
- When it must be decided: SPEC-014/015.
- Possible options: Eventos mínimos; trilha ampliada.
- Current recommendation: Preservar mínimos de exclusão já aceitos.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-014 — Exportação/importação

- Question: Haverá export/import e em qual formato/escopo?
- Context: Produto §60
- Why it matters: Portabilidade e compatibilidade.
- When it must be decided: Antes de RQ correspondente.
- Possible options: Sem capacidade inicial; JSON; formatos de impressão.
- Current recommendation: Adiar sem comprometer schema.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-015 — Responsividade

- Question: Como ficha e modais se adaptam a mobile/tablet?
- Context: DESIGN-001; Penpot Review
- Why it matters: Não inferir layouts.
- When it must be decided: SPEC-017.
- Possible options: Frames específicos; regras aprovadas.
- Current recommendation: Solicitar decisão visual apenas no gate da tela.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-016 — Viewports oficiais

- Question: Quais viewports, fontes, densidade e tolerância visual serão oficiais?
- Context: DESIGN-001
- Why it matters: Baseline verificável.
- When it must be decided: Antes de visual regression.
- Possible options: Conjunto por breakpoint aprovado.
- Current recommendation: Não usar tamanho do board como viewport automaticamente.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-017 — Links e allowlist

- Question: Link permite anônimo ou exige autenticação/allowlist? Quais papéis concede?
- Context: ACCESS-001 vs SHARE-001; PERMISSIONS
- Why it matters: Pode conflitar acesso restrito e link público.
- When it must be decided: SPEC-007 antes de endpoint.
- Possible options: Só allowlisted; exceção de leitura por link; outros.
- Current recommendation: Manter requisito restrito; modelar exceção só se explícita.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-018 — Provisionamento e identidade

- Question: Qual fluxo cria o usuário autenticado, como comparar o email autorizado com as identidades email/Google, qual normalização será usada e qual garantia de revogação será exigida?
- Context: AUTH-001/002; ACCESS-001; SPEC-004. O produto exige acesso pré-autorizado, sem cadastro público, e user_id persistente.
- Why it matters: Impedir cadastro livre, vínculo por email não verificado, colisão de identidades ou continuidade de acesso após retirada da autorização.
- When it must be decided: Antes de RQ de acesso/autenticação.
- Possible options: (A) convite administrativo em ambiente confiável, com senha definida após resgate e associação apenas a identidade verificada; (B) criação de usuário bloqueada por hook antes do cadastro, liberada somente para email autorizado; (C) política híbrida, convite para email/senha e validação de signup OAuth antes de criar a identidade. Para email: comparar valor confirmado exato após trim; normalizar domínio preservando parte local; ou normalizar o email inteiro. Não remover pontos/sufixos do provedor. Para revogação: check vivo da autorização/estado em operações protegidas ou revogação de refresh + prazo de validade de access token explicitamente aceito.
- Current recommendation: Preferir convite iniciado por administrador no serviço confiável; exigir email confirmado e igual à autorização; aceitar associação automática apenas para identidades verificadas com o mesmo email ou associação manual iniciada por sessão autenticada. Fazer trim e comparar sem transformação específica do provedor; decidir regra de caixa com teste contra Supabase antes de fixar. Retirar allowlist deve bloquear novas sessões e, para operações protegidas, consultar autorização/estado atuais: tokens JWT já emitidos não deixam de ser aceitos só por revogar refresh tokens. Ver [convites](https://supabase.com/docs/guides/auth/users#inviting-users), [identity linking](https://supabase.com/docs/guides/auth/auth-identity-linking), [before-user-created hook](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook) e [sessões](https://supabase.com/docs/guides/auth/sessions).
- Status: DECISION-REQUIRED / OPEN.

## DECISION-019 — Primeiro admin

- Question: Qual procedimento controlado cria e recupera a primeira autorização de System Admin antes que exista um admin no aplicativo?
- Context: ACCESS-003; SPEC-004. Admin deve ser persistido; email hardcoded no frontend é proibido.
- Why it matters: Evitar lockout e impedir que o primeiro cadastro público se eleve a admin.
- When it must be decided: Antes do RQ que implementa acesso/admin.
- Possible options: (A) operador convida/verifica a conta no Supabase e executa um bootstrap one-shot confiável, limitado a user_id, que falha se já houver admin e grava ator/horário; (B) operador configura a conta/registro manualmente no Supabase Dashboard com procedimento documentado; (C) endpoint inicial com segredo temporário, removido após primeira execução. Não considerar “primeiro usuário vira admin” uma opção segura.
- Current recommendation: Procedimento de operador fora do browser, reproduzível e auditável; preferir comando one-shot que valida user_id e estado do projeto, requer confirmação contextual e não aceita email/metadata vindos do cliente. Segredo de serviço só no ambiente confiável; rotação/revogação do bootstrap deve ser especificada. O dashboard pode ser alternativa operacional documentada, não requisito do runtime.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-020 — Remoção de conta

- Question: O que acontece com ownership, compartilhados, snapshots e backups após DELETED?
- Context: ACCOUNT-002
- Why it matters: Excluir conta não deve apagar ficha de outros.
- When it must be decided: SPEC-004/014 antes de delete.
- Possible options: Transferência; bloquear; pseudonimizar.
- Current recommendation: Sem cascata arbitrária; preservar política preferencial DISABLED.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-021 — Conteúdo oficial

- Question: Como publicar/versionar e se fixa ou referencia conteúdo oficial na ficha?
- Context: CONTENT-001; VERSION-001
- Why it matters: Atualizações não podem causar surpresa.
- When it must be decided: SPEC-009/010.
- Possible options: Snapshot; referência fixada; atualização explícita.
- Current recommendation: Avaliar fixação por versão; não adotar implicitamente.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-022 — Templates e autoridade

- Question: Quem pode criar rascunhos, aprovar/publicar versões do template oficial e retirar uma versão da seleção para novas fichas?
- Context: TEMPLATE-001/002/003; ACCESS-003; SPEC-008. O sistema terá ao menos um template oficial Individualidades e o painel de administração gerenciará conteúdo oficial; aprovação visual do Penpot continua pendente por frame (DECISION-024).
- Why it matters: Só versões aprovadas podem originar fichas; autoria/publicação precisa de autoridade rastreável e não pode ser confundida com aprovação visual ou de regra.
- When it must be decided: Antes de RQ que publique templates ou crie ficha a partir deles.
- Possible options: (A) System Admin cria/aprova/publica; (B) papel de curadoria separado cria rascunho, admin aprova/publica; (C) autores autorizados publicam diretamente, com auditoria e rollback.
- Current recommendation: Para o primeiro template, limitar publicação ao System Admin persistido; manter criação de rascunho/curadoria fora do primeiro escopo até haver necessidade. Registrar cada versão imutável e nunca atualizar fichas existentes; retirada afeta apenas novas criações. Não tratar frame Penpot como visual final enquanto DECISION-024 estiver aberta.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-023 — Sessão protegida e cookie

- Question: Qual mecanismo persistente é viável entre SPA/Edge/domínios com revogação?
- Context: SHARE-003; ENV-002
- Why it matters: HttpOnly, CORS e persistência.
- When it must be decided: SPEC-007/019.
- Possible options: Mesmo domínio; proxy; mecanismo alternativo seguro.
- Current recommendation: Provar cookie seguro antes de decidir armazenamento.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-024 — Aprovação visual

- Question: Quais frames Review são finais e como registrar aprovação?
- Context: Páginas Penpot: Approved Pages vazia
- Why it matters: Não implementar protótipo como design final.
- When it must be decided: SPEC-017 por frame.
- Possible options: Promoção; registro explícito de aprovação.
- Current recommendation: Não presumir aprovação por nome ou resolved.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-025 — Validação das referências editoriais externas

- Question: Qual versão das referências externas será validada/incorporada ao catálogo e ao design web de produção?
- Context: PENPOT-161/162; localização resolvida em ../RQs/RQ-042-modification-catalog.json e ../RQs/RQ-043-development-guide.md. Hashes em sources/external-design-register.json; snapshot das 24 referências preservado em sources/penpot-modification-reference-2026-10-23.json.
- Why it matters: Referência editorial encontrada não significa catálogo de produção validado contra o livro ou tokens web aprovados.
- When it must be decided: Antes de RQ de catálogo/design.
- Possible options: Validar snapshot por edição; extrair diretamente do livro/Penpot e reconciliar.
- Current recommendation: Usar evidência encontrada para reduzir redescoberta; comparar cada entrada e aprovação com fontes primárias antes de implementar.
- Status: DECISION-REQUIRED / OPEN para validação e versão; localização RESOLVED em 2026-10-23.

## DECISION-026 — Objetivo fora da ficha

- Question: Onde registrar Objetivo exigido pelo livro se o design removeu o campo?
- Context: Livro 2.1 PDF 8 e 2.5 PDF 17 vs PENPOT-002
- Why it matters: Conflito de cobertura livro/UX.
- When it must be decided: Antes do RQ de criação da ficha.
- Possible options: Notas; fluxo externo; campo aprovado futuro.
- Current recommendation: Não recriar campo removido nem eliminar regra; decisão explícita.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-027 — Ataque/CD da Técnica

- Question: Como preservar exceções por Técnica sem campo independente removido no design?
- Context: Livro 4.7 PDF 64 vs PENPOT-139/108
- Why it matters: Livro pede registrar calculados; UX usa base compartilhada.
- When it must be decided: SPEC-003/017 antes de Técnica.
- Possible options: Leitura derivada; descrição; campo aprovado contextual.
- Current recommendation: Documentar exceção e origem, sem recriar input silenciosamente.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-028 — Arredondamento PV/PE

- Question: Em que etapa arredondar divisões de atributos e ganhos por nível?
- Context: Livro 1.4 PDF 6 e 2.3 PDF 10; PENPOT-005/006
- Why it matters: Valores ímpares podem mudar resultado por etapa.
- When it must be decided: Antes de CALC-101/102.
- Possible options: Arredondar no total; etapas da expressão.
- Current recommendation: Confrontar exemplos com autor; não escolher silenciosamente.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-029 — Campos condicionais e manuais

- Question: Quais efeitos de Básicas/Estilo são computáveis e como informar escolhas/gatilhos internos?
- Context: PENPOT-035/050/052/058
- Why it matters: Não automatizar texto livre nem efeitos inválidos.
- When it must be decided: Antes do RQ de automáticos.
- Possible options: Modelo estruturado por efeito; entrada de escolhas.
- Current recommendation: Inventário de efeitos com casos-limite antes de código.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-030 — Revogação versus dados offline

- Question: Qual política para cache/fila após revogar acesso ou remover membro?
- Context: SAVE-003; SEC-010/015
- Why it matters: Dados já baixados não podem ser remotamente esquecidos por garantia.
- When it must be decided: SPEC-013/014.
- Possible options: Limpeza ao reconectar; bloquear sync; prazo local.
- Current recommendation: Documentar limite físico e fechar política antes do cliente offline.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-031 — Exclusão por nome

- Question: Qual normalização Unicode/espaço e origem auditada para nome CAPS?
- Context: TRASH-003/004
- Why it matters: Comparação exata entre browser/servidor.
- When it must be decided: Antes de RQ de exclusão permanente.
- Possible options: Uppercase estável; sem normalização adicional; regras explícitas.
- Current recommendation: Especificar conversão e comparar o mesmo valor no servidor.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-032 — Comentários por página

- Question: A API findCommentThreads respeita a página neste plugin?
- Context: Consulta em 7 páginas retornou 180 em todas
- Why it matters: Evitar afirmar cobertura independente inexistente.
- When it must be decided: Antes de auditoria completa do arquivo.
- Possible options: Verificar associação por board; prova adicional.
- Current recommendation: Cobertura afirmada só das 180 conversas capturadas e boards associados.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-034 — Owners iniciais da ficha

- Question: Quem recebe papel OWNER quando uma ficha é criada a partir de template, especialmente quando a operação é feita por um admin em nome de outra pessoa?
- Context: CHAR-001/004; TEMPLATE-001/002; SPEC-005/006/008. Fichas podem ter múltiplos Owners; admin não se torna Owner automaticamente.
- Why it matters: A ficha precisa ter autoridade de edição/exclusão desde sua criação, sem atribuir propriedade ao ator errado ou criar ficha órfã.
- When it must be decided: Antes do RQ de criação de fichas.
- Possible options: (A) usuário que cria é o único Owner inicial; (B) criador escolhe um ou mais Owners entre usuários autorizados; (C) criação administrativa exige identificar explicitamente Owner(s) alvo.
- Current recommendation: Criação normal atribui OWNER ao usuário autenticado que iniciou a operação. Criação administrativa em nome de alguém exige seleção explícita de pelo menos um Owner; o admin executor não ganha papel de ficha por isso. Inclusão de Owners adicionais segue DECISION-001/003.
- Status: DECISION-REQUIRED / OPEN.
