# RQ-008 — Edição administrativa de habilidades oficiais

Scope: CROSS-CUTTING. Status: REVIEW. Branch: rq/008-official-abilities.

Pedido explícito: System Admin, independentemente de membership em ficha, pode editar habilidades do livro e atualizar sua apresentação para todos os jogadores. Dependências: RQ-007, ADR-018, CORE-CONTENT-006/008, CONTENT-002/003 e papel persistido do RQ-003. O livro atual e os resumos Penpot já conferidos permanecem origem; alterações administrativas geram versão própria, sem reescrever fontes históricas.

## Critérios fechados

- Habilidades básicas e escolhíveis de Individualidades têm definição oficial persistida. As 18 básicas atuais são semeadas a partir dos textos já apresentados, mantendo especialização e níveis 1/3/5/7/9/12.
- Página administrativa independente da Sheet; só conta ativa/allowlist vigente com is_system_admin persistido consulta e publica. Owner/Editor de Sheet não é administrador de catálogo. Não promover usuários automaticamente. Uma concessão local posterior, autorizada explicitamente pelo usuário, é registrada separadamente.
- Editar nome, descrição, requisitos/referência e parâmetros textuais de uso; tipo, identidade, sistema e proveniência original permanecem. Nas básicas, níveis/especialização permanecem estruturais e preservados. Não interpretar textos como efeitos automáticos.
- Publicar valida versão esperada, serializa concorrência, incrementa versão e grava antes/depois/autor/data/comando atomicamente. Retry não duplica publicação; conflito preserva rascunho. Sem DML direto pelo browser.
- Fichas com referência oficial resolvem a versão atual. Básicas automáticas consultam o catálogo por especialização; o renderer mantém fallback legado enquanto a resposta antiga não possui esse campo. Atualização por polling/foco sem sobrescrever rascunhos locais. Dados operacionais e revisões da Sheet não são reescritos por publicação.
- Snapshots personalizados continuam independentes. Admin de catálogo não recebe acesso a Sheets sem membership nem às bibliotecas privadas dos outros usuários. Admin pode publicar sem ter uma Sheet.
- Remoção de cargo/allowlist/conta invalida a publicação inclusive em retry. Permissões, grants/RLS, casos negativos e atualização entre dois jogadores serão testados em fixture isolada; aplicar migration só LOCAL sem reset do banco de uso.

## Limites

Sem concessão de cargos, editor do PDF, criação/exclusão de habilidades oficiais, restauração de versões, autorização implícita de Sheets ou engine de efeitos. Esta etapa não implementa publicação de equipamentos/Técnicas/templates nem painel administrativo completo. UI reutiliza o shell neutro existente e formulário do módulo; não constitui baseline visual aprovada no Penpot.

## Entrega local

[Evidência](../sources/rq008-delivery-2026-10-28.json): 99 habilidades oficiais (18 básicas + 81 escolhíveis), 157 asserções pgTAP, 11 jornadas Chromium, 58 testes Node e 19 web. Tipos/lint/build/fronteiras, Edge isolado sem rede, convergência declarativa e advisor de segurança local sem achados warn/error. Publicação testada por System Admin sem membership; dois jogadores receberam atualizações; snapshots privados, campos operacionais, idempotência e negativas de autorização preservados.

Migration aplicada somente LOCAL, sem reset, preservando usuários/Sheets/Vault/cargos na aplicação. Como não havia System Admin local, o usuário autorizou separadamente conceder o cargo à conta aprovada; função operacional auditada foi usada e acesso efetivo verificado. Nenhuma concessão remota ou implícita pela propriedade de Sheet.

Interface em /admin/official-abilities, acessível pela navegação do workspace e menu Arquivo do editor para System Admin. Capturas foram inspecionadas; não são baseline visual aprovada. Sem commit/deploy.
