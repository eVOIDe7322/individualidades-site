# Fluxos UX iniciais

Scope: CROSS-CUTTING. Fluxos gerais pertencem à plataforma; fluxos de personagem e campos do Penpot atual são exclusivos de Individualidades. Dashboard identifica sistema e filtra Todos/sistema; criação escolhe sistema/TemplateVersion compatível; biblioteca usa sistema; admin agrupa conteúdo oficial/templates/versões por sistema. São requisitos conceituais sem telas aprovadas.

Status: produto conhecido + intenção Penpot; sem telas implementadas.

Direção atual: [Core Design Architecture](CORE_UX_DESIGN_ARCHITECTURE.md). O protótipo REVIEW conecta Drive → sistema/template → editor; as cinco abas de Individualidades compartilham a mesma Sheet. Painéis consultam sem sair da ficha, modais configuram/criam e páginas são áreas de trabalho. Histórico restaura por nova revisão, preservando as posteriores. Interações Penpot não autenticam nem persistem dados; permissões abertas continuam gates próprios.

| Fluxo | Origem | Resultado / pendência |
| --- | --- | --- |
| Admin autoriza email → autenticação → verificação backend | AUTH-001, ACCESS-001 | Negar não autorizado; provisionamento/primeiro admin pendentes |
| Template versionado → criar ficha | TEMPLATE-001–003 | Preservar origem; sem duplicar ficha comum |
| Navegar cinco abas | UX-001, PENPOT-001/004 | Mesmo personagem e estado de especialização |
| Catálogo → prévia → confirmar | PENPOT-155–160 | Preservar busca/contexto; Modificações têm inclusão imediata |
| Criar privado → voltar ao catálogo → selecionar | UX-004 | Cadastro não compra/usa/adquire |
| Nova Técnica → quatro etapas → validar → salvar | UX-008 | Rascunho único; não paga PI ao cadastrar |
| Adicionar/editar/encerrar condição | UX-005, PENPOT-176–178 | Atua em registro, sem substituir lista nem catálogo |
| Editar → dirty → autosave/queue → sincronização | SAVE-001–004 | Ordem e revisão; conflito não sobrescreve |
| Compartilhar ficha → gerir membros autorizados | CORE-SHARE-005/006; RQ-022 | Acesso exige conta ativa autorizada e membership explícita; links fora do escopo atual (DECISION-017) |
| Excluir → lixeira → restaurar ou expirar | TRASH-001–004 | Permissões na lixeira pendentes |
| Exclusão permanente | TRASH-003/004 | Nome em CAPS exato e auditoria; servidor revalida |

Modais: foco contido e retornado, teclado, Esc cancela, clique externo desabilitado; rascunho ao avançar/voltar preservado. Erro junto ao campo e não só por cor.
Não reconstruir Identidade/Objetivo ou inputs removidos de versões antigas sem resolver decisões. Notas de campo em PENPOT_NOTES, com associação por board.
