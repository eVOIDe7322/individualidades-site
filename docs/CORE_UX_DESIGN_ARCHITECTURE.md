# Core Platform — Design Architecture

Atualização de 2026-10-27: o usuário aprovou as propostas visuais atualmente apresentadas no Core App Shell e nas fichas de Individualidades, incluindo os viewports propostos em DECISION-015/016. Os boards 30/31 tiveram aceite inicial de visual desktop 1440×960; o aceite posterior cobre os demais designs existentes. Não aprova estados não desenhados, mobile completo, acessibilidade comprovada, operação de backend ou baseline de regressão. Comentários de comportamento permanecem fontes formais e não foram resolvidos pela aprovação visual. O Core tem 56 boards após os seis boards Auth (14–19); contagens abaixo descrevem a entrega original de 50. [Evidência adicional](sources/access-design-readiness-2026-10-26.json).

Scope: CROSS-CUTTING. Direção de UX fornecida explicitamente pelo usuário em 2026-10-26 (itens 1–53 e instrução adicional de nova página). Estado visual: propostas existentes aprovadas em 2026-10-27; não é aceite de implementação ou baseline pixel-perfect.

## 1. Current Penpot State

Inspeção MCP antes de editar: arquivo Novo arquivo 2, db879e1e-2a0e-810a-8008-d4337802dd47, revisão 249. Sete páginas: Sandbox, Foundations, Components, Page Templates, Experiments, Approved Pages e Assets. Contagens: 84 boards de nível superior (1 Foundations, 2 Components, 9 Page Templates e 72 Experiments), 32 componentes locais, zero cores/typographies/tokens registrados na biblioteca pela API. Approved Pages estava vazia. Não havia design de login ou shell geral.

A intervenção foi aditiva na nova página [CORE PLATFORM / APP SHELL](https://design.penpot.app/#/workspace?team-id=8af72ccb-2daf-802c-8008-d373475639b9&file-id=db879e1e-2a0e-810a-8008-d4337802dd47&page-id=ef0556d9-3493-80a9-8008-d9db5e373f65&layout=layers), no mesmo arquivo. Nenhum frame/comentário existente foi movido, apagado, renomeado ou redesenhado. [Inventário e verificações](sources/core-platform-design-architecture-2026-10-26.json).

## 2. Existing Individualidades Design

Página de origem: 04 — Experiments, ebd0af5f-910d-80f4-8008-d45c69a7c160. Ficha Geral: 1078c1b9-eb75-8020-8008-d56a0759c8bb (1280 × 1920); equipamentos: seletor 1078c1b9-eb75-8020-8008-d57066ac192c (1040 × 848). Ambos foram exportados e inspecionados visualmente. Identidade editorial: masthead preto, papel quente, tipografia condensada, divisões fortes e ferrugem para entradas. Preservar essa identidade no módulo.

Navegação confirmada nos comentários: Ficha Geral, Individualidade, Talentos e Habilidades, Técnicas, Evolução/Equipamento. As três especializações são variantes da mesma ficha. Não inventar aba Sessão ou substituir os nomes pelos exemplos do pedido. O shell propõe renderizar as páginas em abas inferiores; a navegação superior do material legado fica preservada na origem e requer adaptação futura explícita para evitar duas barras ativas.

## 3. Existing Comments Summary

180 threads ao vivo em 52 boards, incluindo cinco resolvidas (27, 29–32). Todas foram carregadas; conteúdo relevante à navegação, seletores, criação e identidade foi lido antes de propor integração. Transcrições originais continuam em PENPOT_NOTES e JSON de origem.

| Comentários | Classificação | Consequência |
| --- | --- | --- |
| PENPOT-001/004/018/051/071 | Comportamento e intenção UX | Mesma ficha/estado entre abas e atalhos; não duplicar dados/especialização |
| PENPOT-002 | Regra e exceção histórica | Nome/campanha compartilhados; não restaurar Identidade/Objetivo removidos |
| PENPOT-077/082/084 | Comportamento de consulta/criação | Detalhes e criação específicos do RPG; rascunho único entre etapas |
| PENPOT-089/104/159 | Regra e intenção UX | Criar privado não adquire/compra; voltar ao seletor preservando contexto |
| PENPOT-101/155/156/157/158 | Estado e comportamento | Busca/filtros/prévia preservados; seleção explícita, sem catálogo inventado |
| PENPOT-114/161 | Exceção | Modificações têm inclusão imediata; não generalizar confirmação de todos os seletores |
| PENPOT-160/163 | Regra de interação | Esc/Cancelar; foco contido e devolvido; clique externo não fecha o modal do módulo |
| PENPOT-162 | Intenção visual e semântica | Lápis/ferrugem manual, seta seleção e leitura vinculada não se confundem |
| PENPOT-027/029/030/031/032 | Estado histórico resolvido | Campos retirados não voltam por causa de novos shells |

Valores de Akira, opções e protótipos de busca são placeholders/amostras, sem persistência ou cálculos reais. Novo shell não aprova automação. A mudança de localização visual das abas vem da nova direção explícita do usuário, sem apagar a evidência anterior. Novos comentários Core ficam exclusivamente na página nova, sem menções/notificações a outros usuários.

## 4. Core Platform Pages Required

Uma página Penpot exclusiva contém seções por boards: Foundations, Core Components, Login/recuperação/acesso negado, Drive Shell, Home, Minhas fichas (lista/grid), Compartilhadas comigo, Recentes, Favoritas, Busca, criação por sistema/template, Templates, Minha biblioteca, Lixeira, Configurações, Editor Shell, painéis, Sharing, History, Admin e Global States. Não renumerar as páginas antigas.

Frames representam estados/jornadas com fixtures, não operações implementadas. Outros RPGs só aparecem como possibilidades futuras, não opções de criação funcionais. Nenhuma ficha normal oferece Duplicar.

## 5. Proposed Navigation

Sidebar: + Nova ficha; Início; Minhas fichas; Compartilhadas comigo; Templates; Minha biblioteca; Recentes; Favoritas; Lixeira; Configurações. Admin separado e visível somente com permissão: Usuários, Allowlist, Sistemas, Conteúdo oficial, Templates. Ao abrir ficha, trocar Drive Shell por Editor Shell; Voltar retorna à lista/contexto anterior. Favorito é individual ao usuário; persistência e ordenação precisam de RQ.

Criação: sistema disponível → template publicado/versão elegível → nome e confirmação → editor. Revisar proveniência sem exigir que a pessoa entenda IDs. Busca atravessa apenas recursos autorizados e apresenta categoria/sistema; não revela biblioteca privada alheia.

## 6. Drive Shell Structure

Cabeçalho compacto com identificação descritiva da plataforma (marca ainda aberta), busca global e avatar. Sidebar 224 px na proposta desktop; conteúdo com listas densas e cards só para acesso rápido/previews. Lista: nome, sistema, modificado e proprietários (plural). Tabela tem seleção/foco/hover; menu contextual mantém ações conforme papel. Grid usa mesma semântica e não esconde sistema ou estado de save.

## 7. Editor Shell Structure

Top bar: voltar, ícone do sistema, nome editável, favorito, sistema/template/versão, save, histórico, compartilhar e avatar. Presença é FUTURE, sem inventar colaboração em tempo real já disponível. Toolbar oferece Arquivo/Editar/Visualizar e slots de ações do módulo. Conteúdo central pertence ao RPG. Abas inferiores são renderizadas pelo Core a partir do Template e mantêm a mesma ficha.

Integração visual usa referência da ficha original preservada, sem redesenhar suas mecânicas. A demonstração poderá usar export da fonte como preview; isso não transforma o módulo em UI editável dentro do protótipo. Tratar a navegação legada duplicada explicitamente no handoff.

## 8. Side Panel Structure

Rail recolhido com Histórico, Biblioteca, Detalhes e Compartilhamento; Comentários aparece como FUTURE não interativo. Painel aberto 320–360 px, com título/fechar e rolagem própria. Fechar preserva contexto da ficha. Painel consulta; modal cria/edita/configura; página é área de trabalho. Esse princípio não reescreve exceções existentes de seletores do módulo.

Histórico: data/hora/autor/resumo, ver versão, restaurar. A nova direção fecha que restaurar cria nova revisão e preserva revisões posteriores; autoridade para restaurar, frequência e retenção exata continuam pendentes. Leitura é Editor/Owner. Biblioteca: Todos/Oficial/Meus no sistema corrente; criar personalizado abre editor do RPG; snapshot da ficha não concede acesso à biblioteca de origem. Detalhes mostra sistema/template/versão/proprietários sem expor dados privados de terceiros.

## 9. Component Inventory

Core: Button (primary/secondary/ghost/destructive/disabled/focus), IconButton, Input (normal/focus/error), Search, Select, Dropdown, Tooltip, Tabs, Dialog, Popover, SidePanel, Table/FileRow, Card/FileCard, Breadcrumb, Avatar, PermissionSelector, StatusIndicator, Skeleton e Toast. Separar nomes de biblioteca por path Core/..., sem renomear os 32 componentes existentes do sistema.

Editores Equipment/Technique/Talent são do módulo. Podem ser usados em contexto oficial ou privado sem compartilhar autorização. Reutilização estrutural não concede privilégio nem promove aparência editorial para o Core.

## 10. Foundations

Proposta visual aprovada em 2026-10-27: superfícies neutras claras/quentes, texto grafite, bordas suaves, ação verde-petróleo discreta e accent ferrugem somente em identificação do sistema. IBM Plex Sans (disponível no arquivo) em 400/500/600; escala 12/14/16/20/24/32. Spacing 4/8/12/16/24/32/48; radius 4/6, avatar circular; borda 1; sombra restrita a sobreposição. Ícones lineares próprios em grade 24, com nome acessível/tooltip. Extração dos valores para tokens de produção e licenças/carregamento de fonte precisam ser verificados no handoff.

Motion proposto 120 ms feedback/180 ms painel e alternativa reduced motion sem deslocamento. Layers: base 0, sticky 10, rail/panel 20, menu 30, dialog scrim 40/dialog 50, toast 60, tooltip 70. São papéis conceituais, sem CSS final. Foco de 2 px com afastamento, texto e ícone além de cor para estado. Checar contraste das combinações propostas; não alegar auditoria assistiva de aplicação inexistente.

## 11. RPG/Core Boundaries

Core controla navegação, permissões, compartilhamento, histórico, auth, lixeira e indicadores de persistência. RPG controla conteúdo central, suas ações contextualizadas, modal específico e identidade visual. Accent do RPG é metadado visual discreto no shell; não retematiza controles globais. Nada de Google branding, cores oficiais copiadas, Material literal ou layout pixel-perfect de produtos Google.

## 12. Responsive Strategy

Viewports aprovados para o escopo atual: desktop 1440 × 960 (editor de integração 1600 × 1000), laptop 1280 × 800 e tablet landscape 1024 × 768. Sidebar compacta/recolhível; painel vira overlay no tablet para preservar largura de ficha; abas rolam horizontalmente com controle/foco. Reduzir colunas secundárias da lista sem perder nome/sistema/ações. Ficha pode exigir scroll interno na referência preservada; não alegar que foi redesenhada responsivamente. Mobile completo continua separado.

## 13. Accessibility Considerations

Contraste AA como objetivo, foco visível, hit target proposto 40 px desktop/44 px toque, labels persistentes, nome dos ícones, ordem de tabulação e retorno de foco. Dialog modal não é painel; foco contido, Escape/Cancelar e validação com erro de campo. Menus e tabs exigem navegação por teclado e semântica futura adequada. Estados de save discretos, sem anúncio repetitivo a cada tecla; error/offline perceptíveis por texto/ícone. Skeleton respeita reduced motion; permissões não usam só cor.

## 14. Open Design Decisions

- Marca, logotipo e nome público continuam em DECISION-060; usar identificação descritiva provisória.
- Aprovação visual das propostas atuais e viewports consta em DECISION-015/016/024. Extração verificável de tokens, acessibilidade e baseline determinística continuam pendentes.
- Acesso geral por link, allowlist/anônimo, autoridade de compartilhar/trocar papéis/último Owner e lixeira continuam em DECISION-001–005/017/023/035. Desenhar cenário restrito Owner; opção pública é PENDING, não um grant aprovado.
- Restauração não destrutiva foi decidida pelo usuário; quem restaura e demais detalhes de snapshot continuam em DECISION-008/SPEC-006.
- Conflito/offline/logout/troca de conta permanecem em DECISION-007/009/030/038. “Salvo neste dispositivo” só após persistência local confirmada; “Salvo” só após confirmação do servidor. Erro não pode aparentar sucesso.
- Comentários, presença e dados completos da busca são apenas preparação de design, sem liberação funcional. Configuração de notificações/marca/tema não pode ser inventada como capacidade aprovada.
- “Usado em” na biblioteca só mostra fichas autorizadas; não vazar nomes de fichas de terceiros por relação reversa.

## 15. Recommended Next Design Task

Usar os designs aprovados como referência ao preparar o RQ vertical de criação por Template. Antes de baseline visual, completar extração de tokens, reprodução de fonte/fixtures e critério de comparação; antes de implementar sharing/histórico, fechar as decisões de autorização correspondentes. A aprovação visual não é autorização para React, CSS final, banco ou API fora de RQ.

## Estado de execução

Análise registrada antes de criar a página. Foram estruturados 50 boards (mapa 00, Foundations 01–02, componentes 03–04, Auth 10–13, Drive 20–26, criação/templates/library/trash/settings/dialogs 30–36, editor/painéis/sharing/history 40–49, Admin 50–54, estados globais 60–63, responsividade 70–72, quatro páginas adicionais do módulo no shell 80 e confirmação de restauração 81). A aprovação visual de 2026-10-27 aplica-se às propostas existentes, sem tornar operáveis as demonstrações nem resolver comentários de produto.

Biblioteca criada: 31 componentes Core nativos, 16 cores, seis tipografias e 32 tokens em Core/Review. Os 32 componentes anteriores permanecem separados. Controles Core são editáveis; fichas e modais são referências raster da fonte preservada. O recorte da faixa de navegação superior ocorre apenas nas prévias, para demonstrar as abas inferiores sem duplicação; a fonte mantém a navegação original. A integração futura do módulo editável deve seguir explicitamente essa decisão.

Sete fluxos nomeados: Drive; Login e recuperação; Editor e cinco páginas; Administração; Laptop; Tablet; Acesso não autorizado. Foram conectadas 443 formas interativas, sem destinos fora da página Core. O grafo confirmou nove percursos principais, incluindo criação → editor, navegação para a quinta aba, histórico/restauração, recuperação e painel de tablet. Isso verifica conexões entre frames, não operações de aplicação. Nem todo campo/menu é operável. Botões de login, criação, busca, alterações de acesso e persistência são demonstrações visuais, sem operações reais.

Doze comentários novos (PENPOT-181–192) foram registrados exclusivamente na página Core; [transcrição](core/PENPOT_NOTES.md). Os 180 comentários originais foram comparados integralmente em texto, resolved e board e permaneceram idênticos. Os 72 boards de Experiments mantêm IDs, nomes, posições e dimensões. As sete páginas anteriores mantêm IDs/nomes e 84 boards. Não se trata de diff binário exaustivo de cada camada. A versão permanente “Before Core Platform / App Shell — 2026-10-26” foi salva antes da criação.

Revisão visual representativa: fonte Ficha Geral e seletor de equipamento, login, dashboard, editor com histórico, Admin, tablet overlay e Foundations. A validação nativa retornou zero erros e a checagem de textBounds não encontrou transbordamento. Contrastes medidos: texto/branco 14,56:1; secundário/branco 5,37:1; branco/ação 7,23:1; foco/branco 5,48:1; contorno/branco 3,73:1. Isso não constitui baseline aprovada ou teste assistivo de aplicação. [Evidência](sources/core-platform-design-architecture-2026-10-26.json).
