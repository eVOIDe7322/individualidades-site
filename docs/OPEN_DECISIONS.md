# Decisões pendentes

Itens sem resolução explícita permanecem **DECISION-REQUIRED (OPEN)**. As decisões 018, 019, 022 e 034 foram fechadas em 2026-10-24 aplicando as recomendações já registradas após autorização do usuário para concluir o pacote. Pendências técnicas de validação local continuam como critérios de implementação, não como escolhas de produto abertas. Recomendações dos demais itens não são requisitos. Encerrar pendências com resposta explícita, data, fonte e atualização da SPEC/ADR afetada; manter ID e histórico.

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
- Decisão parcial (2026-11-01, RQ-022): Owner de Sheet ACTIVE pode gerir Editor/Viewer de conta já ativa e allowlisted; Editor não gere membership neste recorte. Não pode alterar Owner nem o próprio vínculo. Links de compartilhamento estão fora do escopo atual (DECISION-017); convite/aceite de membership e gestão de Owner seguem fora das capacidades implementadas.
- Status: PARTIALLY RESOLVED; restante DECISION-REQUIRED / OPEN.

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
- Decision (2026-11-03): links e sessões de compartilhamento estão fora do escopo atual do produto; não há link/sessão ativa para transicionar ao entrar/restaurar ficha da lixeira. Se a capacidade voltar ao escopo, reabrir esta decisão antes de implementar.
- Status: RESOLVED — NOT APPLICABLE IN CURRENT SCOPE.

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
- Partial decision (2026-10-26, direção UX explícita): restaurar cria nova revisão e preserva revisões posteriores. Frequência, granularidade, prazo exato, autorização para restaurar e concorrência continuam abertos; ver CORE-HISTORY-005 e CORE_UX_DESIGN_ARCHITECTURE.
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
- Scope note (2026-10-26): a decisão do produto de permitir que Owner/Editor leiam o histórico de alterações da ficha, semelhante ao histórico do Google Sheets, foi registrada em SPEC-006/012. Ela não define eventos/detalhes de auditoria administrativa e de segurança, retenção desses logs ou acesso de operadores; esta DECISION continua aberta.
- Decision for RQ-003 (2026-10-26; refinada e aprovada em 2026-10-27): usuário escolheu 90 dias, somente operador autorizado e eventos mínimos de mudanças de allowlist, convites, estado da conta e concessões administrativas; refinou o envelope para mutações concluídas, com identificador, instante UTC do servidor, operação, ator confiável, referência opaca do alvo, motivo obrigatório e resultado; sem credenciais/tokens/cookies/URL OAuth/payload integral/estado integral. Mudança e evento confirmatório são atômicos quando ambos persistidos no mesmo banco; limpeza de expirados ocorre por processo confiável; leitura é por operador externo autenticado, sem DML pelo browser; operações de acesso ficam com System Admin persistido. **Status parcial: RESOLVED para RQ-003; OPEN para histórico de fichas, outros eventos, logs de infraestrutura e política operacional geral.** O mecanismo físico de credencial, grants, scheduler e integração de serviços externos são escolhas técnicas da execução, sob esses limites. Ver [recorte](core/ACCESS_READINESS.md).
- Decisão para RQ-024 (2026-11-02): concessão/revogação de uso de Template e recuperação administrativa de autoria usam o mesmo envelope aprovado: somente mutação concluída; ator, alvo opaco, operação, instante UTC, motivo obrigatório e resultado; sem email, credenciais ou payload de conteúdo; atomicidade no mesmo banco; retenção de 90 dias; leitura somente por operador externo autorizado e sem DML pelo browser. Este fechamento vale para RQ-024 e não encerra a auditoria geral.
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
- Decision (2026-10-27): usuário aprovou o escopo responsivo das propostas atuais: desktop principal, laptop com lista/ações adaptadas e tablet landscape com sidebar recolhida e painéis em overlay. Mobile completo fica fora deste primeiro escopo e exige decisão/frame próprio antes de implementação mobile.
- Status: RESOLVED para o escopo visual atual; mobile completo permanece fora de escopo.

## DECISION-016 — Viewports oficiais

- Question: Quais viewports, fontes, densidade e tolerância visual serão oficiais?
- Context: DESIGN-001
- Why it matters: Baseline verificável.
- When it must be decided: Antes de visual regression.
- Possible options: Conjunto por breakpoint aprovado.
- Current recommendation: Não usar tamanho do board como viewport automaticamente.
- Decision (2026-10-27): usuário aprovou as propostas atuais do Penpot: desktop 1440×960, laptop 1280×800 e tablet landscape 1024×768. IBM Plex Sans é a tipografia proposta para o Core; espaçamento-base de 4 px.
- Remaining: escala de captura e tolerância de comparação serão definidas ao fechar uma baseline reproduzível.
- Status: PARTIAL — viewports/fonte/spacing aprovados; tolerância visual pendente.

## DECISION-017 — Links e allowlist

- Question: Link de compartilhamento permite anônimo ou exige autenticação/allowlist? Quais papéis concede?
- Context: ACCESS-001 vs SHARE-001; PERMISSIONS.
- Decision (2026-11-03): links públicos/privados de compartilhamento e sessões derivadas de link ficam fora do escopo atual do produto. O acesso a uma Sheet requer membership explícita de conta existente e autorizada. Não implementar endpoints, UI ou schema de links. Esta decisão não escolhe elegibilidade ou papel de uma capacidade futura; sua eventual reintrodução requer nova decisão de produto e revisão de SPEC-007.
- Status: RESOLVED — OUT OF CURRENT PRODUCT SCOPE.

## DECISION-018 — Provisionamento e identidade

- Question: Qual fluxo cria o usuário autenticado, como comparar o email autorizado com as identidades email/Google, qual normalização será usada e qual garantia de revogação será exigida?
- Context: AUTH-001/002; ACCESS-001; SPEC-004. O produto exige acesso pré-autorizado, sem cadastro público, e user_id persistente.
- Why it matters: Impedir cadastro livre, vínculo por email não verificado, colisão de identidades ou continuidade de acesso após retirada da autorização.
- When it must be decided: Antes de RQ de acesso/autenticação.
- Possible options: (A) convite administrativo em ambiente confiável, com senha definida após resgate e associação apenas a identidade verificada; (B) criação de usuário bloqueada por hook antes do cadastro, liberada somente para email autorizado; (C) política híbrida, convite para email/senha e validação de signup OAuth antes de criar a identidade. Para email: comparar valor confirmado exato após trim; normalizar domínio preservando parte local; ou normalizar o email inteiro. Não remover pontos/sufixos do provedor. Para revogação: check vivo da autorização/estado em operações protegidas ou revogação de refresh + prazo de validade de access token explicitamente aceito.
- Original recommendation (historical): convite administrativo confiável, identidade confirmada, associação segura e verificação atual de autorização em operações protegidas. Referências Supabase revalidadas em 2026-10-24: [convites](https://supabase.com/docs/guides/auth/users#inviting-users), [identity linking](https://supabase.com/docs/guides/auth/auth-identity-linking), [before-user-created hook](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook) e [sessões](https://supabase.com/docs/guides/auth/sessions).
- Decision (2026-10-24): usar fluxo híbrido. Email/senha inicia por convite administrativo em ambiente confiável; OAuth só cria identidade depois de validação server-side da allowlist. Comparar o endereço completo após trim, case-insensitive, sem regras específicas de provedor; não remover pontos nem sufixos `+tag`. Exigir email confirmado antes de associar identidade; conta preexistente exige sessão autenticada e associação explícita quando não puder ser reconciliada com segurança. Convite a conta já existente encaminha para login/associação, nunca duplica identidade. Retirar allowlist impede novas sessões e toda operação protegida consulta autorização/estado atuais; JWT ainda válido não basta para autorizar operação.
- Verification gate: demonstrar em Supabase LOCAL (1) email com variação de caixa/espaço, (2) endereço distinto por ponto ou `+tag`, (3) conta preexistente, (4) email não confirmado, (5) allowlist revogada com sessão ativa, (6) indisponibilidade/falha fechada. Revalidar APIs e documentação oficial no RQ.
- Status: RESOLVED — comportamento escolhido; compatibilidade/execução local é critério obrigatório de SPEC-004/RQ.

## DECISION-019 — Primeiro admin

- Question: Qual procedimento controlado cria e recupera a primeira autorização de System Admin antes que exista um admin no aplicativo?
- Context: ACCESS-003; SPEC-004. Admin deve ser persistido; email hardcoded no frontend é proibido.
- Why it matters: Evitar lockout e impedir que o primeiro cadastro público se eleve a admin.
- When it must be decided: Antes do RQ que implementa acesso/admin.
- Possible options: (A) operador convida/verifica a conta no Supabase e executa um bootstrap one-shot confiável, limitado a user_id, que falha se já houver admin e grava ator/horário; (B) operador configura a conta/registro manualmente no Supabase Dashboard com procedimento documentado; (C) endpoint inicial com segredo temporário, removido após primeira execução. Não considerar “primeiro usuário vira admin” uma opção segura.
- Original recommendation (historical): procedimento de operador fora do browser, reproduzível e auditável, dirigido por user_id e com validação de projeto/alvo.
- Decision (2026-10-24): primeiro admin e recuperação administrativa serão concedidos por procedimento one-shot de operador fora do browser, dirigido a `user_id` autenticado existente e confirmado. O procedimento valida projeto/ambiente, falha se o alvo não for elegível, exige confirmação contextual, registra ator/horário/motivo e não confia em email ou metadata do cliente. Nenhum usuário vira admin por ordem de cadastro. A execução usa credencial privilegiada somente em ambiente confiável; procedimento inclui revogação/rotação e recuperação por operador.
- Verification gate: especificar e ensaiar em LOCAL antes de habilitar primeiro admin; comprovar que não roda em PRODUCTION por engano e que tentativa sem autorização falha.
- Status: RESOLVED — procedimento escolhido; mecanismo concreto e ensaio são entregáveis de SPEC-004/RQ.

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
- Context: TEMPLATE-001/002/003; ACCESS-003; SPEC-008. O sistema terá ao menos um template oficial Individualidades e o painel de administração gerenciará conteúdo oficial; aprovação visual do Penpot é independente e está registrada em DECISION-024.
- Why it matters: Só versões aprovadas podem originar fichas; autoria/publicação precisa de autoridade rastreável e não pode ser confundida com aprovação visual ou de regra.
- When it must be decided: Antes de RQ que publique templates ou crie ficha a partir deles.
- Possible options: (A) System Admin cria/aprova/publica; (B) papel de curadoria separado cria rascunho, admin aprova/publica; (C) autores autorizados publicam diretamente, com auditoria e rollback.
- Original recommendation (historical): no primeiro fluxo, limitar publicação ao System Admin persistido; sem curadoria separada; versão publicada imutável e retirada só para novas criações. Frame Penpot não prova aprovação visual automaticamente (DECISION-024).
- Decision (2026-10-24): somente System Admin persistido pode criar/aprovar/publicar ou retirar versões do template oficial no fluxo inicial; não haverá papel de curadoria separado. Versões publicadas são imutáveis. Retirada impede novas criações e preserva fichas/proveniência existentes. Aprovação administrativa de conteúdo permanece distinta da aprovação visual do Penpot.
- Status: SUPERSEDED by DECISION-062 — a decisão permanece como registro histórico; governança atual de autoria e acesso por Template está em DECISION-062.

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
- Decision (2026-10-27): usuário aprovou os designs visuais existentes apresentados no Core Platform / App Shell e nas fichas de Individualidades, incluindo os viewports propostos em DECISION-015/016. Valores demonstrativos não viram defaults/regras. O frame 40 permanece preview não editável conforme PENPOT-185. Comentários existentes permanecem fontes de comportamento e não são resolvidos por esta aprovação.
- Registro: Core page `ef0556d9-3493-80a9-8008-d9db5e373f65`; página fonte Individualidades `ebd0af5f-910d-80f4-8008-d45c69a7c160`. Threads de aprovação: PENPOT-196–201, além dos comentários históricos PENPOT-184/185 preservados. A aprovação não cobre estados não desenhados, mobile completo ou backend.
- Status: RESOLVED para os designs atualmente apresentados; novos estados/capacidades exigem aceite próprio.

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
- Decision (2026-10-28): usuário confirmou arredondar sempre para baixo no sistema, somente depois de resolver a expressão completa, sem arredondar divisões intermediárias. Esta decisão vale para Individualidades; não altera o Core.
- Status: RESOLVED.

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
- Original recommendation (historical): criação normal atribui OWNER ao solicitante; criação administrativa em nome de terceiro exige Owner(s) alvo explícitos e não torna o admin membro. Gestão posterior segue DECISION-001/003.
- Decision (2026-10-24): criação normal atribui OWNER ao usuário autenticado solicitante. Criação administrativa em nome de terceiro exige selecionar ao menos um OWNER elegível antes da operação; executor administrativo não ganha membership nem acesso à ficha implicitamente. Gestão posterior de owners/membros segue DECISION-001/003.
- Status: RESOLVED — autoria inicial definida; gestão posterior permanece aberta.

## DECISION-035 — Senha de link e sessões existentes

- Question: Alterar ou remover a senha de um link deve invalidar as sessões de compartilhamento já emitidas por esse link?
- Context: SHARE-002/003/004; SPEC-007.
- Why it matters: Uma sessão emitida após validar a senha pode continuar acessando o recurso mesmo depois da senha mudar, dependendo da política de validação/revogação.
- When it must be decided: Antes do RQ que implemente alteração de senha ou emissão de sessão de link.
- Possible options: Invalidar todas as sessões derivadas; manter sessões até expirar ou serem revogadas individualmente; exigir confirmação e permitir escolha por operação.
- Current recommendation: Fazer alteração de senha revogar sessões derivadas, por previsibilidade; isso é recomendação, não regra aprovada.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-036 — Conteúdo imutável de versão de template

- Question: Como garantir que cada ficha continue usando exatamente o conteúdo/estrutura da versão de template selecionada, mesmo após edições ou retirada dessa versão?
- Context: TEMPLATE-002/003; VERSION-001; SPEC-008/012/015.
- Why it matters: Guardar apenas um identificador não preserva a versão caso o conteúdo apontado seja alterado ou removido.
- When it must be decided: Antes do RQ que publica templates ou cria fichas a partir deles.
- Possible options: Snapshot integral/materialização na ficha; referência a registro de versão imutável com retenção; combinação de referência imutável e snapshot necessário para compatibilidade.
- Current recommendation: Preservar versão publicada de forma imutável e impedir remoção que quebre fichas existentes; escolher mecanismo físico depois do modelo de domínio e versionamento.
- Decision (2026-10-27): Sheet referencia a TemplateVersion publicada, imutável e retida enquanto houver Sheets vinculadas. Retirada impede novas criações, mas mantém a versão disponível às fichas existentes. Snapshot/materialização adicional só se artefato indispensável não estiver coberto pela versão imutável.
- Limite: mecanismo físico de retenção e integridade será escolhido no RQ de dados; esta decisão não prescreve tabelas/SQL.
- Status: RESOLVED — política conceitual de proveniência/retenção definida.

## DECISION-037 — Atualização de instância de conteúdo privado

- Question: Se o produto permitir atualizar uma instância em ficha a partir da definição privada original, quem pode iniciar/aprovar a atualização e como tratar divergências feitas diretamente na instância?
- Context: CONTENT-003/004; SPEC-010/012/013.
- Why it matters: A instância é independente; uma atualização pode sobrescrever edições colaborativas ou revelar vínculo com uma biblioteca privada.
- When it must be decided: Antes de qualquer RQ que implemente atualização explícita entre origem e instância.
- Possible options: Não oferecer atualização; substituir após revisão/confirmação por editor da ficha; aplicar diff selecionável com autorização tanto do criador quanto de editor da ficha.
- Current recommendation: Adiar operação. Se for criada, exigir ação explícita autorizada na ficha e apresentar mudanças antes de aplicá-las; essa recomendação não é requisito aprovado.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-038 — Proteção e falhas da fila offline local

- Question: Que proteção local é exigida para dados de ficha em IndexedDB, e qual comportamento/aviso usar quando o browser negar, limitar ou apagar essa persistência?
- Context: SAVE-003; SEC-015/020; SPEC-013. O requisito pede sobrevivência a fechamento do navegador, mas quota/remoção local não podem ser garantidas pela aplicação.
- Why it matters: Dados de ficha podem permanecer no dispositivo compartilhado; ao mesmo tempo, informar que uma alteração está protegida sem gravação durável gera risco de perda.
- When it must be decided: Antes de RQ de autosave/offline; coordenação com SPEC-014 e revisão da sessão de compartilhamento.
- Possible options: IndexedDB sob isolamento do browser com expiração/limpeza; criptografia local com política segura de chave; limitar capacidade offline e exigir sincronização antes de continuar. Em falha, bloquear novas alterações, manter sessão em memória com aviso ou permitir exportação temporária após decisão de produto.
- Current recommendation: Não prometer durabilidade antes da confirmação do IndexedDB; separar filas por identidade, documentar limite de armazenamento e decidir controles de dispositivo conforme ameaça/custo.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-039 — Backup e recuperação de produção

- Question: Qual retenção de backup, objetivo de perda de dados (RPO), objetivo de recuperação (RTO), autoridade e procedimento de restauração serão exigidos para os dados de produção?
- Context: SPEC-019; snapshots de ficha de aproximadamente 30 dias não são backup do banco.
- Why it matters: Rollback de código não restaura dados e retenção de histórico não cobre falha do serviço ou exclusão indevida.
- When it must be decided: Antes de operar fichas reais em produção.
- Possible options: Política/recursos nativos do provedor; exportação controlada; combinação com cópias externas e restauração ensaiada. Valores de retenção e RPO/RTO devem ser escolhidos conforme custo e necessidade.
- Current recommendation: Não declarar recuperação garantida até definir e ensaiar procedimento em ambiente não produtivo.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-040 — Autoridade e gates de release

- Question: Quem aprova e executa releases de produção e quais evidências são obrigatórias para cada release?
- Context: SPEC-018/019; main estável, branches/RQs e revisão de PR já são requisitos de desenvolvimento.
- Why it matters: Um pipeline verde não define autorização humana, resposta a incidentes nem quem pode promover artefato.
- When it must be decided: Antes do primeiro deploy de produção.
- Possible options: Promoção manual por mantenedor autorizado; ambiente protegido com aprovação; política equivalente provida pelo hosting/CI.
- Current recommendation: Exigir gate rastreável e identidade autorizada; escolher mecanismo no RQ/ADR do pipeline.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-041 — Telemetria e retenção operacional

- Question: Quais logs, métricas, alertas, acesso de operadores e períodos de retenção são necessários em produção?
- Context: SEC-014; SPEC-014/019.
- Why it matters: Diagnóstico e segurança dependem de visibilidade, mas logs podem conter dados privados ou credenciais se escopo e retenção não forem controlados.
- When it must be decided: Antes do primeiro uso real, com revisão de privacidade/segurança.
- Possible options: Logs mínimos de plataforma; eventos estruturados da aplicação; serviço externo com política de minimização e retenção.
- Current recommendation: Minimizar dados e nunca registrar secrets/senhas/tokens; não selecionar serviço ou período sem necessidade comprovada.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-042 — Correção de compras e saldo de PT

- Question: Como corrigir uma compra de treinamento/Técnica registrada incorretamente e o que fazer quando o total gasto superar PT recebidos?
- Context: PENPOT-066/070; SAVE-002/003; SPEC-010/012/013/016; CALC-112. Penpot exige registro único ao confirmar compra, mas não descreve reversão, edição do histórico nem saldo negativo.
- Why it matters: Edição destrutiva ou replay pode duplicar/deletar gasto, alterar conteúdo de ficha e causar conflito entre colaboradores.
- When it must be decided: Antes do RQ que implementa compras em PT ou reconciliação do saldo.
- Possible options: Lançamento compensatório auditado; correção autorizada com revisão/histórico; bloquear commits que deixam saldo negativo; permitir correção administrativa separada com trilha. Combinações exigem política explícita.
- Current recommendation: Preservar compra confirmada como evento único e não inferir compra a partir da seleção; decidir correção/estorno e saldo negativo conforme versionamento, autoria e permissões do histórico.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-043 — Faixas de altura e porte de criatura

- Question: Como classificar alturas não cobertas pela tabela de tamanho da §7.5, e como tratar os endpoints e alturas abaixo de 30 cm ou acima de 25 m?
- Context: Individualidades.pdf §7.5, p. 117; [CREATURE-SIZES](book/CREATURE-SIZES.md); BOOK-042. As faixas impressas incluem 30–90 cm, 100–140 cm, 150–200 cm, 2,2–5 m, 6–10 m e 11–25 m, deixando intervalos sem categoria.
- Why it matters: Uma escolha ou validação por altura pode aplicar bônus, penalidades, RD e áreas incompatíveis se preencher gaps por arredondamento ou categoria mais próxima.
- When it must be decided: Antes de RQ que solicite porte derivado de altura, validação contínua ou cálculo automático de efeitos por tamanho.
- Possible options: Manter porte informado manualmente e altura apenas descritiva; definir limites inclusivos/contínuos com o Mestre; revisar/estender a tabela oficial para cobrir gaps e extremos.
- Current recommendation: Não inferir porte de altura. Preservar a categoria informada e consultar o Mestre para casos não cobertos até uma revisão explícita da tabela.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-044 — Sequência e recuperação no sufocamento

- Question: Em que turno exato começam o primeiro dano e o primeiro teste após o limite de Constituição, em que ordem ocorrem a cada turno, e como termina a inconsciência causada por falha?
- Context: Individualidades.pdf §7.13, p. 126; [SUFFOCATION](book/SUFFOCATION.md); BOOK-045. O texto define dano verdadeiro crescente por turno e Fortitude CD 10 com +5 por turno para evitar inconsciência, sem explicitar a sequência temporal completa nem a recuperação.
- Why it matters: Um contador/resolvedor automatizado poderia aplicar dano ou condição em turnos diferentes, ou encerrar inconsciência sem regra.
- When it must be decided: Antes de qualquer RQ que acompanhe ou automatize sufocamento. Não bloqueia o mapeamento nem o uso manual pelo Mestre.
- Possible options: Manter a resolução inteiramente contextual pelo Mestre; definir uma sequência única para dano/teste por turno e uma regra de encerramento; consultar fonte complementar aprovada se houver.
- Current recommendation: Não automatizar enquanto a sequência e a recuperação não forem explicitadas; preservar dano/CD progressivos do livro e encaminhar a avaliação ao Mestre.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-045 — Gatilho e alcance da regra de Dor

- Question: “Dano igual a um terço dos seus PV” usa PV atuais ou máximos, exige igualdade exata ou define um limiar, mede dano antes ou depois de resistência/RD/barreira, e quais rolagens recebem desvantagem?
- Context: Individualidades.pdf §7.15, p. 127; [PAIN](book/PAIN.md); BOOK-045. A regra solicita Fortitude CD 15 ao sofrer, em um ataque, dano igual a 1/3 dos PV; falha causa desvantagem nas rolagens até o início do próximo turno. O texto não especifica as bases/escopo acima.
- Why it matters: As escolhas mudam quando o teste dispara e quais ações são penalizadas; inferir uma delas pode produzir resultado mecânico diferente.
- When it must be decided: Antes de qualquer RQ que automatize detecção de dor ou aplique a desvantagem. Não bloqueia o registro/manual de sessão pelo Mestre.
- Possible options: Resolver manualmente conforme a situação e decisão do Mestre; definir PV máximos ou atuais, dano líquido ou bruto e igualdade/limiar; especificar rolagens afetadas conforme a terminologia aprovada.
- Current recommendation: Não criar limiar/cálculo automático enquanto o gatilho e o escopo de desvantagem não forem definidos; preservar o teste/CD/duração expressos no livro.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-046 — Tipos de dano cobertos pelo traje especializado

- Question: A redução de 1d6 de dano do benefício do Traje Especializado (§8.2) aplica-se a dano de Contusão, Corte e Perfuração, ou o traje protege contra apenas um tipo escolhido?
- Context: Individualidades.pdf §8.2, p. 130; [SUPPORT-EQUIPMENT](book/SUPPORT-EQUIPMENT.md); BOOK-046. O texto diz “Redução de 1d6 de dano (Contusão, Corte ou Perfuração)” sem declarar se os tipos são cumulativamente cobertos ou uma escolha.
- Why it matters: A interpretação altera quais entradas de dano podem ser reduzidas pelo traje.
- When it must be decided: Antes de RQ que implemente ou valide redução de dano concedida por traje.
- Possible options: Cobrir os três tipos; escolher um tipo por traje; manter resolução manual conforme decisão do Mestre até esclarecimento oficial.
- Current recommendation: Não automatizar nem restringir/cobrir tipos por inferência; pedir decisão explícita do produto/Mestre no escopo do RQ.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-047 — Escopo do bônus de deslocamento do traje

- Question: O benefício de +1,5 m do Traje Especializado modifica somente o deslocamento normal ou uma modalidade específica, e como ele consome o teto de +9 m de §2.3 quando outros bônus contínuos se aplicam?
- Context: Individualidades.pdf §8.2, p. 130, remete ao teto de bônus contínuos de §2.3, p. 11; [SUPPORT-EQUIPMENT](book/SUPPORT-EQUIPMENT.md); BOOK-013/046. §2.3 associa o teto de +9 m à melhoria de uma modalidade específica; §8.2 descreve o bônus do traje genericamente como deslocamento. PENPOT-022 registra ajuste manual de deslocamento normal, mas não associa este traje ou seus limites.
- Why it matters: O modelo e o valor exibido podem diferir por modalidade, e aplicar o teto ao conjunto errado pode ultrapassar ou reduzir o limite do livro.
- When it must be decided: Antes de RQ que implemente ou valide deslocamento concedido por traje.
- Possible options: Aplicar apenas ao deslocamento normal; escolher uma modalidade específica; tratar como bônus contínuo geral submetido a teto definido pelo Mestre/produto.
- Current recommendation: Preservar a indicação de +1,5 m e sua participação no teto de §2.3, mas não decidir a modalidade ou agregar bônus até esclarecimento explícito.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-048 — Unidade de peso e capacidade de carga

- Question: Qual unidade representa o Peso dos itens e como os valores de Peso se relacionam com a capacidade de carga 6 + Força?
- Context: Individualidades.pdf §8.3, pp. 131–135, imprime pesos numéricos sem unidade; §8.4, p. 132, define capacidade como 6 + Força sem explicitar a unidade correspondente. [SUPPORT-EQUIPMENT](book/SUPPORT-EQUIPMENT.md); BOOK-046. PENPOT-072 exige preservar valor não informado sem assumir zero.
- Why it matters: Exibir unidade incorreta ou somar/validar valores como quilogramas pode alterar a regra e os dados dos itens.
- When it must be decided: Antes de implementar conversão, soma ou validação de carga; registro/display de pesos impressos pode preservar os valores numéricos e unidade como não especificada.
- Possible options: Tratar como unidades abstratas do livro; especificar uma unidade física; manter peso e limite como valores de referência manuais até esclarecimento do Mestre/produto.
- Current recommendation: Preservar os números e a ausência de unidade; não converter para medida física nem automatizar carga enquanto a relação não for decidida.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-049 — Asterisco no Escudo Grande

- Question: O que significa o asterisco impresso junto a “Escudo Grande*” na tabela de §8.4?
- Context: Individualidades.pdf §8.4, p. 134; [SUPPORT-EQUIPMENT](book/SUPPORT-EQUIPMENT.md); BOOK-046. A marca aparece ao lado do nome na tabela de escudos e não foi localizada nota correspondente nas pp. 132–136 nem em busca textual da edição disponível.
- Why it matters: A marca pode apontar uma condição ou exceção que altere elegibilidade/uso do item; omiti-la ou presumir seu significado pode distorcer a regra.
- When it must be decided: Antes de RQ que apresente ou valide condição específica para Escudo Grande; se confirmado como marcador editorial sem efeito, documentar a errata/fonte.
- Possible options: Consultar errata/autor; manter asterisco sem semântica até esclarecimento; confirmar que é resíduo tipográfico sem efeito.
- Current recommendation: Preservar evidência do asterisco e não atribuir condição mecânica sem fonte aprovada.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-050 — Operações de compra e venda

- Question: O produto oferecerá transações explícitas de compra/venda que alteram saldo e inventário juntos, ou manterá dinheiro e posse dos itens como registros editados separadamente? Como preços de referência ajustados pelo Mestre, disponibilidade e histórico entram nesse fluxo?
- Context: Individualidades.pdf §8.5, pp. 136–139; [SUPPORT-EQUIPMENT](book/SUPPORT-EQUIPMENT.md); BOOK-047. Livro orienta pagar o preço e descreve venda por metade do valor de referência para item Íntegro se houver comprador; item Danificado/Quebrado depende do Mestre. PENPOT-068 define saldo manual e separado de preço/registro. PENPOT-109 impede que consultar/selecionar equipamento debite dinheiro automaticamente.
- Why it matters: Compra parcial, concorrência de edições, preço de campanha e venda podem deixar saldo e inventário inconsistentes ou registrar operação não confirmada.
- When it must be decided: Antes de RQ que implemente compra, venda, débito ou crédito automático. Consulta e seleção de item podem continuar sem transação.
- Possible options: Manter dinheiro/inventário manuais; transação explícita com confirmação que atualiza ambos atomicamente; registrar eventos auditáveis de compra/venda e ajustes autorizados, com preço de campanha validado no momento da ação.
- Current recommendation: Não debitar ao consultar ou selecionar. Até a decisão, preservar saldo manual, preço de referência e inventário como dados separados; preço/estoque final segue campanha e Mestre.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-051 — Aplicação do equipamento inicial

- Question: Ao criar uma ficha, o sistema deve inserir automaticamente Uniforme Básico, Mochila, a arma/conjunto de ferramentas escolhido e a munição compatível, ou apresentar o pacote como orientação para registro manual? Como representar os $500 adicionais sem confundi-los com troco da escolha inicial?
- Context: Individualidades.pdf §8.5, p. 137, define item inicial e $500 para demais compras, afirma que a escolha de até $1.000 não gera troco e permite adaptação do pacote pelo Mestre. [SUPPORT-EQUIPMENT](book/SUPPORT-EQUIPMENT.md); BOOK-047. PENPOT-073/109 descrevem seleção para adicionar ao inventário, sem grant inicial automático.
- Why it matters: Inicialização automática pode duplicar itens, alterar fichas antigas ou conceder itens/munição sem confirmação do Mestre/campanha.
- When it must be decided: Antes de RQ que implemente a criação de ficha ou aplique o pacote inicial por template.
- Possible options: Não aplicar automaticamente; etapa explícita de configuração que registra o pacote aprovado; aplicar o conjunto padrão ao criar, com escolhas de arma/ferramentas e munição confirmadas antes de salvar.
- Current recommendation: Não alterar inventário ao criar ficha até definir integração com versão do template, autorização do Mestre e confirmação das escolhas; preservar claramente o saldo adicional de $500 e a regra de não gerar troco.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-052 — Registro de melhorias instaladas

- Question: Como representar cada melhoria instalada na instância do equipamento e seu custo de referência para reparo/venda, mantendo efeito, compatibilidade e origem rastreáveis?
- Context: Individualidades.pdf §8.6, pp. 139–140; [SUPPORT-EQUIPMENT](book/SUPPORT-EQUIPMENT.md); BOOK-047. Reparo usa preço de referência do item somado às melhorias instaladas; venda de item íntegro usa valor de referência incluindo melhorias (§8.5). PENPOT-072/089 descrevem propriedade/função e estado/uso/conservação do item, mas não um modelo estruturado de melhorias instaladas.
- Why it matters: Sem vínculo estruturado, valores podem ser duplicados ou divergentes e efeitos numéricos podem ser aplicados sem verificar finalidade, limite de repetição e compatibilidade.
- When it must be decided: Antes de RQ que permita instalar/remover melhorias, calcular reparo/revenda ou aplicar benefícios de aprimoramento.
- Possible options: Preservar melhorias como propriedades textuais manuais; manter registros estruturados vinculados à instância do item; guardar histórico de instalação e composição atual derivada com auditoria.
- Current recommendation: Não automatizar custo/efeito nem inferir instalação a partir de texto livre. Registrar melhorias aprovadas e sua origem explicitamente quando houver requisito visual/funcional fechado.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-053 — Estado de uso do equipamento

- Question: Quais estados de produto distinguem item apenas possuído/carregado, guardado, empunhado/preparado e atualmente em uso, e que operações alteram esses estados?
- Context: Individualidades.pdf §§7.3, 8.4 e 8.7, pp. 101–112, 132–144; [EQUIPMENT-PROPERTIES](book/EQUIPMENT-PROPERTIES.md); BOOK-046/048. Regras dependem de escudo empunhado, arco apoiado, uma ou duas mãos, item acessível/na mochila, munição carregada e função do próprio item. PENPOT-072/073/109 distinguem registro no inventário de uso/equipamento, mas não fecham os estados e transições.
- Why it matters: Aplicar propriedade a item apenas possuído pode conceder benefício indevido; estado “equipado” pode ainda misturar mão usada, item pronto, armazenamento e ativação.
- When it must be decided: Antes de RQ que aplique efeitos de equipamento, suporte ataque/recarga ou modele ações de sacar/guardar/empunhar.
- Possible options: Manter apenas registro manual sem status de uso; status simples (guardado/carregado/em mãos); modelar localização, mão, preparo e ativação como estados distintos conforme regras/UX validadas.
- Current recommendation: Não aplicar propriedade por mera presença no inventário; só modelar estado/ação quando a seção e o fluxo aprovado definirem exatamente a transição.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-054 — Consolidação da Popularidade por público

- Question: Quando uma mesma ação provoca reações diferentes em públicos distintos, como o produto deve identificar/grupar as pessoas para o limiar de dez e consolidar aprovação e rejeição no saldo de Popularidade?
- Context: Individualidades.pdf §9.2, p. 145; [POPULARITY](book/POPULARITY.md); BOOK-049. A regra usa dez pessoas que presenciem ou saibam da ação, permite reações diferentes conforme o público e fornece `1d4 × Carisma` como referência com modificadores, mas não define segmentação ou saldo líquido entre grupos.
- Why it matters: Um fluxo automático poderia contar uma pessoa em públicos diferentes, ultrapassar limiar por soma de grupos, ou cancelar/repetir ajustes de modo incompatível com a decisão do Mestre.
- When it must be decided: Antes de RQ que automatize ou registre transações de Popularidade separadas por ação/público. Registro manual do saldo e avaliação do Mestre podem continuar sem essa decisão.
- Possible options: Registrar somente valor final manual; um lançamento por ação com público consolidado pelo Mestre; lançamentos independentes por público e decisão explícita do Mestre sobre consolidação.
- Current recommendation: Manter saldo manual e deixar limiar, grupos, reação, modificadores e valor final à avaliação do Mestre; não automatizar a fórmula de referência.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-055 — Uso do Ponto de Sucesso em um teste

- Question: Em que momento um Ponto de Sucesso deve ser gasto em relação à rolagem, e quais tipos/situações de teste aceitam que o personagem passe automaticamente?
- Context: Individualidades.pdf §9.4, p. 146; [SUCCESS-POINTS](book/SUCCESS-POINTS.md); BOOK-050. O texto permite gastar 1 ponto para passar automaticamente em “um teste”, mas não indica se a escolha ocorre antes/depois de rolar nem delimita testes opostos, resistências ou situações com requisitos especiais. PENPOT-076 registra saldo manual e concessões/gastos, sem esses detalhes.
- Why it matters: Timing e elegibilidade podem mudar resultados já rolados ou substituir procedimentos específicos de teste/contestação.
- When it must be decided: Antes de RQ que aplique o gasto a um teste, altere seu resultado automaticamente ou imponha elegibilidade por categoria.
- Possible options: Permitir gastar antes de rolar em qualquer teste; permitir gastar após ver resultado; restringir categorias/etapas com decisão explícita do Mestre; manter concessão e gasto sob registro manual sem resolvedor.
- Current recommendation: Não definir timing ou escopo por inferência e não implementar sucesso automático no software antes de decisão explícita; conservar uso manual conforme arbitragem da mesa.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-056 — Repetição dos benefícios por morte de aliado

- Question: Como tratar novas ativações dos benefícios de §9.5 antes que os efeitos atuais terminem, especialmente renovação do +2 em ataques e recebimento repetido dos PE?
- Context: Individualidades.pdf §9.5, p. 146; [ALLY-DEATH](book/ALLY-DEATH.md); BOOK-051; PENPOT-028. O texto determina que PV temporários de outra fonte conservam apenas o maior total e que o bônus de ataque não se acumula consigo mesmo, mas não define atualização da duração ou repetição dos gatilhos. PE recuperados permanecem até serem gastos.
- Why it matters: Um registro digital poderia substituir, acumular ou renovar duração/valores de modo incompatível com a decisão da mesa; a regra do maior total se aplica explicitamente aos PV temporários, não aos outros efeitos.
- When it must be decided: Antes de um RQ que modele múltiplas ativações simultâneas ou automatize duração/renovação desses efeitos.
- Possible options: Manter aplicação e controle manuais; renovar duração do bônus sem acumular valor; descartar novas concessões enquanto efeito ativo; outra decisão explícita do Mestre/produto por efeito.
- Current recommendation: Manter controle manual, respeitar apenas as regras explícitas de não acúmulo/conservação do maior total e não extrapolar duração ou comportamento entre os três benefícios.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-057 — Persistência de dados específicos por RPG

- Question: Como compor metadados Core e dados tipados/validáveis de cada sistema?
- Context: ADR-018; DATA_MODEL; solicitação multi-RPG itens 17–18.
- Why it matters: Consulta, relações, RLS, validação server-side, revisão atômica e migrations precisam funcionar sem Core mecânico nem JSON irrestrito.
- When it must be decided: Antes do RQ que persistir dados de RPG; não bloqueia adequação documental/tooling.
- Possible options: Relacional por módulo/agregado; payload rigorosamente validado/versionado; híbrido com responsabilidade única por valor.
- Current recommendation: Comparar com consultas e invariantes concretos do primeiro módulo; não escolher ainda.
- Decision (2026-10-27): abordagem híbrida guiada por agregados tipados do módulo. Metadados Core, membership, proveniência e revisões são estruturados/consultáveis. Dados RPG usam relações quando integridade, consulta, ciclo de vida ou autorização exigir; JSON somente em subestruturas coesas com schema/versionamento estritos, validação server-side e fonte única por valor. JSON irrestrito da ficha inteira e schema universal de mecânicas são excluídos.
- Limite: agregados, campos, constraints e forma física dependem de consultas/casos concretos no RQ; sem autorização de SQL por esta decisão.
- Status: RESOLVED — estratégia arquitetural; detalhes físicos permanecem no RQ.

## DECISION-058 — Versões e compatibilidade de RpgSystem

- Question: Como relacionar versões do módulo, ruleset, TemplateVersion, payload, conteúdo e comando offline; como resolver versões antigas ou sem suporte?
- Context: ADR-018; SPEC-008/012/013/015/016.
- Why it matters: Trocar implementação não pode reinterpretar fichas antigas nem aceitar payload de outro sistema.
- When it must be decided: Antes de persistir/renderizar dados versionados ou sincronizar comandos dependentes; registry mínimo de metadados não exige SDK.
- Possible options: Matriz explícita por módulo; adaptadores/migrações por capacidade; referência versionada com compatibilidade declarada. Não escolher formato agora.
- Current recommendation: Preservar proveniência; sem migração silenciosa ou fallback para Individualidades; nenhuma entidade SystemVersion física é aprovada ainda.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-059 — Ciclo e administração de sistemas suportados

- Question: Quais estados de sistema, critérios de publicação/retirada, autoridade administrativa e efeito sobre fichas existentes serão necessários?
- Context: Solicitação multi-RPG itens 3, 14, 19; registry e dados administrados não devem divergir.
- Why it matters: Um sistema declarado ativo sem renderer/validador ou template compatível pode gerar fichas inutilizáveis.
- When it must be decided: Antes de implementar gestão/publicação de sistemas ou retirada; não para inventariar o primeiro módulo.
- Possible options: Registro compilado administrado por release; catálogo persistido conciliado com módulos compilados. Sem criação arbitrária de RPG pelo usuário.
- Current recommendation: Registry inicial mínimo; não criar runtime de plugins nem status enum definitivo. Separar retirada de novas criações de acesso a fichas existentes quando o fluxo for fechado.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-060 — Nome da plataforma e namespace técnico

- Question: Qual nome público e namespace de packages substituirá, se necessário, a marca histórica Individualidades?
- Context: Produto agora multi-RPG; repo e bootstrap integrado têm nomes históricos.
- Why it matters: Renomeação envolve manifests, imports, lockfile, CI, diretórios/worktrees e possivelmente projeto local; não é apenas troca editorial.
- When it must be decided: Antes de rebranding ou renomeação técnica; não bloqueia fronteiras Core/módulos nem um nome descritivo na documentação.
- Possible options: Manter namespace técnico legado temporariamente; adotar novo nome aprovado em mudança rastreada.
- Current recommendation: Usar “plataforma de fichas RPG” na descrição; preservar repo/packages/IDs/infra até decisão explícita. Não inventar marca ou renomear projeto Supabase agora.
- Status: DECISION-REQUIRED / OPEN.

## DECISION-061 — Nome da Sheet e nome da entidade do sistema

- Question: No fluxo inicial, o nome genérico da Sheet inicializa também o nome da entidade Character em Individualidades?
- Context: ADR-018; Penpot frame 30 apresenta “Nome da ficha” e PENPOT-002 define nome do personagem no domínio Individualidades.
- Why it matters: O Core deve permanecer sem conceito Character; evitar sincronização ambígua entre nome de arquivo e nome interno.
- Decision (2026-10-27): para Individualidades, a composição do módulo declara `sheet_type = character` e inicializa o nome do personagem com o nome enviado para a Sheet. Após criação, os campos são independentes; o Core só grava `Sheet.name`. Outros tipos são definidos pelo módulo correspondente.
- Status: RESOLVED para Individualidades; não define nomes de outros tipos.

## DECISION-062 — Autoria e acesso por Template

- Question: Quem pode consultar/criar fichas de cada Template e quem pode criar ou gerir versões?
- Context: mudança explícita do usuário em 2026-10-27; contradiz a governança anterior da DECISION-022.
- Decision (2026-10-27): além de possuir conta ativa e acesso geral à plataforma, um usuário só pode listar/selecionar um Template quando receber concessão explícita para aquele Template. Concessão não se herda do sistema, do papel System Admin ou de outro Template. O Template possui autor designado (`author_user_id` conceitual); somente esse autor pode gerir a lista de usuários autorizados e criar/gerir versões daquele Template. Cada versão registra sua autoria. Versões publicadas permanecem imutáveis; mudança de conteúdo exige nova versão. System Admin não recebe permissão de autoria automaticamente.
- Boundary: a regra fecha governança sem escolher tabelas, grants físicos, workflow/nome de estados ou forma de recuperação de autoria. A primeira versão precisa de autor explicitamente designado.
- Why it matters: isolamento por Template e controle de autoria; impedir que admin ou usuário autorizado em outro Template obtenha acesso implícito.
- Decision (2026-11-02): se o autor se tornar inelegível, a autoria não é transferida automaticamente. A gestão fica suspensa até uma operação explícita e auditada de recuperação por System Admin autorizado. A recuperação muda somente a designação de autoria; o System Admin não ganha acesso à biblioteca privada nem passa a administrar conteúdo pelo papel administrativo.
- Boundary: não é exigida aprovação editorial externa. A recuperação precisa preservar autoria histórica das versões e registrar ator, alvo, momento e motivo conforme o contrato de auditoria aplicável.
- Status: RESOLVED para governança e contingência de autoria.

## DECISION-063 — Primeiro Template vazio de Individualidades

- Context: resposta explícita do usuário em 2026-10-28 durante o fechamento do RQ-005.
- Decision: a primeira versão oficial cria ficha em branco com XP 0, sete atributos em 1 e 25 PT recebidos; escolhas permanecem pendentes. Não copiar personagem modelo nem os exemplos de Akira.
- Source: edição atual fornecida pelo usuário, seções 2.1–2.2 e 3.1–3.2, pp. 6 e 14; confirmação direta de produto.
- Boundary: não distribuir atributos adicionais, escolher opções, aplicar efeitos, conceder equipamento ou executar CALCs ainda não validados. Dados não informados permanecem null; o dicionário está em [SHEET_CREATION_CONTRACT](core/SHEET_CREATION_CONTRACT.md).
- Status: RESOLVED para o primeiro Template vazio; catálogos/edição posteriores continuam em RQs próprios.

## Fechamento parcial de DECISION-021 — 2026-10-28

O usuário escolheu **atualização automática** do conteúdo oficial incorporado à Sheet. O vínculo acompanha a versão corrente publicada, preservando dados operacionais da instância. Publicação administrativa e consulta de versões antigas do catálogo ainda não são fechadas por esta resposta. Conteúdo privado permanece snapshot independente; DECISION-037 não autoriza sincronizá-lo automaticamente. Contrato em docs/systems/individualidades/CONTENT_CATALOGS.md e RQ-007.

O usuário também autorizou saldo negativo de PT na confirmação de treinamento para ajuste da mesa. Criar opção privada e pré-selecionar não constitui compra; confirmação idempotente registra um único gasto.

## DECISION-064 — Automação limitada das Modificações

Scope: SYSTEM/INDIVIDUALIDADES. Status: DECISION-REQUIRED para automações futuras; não bloqueia o editor manual autorizado em RQ-014.

A implementação anterior não contém cálculo estruturado de potência/DP, dimensões por Arquétipo, mobilidade/interceptação, condições ou classificação de Limitações/Aprimoramentos. Esses efeitos conservam registros editáveis e indicação contextual do cálculo ausente. Não extrair efeitos da prosa, conceder bônus livres ou debitar PT. Alcance usa apenas valor numérico ou avaliador já existente; Pessoal/Toque e texto não interpretável continuam manuais. Ataque/CD reutilizam as mesmas saídas da Individualidade. A seleção explícita de Precisão determina apenas +2 no Ataque ou +1 na CD.

Fora desta execução: resolução de ações/reações, condições, dano e Intensidade; validação humana de relação de Qualidade; cálculo de capacidade concedida pela mesa. Fonte: pedido explícito e comentários MD-01 em PENPOT-253–261; livro atual §4.9 pp.57–59.

## Atualização de DECISION-064 — MD-02

RQ-015 fecha o recorte de referências e apresentação calculada autorizado na MD-02 (CALC-126–128). Não fecha executor de combate, interpretação da Base/prosa, condições, ataques normais estruturados, bônus externos ou capacidades particulares. Universal final floor reafirmado explicitamente pelo usuário em 31/10/2026: não usar ceil da RD nem preservar frações de metro.

## DECISION-065 — Ordem de PI adicional com Eficiência

Scope: SYSTEM/INDIVIDUALIDADES. Status: DECISION-REQUIRED. O texto consultado define adicionais e pisos de Eficiência, mas a ordem dessa combinação não está fechada na especificação. RQ-015 exige registrar os três custos manualmente com origem quando coexistem; sem fórmula inventada. Trabalho independente segue. Também permanece manual a expressão de dano normal de arma/golpe: o inventário atual não tem essa fonte estruturada. Nenhuma dedução pelo nome ou descrição de equipamento.

## DECISION-066 — Compromissos de PI das Técnicas

Scope: SYSTEM/INDIVIDUALIDADES. Decisão explícita do usuário em 2026-11-01: Técnicas não Passivas com pagamento Reserva têm toggle ativo/inativo e, quando ativas, somam seu custo Básico a PI Reservado; Passiva em modo Reserva soma automaticamente seu custo Básico a PI Reservado. O PI Máximo em Jogo desconta o total de PI Reservado. O ajuste manual de PI Reservado existente permanece e integra o total. Custos são os derivados/ajustados pelo cálculo existente; nenhum custo novo é criado.

Fonte: Livro atual §4.13; confirmação do usuário. RQ-020 registra aplicação e limites. Status: RESOLVED.

## DECISION-067 — Registro de duração Permanente

Scope: SYSTEM/INDIVIDUALIDADES. Decisão explícita do usuário em 2026-11-01: incluir Permanente entre as durações selecionáveis de uma Técnica. O seletor e a ficha armazenam/exibem o valor, sem inferir comportamento de encerramento, custo, ativação ou pagamento ausentes no Livro atual.

Status: RESOLVED para a opção de registro; sem ampliar a mecânica do Livro.

## DECISION-068 — Origem do conteúdo de uma nova versão de Template

Scope: CORE/CROSS-CUTTING; SPEC-008. Ao criar uma versão, o conteúdo inicial deve ser copiado de uma versão publicada escolhida pelo autor, copiado da versão mais recente elegível, ou iniciado vazio? A publicação anterior permanece imutável em qualquer opção.

Decision (2026-11-02): o autor escolhe uma versão publicada para copiar como base de um rascunho independente. Nenhuma edição do rascunho altera a versão-base ou Sheets existentes.

Status: RESOLVED.

## DECISION-069 — Identificador/rotulagem de TemplateVersion

Scope: CORE/CROSS-CUTTING; SPEC-008/012. Quem atribui o rótulo visível e qual formato/ordenação deve ser usado? O ID interno e a autoria continuam confiáveis no servidor; o rótulo não pode substituir o identificador imutável.

Decision (2026-11-02): o sistema atribui por Template um inteiro sequencial (`1`, `2`, `3`...) na publicação. Rascunhos aparecem como “Rascunho” sem rótulo publicado; ordenação numérica; rótulos publicados não são reutilizados após retirada. SemVer está fora deste recorte.

Status: RESOLVED.

## DECISION-070 — Elegibilidade e busca do destinatário de grant de Template

Scope: CORE; SPEC-008/014/016. Um autor pode conceder a conta desativada/revogada ou não provisionada? Como localizar um `user_id` sem revelar se emails arbitrários existem?

Decision (2026-11-02): somente conta existente, ativa e autorizada à plataforma pode receber grant. O autor informa email completo; não há autocomplete/diretório. Resposta é indistinguível para conta inexistente, inativa ou não autorizada. O serviço revalida a elegibilidade no momento da mutação e limita consultas; a auditoria registra apenas mutações concluídas, conforme CORE-AUDIT-001. Grant não convida, provisiona ou ativa conta.

Status: RESOLVED.

## DECISION-071 — Elegibilidade e disponibilidade de versões publicadas

- Scope: CORE/CROSS-CUTTING; SPEC-008.
- Decision (2026-11-02): todas as versões publicadas e não retiradas podem originar novas Sheets; o autor designado escolhe explicitamente qual versão mostra o estado “Atual”; retirada é terminal e não pode ser desfeita nem republicada.
- Context: DECISION-036 exige preservar a proveniência de Sheets existentes; DECISION-069 define rótulo sequencial e não reutilizável.
- Why it matters: determina a seleção de versão na criação e evita que “Atual” seja inferido pelo maior rótulo ou que retirada altere referências existentes.
- Status: RESOLVED.

## DECISION-072 — Quantidade de rascunhos simultâneos por Template

- Scope: CORE/CROSS-CUTTING; SPEC-008.
- Decision (2026-11-02): o autor pode manter vários rascunhos simultâneos por Template; cada rascunho tem ID próprio e publica de forma serializada para receber o próximo rótulo sequencial.
- Context: DECISION-068 define cópia-base independente; DECISION-069 atribui rótulo apenas na publicação.
- Why it matters: afeta descoberta/abandono de rascunhos, colisões de edição e concorrência da publicação.
- Status: RESOLVED. Estratégia concreta de concorrência e detecção de edição perdida é critério técnico do RQ.

## DECISION-073 — Edição do conteúdo do rascunho de Template

- Scope: CROSS-CUTTING/SYSTEM; RQ-024.
- Decision (2026-11-02): RQ-024 limita-se a grants e ciclo de versões. Um rascunho recebe uma cópia inalterada da definição publicada escolhida; não haverá editor do payload nesta entrega. A edição tipada fica para um RQ posterior de cada sistema, sem builder universal.
- Context: o Core governa autoria e proveniência, enquanto cada módulo conhece sua definição e validação de conteúdo.
- Why it matters: não criar um contrato de edição genérico antes da fronteira de conteúdo estar definida por sistema.
- Status: RESOLVED.

## DECISION-074 — Conteúdo editável em Template de Individualidades

- Scope: SYSTEM/INDIVIDUALIDADES; SPEC-008; proposta RQ-025.
- Question: quais dados o autor pode preparar no estado inicial de um Template?
- Context: DECISION-063 fixa o primeiro Template oficial vazio; o estado inicial atual não aceita escolhas ou registros.
- Options: (a) somente valores base configuráveis; (b) estado inicial tipado com escolhas e conteúdo selecionado pelos catálogos existentes; (c) editar campos/estrutura/layout.
- Current recommendation: (b), limitado a contratos e seletores tipados já existentes, mantendo regras, estrutura e defaults obrigatórios do sistema; sem configuração arbitrária de layout/campos.
- Why it matters: define payload, validação do módulo, impacto de catálogos e o que a prévia precisa reproduzir.
- Decision (2026-11-02): após ser apresentada a opção recomendada “ficha inicial preenchida com conteúdo selecionado”, o usuário respondeu “continue então”. Interpretação registrada: aprovada a opção (b), limitada aos dados e seletores tipados do módulo, sem alterar campos/layout/regras arbitrariamente.
- Status: RESOLVED. A matriz de campos e a proveniência permitida foram aprovadas e registradas em RQ-025; schema físico, controles finais e evidências permanecem no RQ de implementação. A opção (c) conflita com a fronteira aprovada contra builder universal.

## DECISION-075 — Criação de novas entidades Template

- Scope: CORE/CROSS-CUTTING; SPEC-008; proposta RQ-025.
- Question: quem pode criar uma nova entidade Template e designar seu autor?
- Context: DECISION-062 define o que o autor designado pode administrar, mas o fluxo atual cobre Templates já existentes e não define como novos Templates entram na plataforma.
- Options: (a) System Admin cria o Template e designa um autor elegível; (b) qualquer conta ativa autorizada cria e torna-se autora; (c) capacidade delegada explicitamente por System Admin.
- Decision (2026-11-02): somente System Admin pode criar uma entidade Template e designar seu autor. Essa ação não concede ao Admin acesso de uso nem autoria implícita; o autor designado administra versões e grants segundo DECISION-062.
- Why it matters: determina abuso/duplicação, governança de catálogo, auditoria e operação Core antes que um módulo possa editar versões.
- Status: RESOLVED para criação e designação de autoria. Elegibilidade da conta designada segue as regras de conta ativa/acesso da plataforma.

## DECISION-076 — Base da primeira versão de um Template novo

- Scope: CROSS-CUTTING/SYSTEM; SPEC-008; proposta RQ-025.
- Question: de onde vem o conteúdo inicial de uma entidade Template recém-criada, antes de existir uma versão publicada que possa ser copiada?
- Context: RQ-024 define que rascunhos podem copiar uma versão publicada escolhida; DECISION-075 reserva criação do Template a System Admin. Um Template novo ainda não tem versão publicada.
- Options: (a) o módulo fornece uma definição inicial compilada e tipada para criar o primeiro rascunho; (b) System Admin escolhe outro Template/versão do mesmo sistema para copiar; (c) criação do Template e do primeiro draft ficam separadas e não há conteúdo inicial até o autor configurá-lo.
- Decision (2026-11-02): o usuário aprovou a opção (a): usar a definição inicial vazia, tipada e suportada pelo módulo; o autor designado personaliza o rascunho. Não copiar conteúdo entre sistemas nem criar personagem de demonstração.
- Why it matters: define bootstrap do ciclo de versões, compatibilidade do schema e o que a prévia apresenta antes da primeira publicação.
- Status: RESOLVED para a origem da primeira versão. Detalhes de transação/idempotência pertencem ao RQ-025 e não alteram esta decisão.

## DECISION-077 — Auditoria do conteúdo de drafts de Template

- Scope: CROSS-CUTTING/SYSTEM; RQ-025 e RQs futuros de autoria de Template.
- Question: quais mutações do conteúdo versionado geram auditoria, e qual dado pode ser retido?
- Context: o envelope aprovado para grants e recuperação de autoria cobre mutações concluídas, ator/alvo/operação/instante/motivo/resultado, 90 dias e leitura por operador autorizado. Ele não define auditoria para salvamento frequente de drafts nem retenção do conteúdo histórico.
- Options: (a) auditar somente operações de ciclo de vida, sem cada salvamento; (b) auditar cada salvamento concluído com metadados e referência/hash da revisão, sem payload ou texto narrativo; (c) auditar cada salvamento incluindo o payload completo.
- Current recommendation: (b), sem exigir motivo em cada autosave; manter payload fora do log de auditoria. Definir separadamente retenção e leitura do histórico de draft, pois auditoria operacional e histórico editorial atendem a propósitos distintos.
- Decision (2026-11-02): o usuário escolheu a opção (b): cada salvamento concluído gera trilha com ator, versão, data e revisão/hash, sem copiar o payload para o log; histórico editorial do draft permanece uma política separada.
- Why it matters: drafts podem conter dados narrativos ou referências de campanha; o log não deve duplicar conteúdo sem necessidade, mas conflitos e publicação precisam ser rastreáveis.
- Status: RESOLVED para conteúdo do log de auditoria. Retenção/leitura do histórico editorial do draft continua como critério do RQ, separado dos logs operacionais.

## DECISION-078 — Histórico editorial e restauração de drafts de Template

- Scope: SYSTEM/INDIVIDUALIDADES, composto pelo ciclo de vida CORE; RQ-025.
- Question: como preservar e restaurar alterações do autor em conteúdo versionado?
- Context: salvamentos podem concorrer e precisam ser rastreáveis; o log de auditoria não guarda o payload. Versões publicadas são imutáveis e não podem ser sobrescritas.
- Decision (2026-11-02): manter revisões editoriais restauráveis durante a vida da versão, separadas do log operacional. Restaurar uma revisão nunca apaga nem reescreve revisões posteriores: em draft, cria nova revisão corrente; em versão publicada, a revisão escolhida só pode iniciar um novo draft independente, conforme o ciclo Core de versões.
- Boundary: histórico editorial mantém conteúdo e precisa de controle de leitura pelo autor designado, além de esquema/versionamento tipado do módulo. Não herda a retenção de 90 dias dos logs de auditoria. A política física de exclusão do histórico quando um draft é descartado pertence ao RQ.
- Status: RESOLVED para a experiência e a imutabilidade; exclusão física acompanha a retenção do draft e deve ser fechada no RQ.

## DECISION-079 — Descarte do histórico editorial de drafts de Template

- Scope: CROSS-CUTTING/SYSTEM; RQ-025 e autoria futura de Template.
- Question: quando o autor descarta um draft, o que acontece com sua definição e as revisões editoriais restauráveis?
- Context: DECISION-078 exige revisões restauráveis durante a vida da versão e separa esse payload do log operacional metadata-only.
- Decision (2026-11-02): ao descartar explicitamente um draft, eliminar atomicamente e de forma irrecuperável pela UI sua definição corrente e todas as revisões editoriais restauráveis. O descarte não remove versões publicadas/retiradas nem seus históricos. Logs operacionais permanecem separados, metadata-only e sujeitos à política própria; não reter payload pelo log.
- Why it matters: fecha o ciclo de vida do payload editorial e impede que drafts abandonados retenham conteúdo indefinidamente sem afetar versões já publicadas.
- Status: RESOLVED.
