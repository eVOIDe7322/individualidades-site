# Produto

Status: direção multi-RPG aprovada explicitamente em 2026-10-26; detalhamento funcional das SPECs continua DRAFT. [ADR-018](adr/ADR-018-multi-rpg-platform-architecture.md) registra a decisão.

Plataforma web para criação, edição, gerenciamento, compartilhamento e versionamento de fichas de RPG, inicialmente com suporte oficial ao sistema Individualidades.

## Core Platform

O Core oferece usuários, autenticação, allowlist, contas, sistemas suportados, fichas (Sheet), templates e suas versões, membros/permissões, compartilhamento, biblioteca privada, histórico, snapshots, lixeira, autosave, offline e administração. Uma Sheet pode representar personagem, NPC, criatura, veículo, organização ou outro tipo definido pelo módulo; o Core não presume personagem.

Cada Sheet preserva system_id, template_id e template_version. Um Template pertence a um RpgSystem, e cada versão pertence a esse Template. A criação ocorre por Template; fichas normais não são duplicáveis diretamente. Publicar nova versão não migra fichas existentes silenciosamente.

## Módulos de RPG

Cada sistema define regras, tipos de conteúdo, estrutura interna dos templates, dados da ficha, validações, cálculos aprovados, componentes e design. Individualidades é o primeiro módulo oficial, identificado por individualidades. Seu livro e Penpot são fontes desse módulo. O Core não conhece Força, PI/PT, Técnica, Talento, Individualidade ou Personalidade.

Sistemas futuros entram como módulos desenvolvidos no código; ainda não há outros sistemas implementados. A separação não inclui criador visual de sistemas, engine universal, DSL, marketplace ou runtime de plugins.

## Usuários e permissões

Pessoas autorizadas autenticam com Google OAuth ou email/senha; user_id identifica propriedade. Allowlist, estado da conta, permissão de IA e administração são independentes de sistema e de membership. ACTIVE/DISABLED/DELETED mantêm as regras existentes, sem redefinir remoção definitiva de conta.

Sheets suportam múltiplos Owners, Editors e Viewers. Owner edita/exclui, Editor edita/não exclui, Viewer consulta. Administração não concede ownership. O compartilhamento ativo é por membership de contas existentes e autorizadas. Links de compartilhamento e sessões derivadas de links estão fora do escopo atual; acesso sem membership é negado. Histórico de alterações da ficha pode ser consultado por Editor/Owner; auditoria administrativa tem escopo próprio ainda aberto.

## Conteúdo e versões

Conteúdo oficial pertence a um sistema; conteúdo personalizado pertence exclusivamente ao criador e a um sistema. Tipos como talent, technique e equipment são de Individualidades, sem enum global. A biblioteca e as opções de inserção respeitam system_id. Conteúdo de um sistema nunca é opção para ficha de outro.

Adicionar conteúdo privado gera SheetContentSnapshot no escopo da Sheet. Quem acessa a ficha vê a instância autorizada, sem acesso à biblioteca original. Alterações da origem não se propagam silenciosamente. O módulo valida o conteúdo; o Core mantém identidade, origem, sistema, propriedade e autorização.

## Histórico, salvamento e lixeira

Autosave a cada 10 s enquanto dirty, fila durável IndexedDB e detecção de revisão/conflito continuam requisitos do Core. Os módulos fornecem dados/validações; o Core preserva alterações, ordem, identidade e revisão. Histórico atribui autor e timestamp, com retenção aproximada de 30 dias e detalhe ainda em SPEC-012. Módulos podem fornecer descrições específicas de alterações. Lixeira por 30 dias e confirmação de exclusão permanente permanecem conforme regras existentes.

## Experiência prevista

Dashboard lista Sheets de diferentes RPGs, identifica o sistema e permite filtrar Todos ou um sistema. Biblioteca privada tem contexto de sistema. Templates são escolhidos dentro de um sistema. Admin organiza usuários/allowlist e, por sistema, templates, versões e conteúdo oficial; os editores internos são específicos do módulo. Nenhuma dessas telas está implementada ou visualmente aprovada por este documento.

Penpot legado: RPG System Individualidades / Sheet UI Character Sheet. A nova página CORE PLATFORM / APP SHELL contém propostas REVIEW para dashboard, templates, library, trash, sharing, admin, settings, login/recuperação e shell do editor. [Direção e relatório](CORE_UX_DESIGN_ARCHITECTURE.md). Comentários são fonte formal no próprio escopo; criar proposta não significa aprovação visual final.

## Fase e próximo passo

Esta entrega adapta arquitetura e documentação. RQ-002 técnico já foi integrado em main; esse fato permanece histórico e não comprova a nova arquitetura. Antes da próxima etapa, adequar o bootstrap ao [prompt AI First multi-RPG](BOOTSTRAP_AI_FIRST_PROMPT.md). Nenhuma funcionalidade final, SQL de produto, UI inferida ou novo RPG é autorizado agora.

O primeiro recorte funcional continua candidato: acesso CORE, escolha de sistema/template/versionamento e criação de Sheet, com dados de personagem de Individualidades somente no módulo. Nome/campanha/nível/atributos do protótipo não se tornam campos universais. Gates e escopo de release permanecem nas SPECs; IA paga fica fora da fase inicial. LOCAL e PRODUCTION continuam separados, staging opcional e hosting SPA ainda pendente.
