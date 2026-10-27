# Prompt-mãe de bootstrap AI First — plataforma multi-RPG

Status: contrato técnico aplicado pelo RQ-004, com evidências e limites registrados no próprio RQ. Scope: CROSS-CUTTING. Fonte: mudança explícita de 2026-10-26 e [ADR-018](adr/ADR-018-multi-rpg-platform-architecture.md). Este prompt permanece referência para revisar o recorte, sem autorização de funcionalidades finais.

Este arquivo consolida o prompt esperado no repositório; não havia outro arquivo de prompt-mãe versionado localizado. O plano anterior e o RQ-002 integrado são entradas preservadas. Ao usar este prompt, reconciliar o que já existe em main com o delta; não assumir que o bootstrap técnico precisa começar do zero.

## Prompt para a próxima execução

Você está preparando o bootstrap técnico de uma plataforma web multi-RPG. Individualidades é somente o primeiro módulo oficial. Execute o trabalho técnico autorizado pelo RQ READY; antes disso, prepare/revise esse RQ e seus critérios com base no delta real da base existente. Não comece funcionalidades finais nem copie o runtime de um worktree sobre alterações documentais.

1. Leia AGENTS, README, PRODUCT, ARCHITECTURE, DOMAIN_MODEL, DATA_MODEL, BUSINESS_RULES, ADR-018, SPEC roadmap e RQs. Inspecione main/RQ-002, branch, alterações locais e lockfile. Preserve trabalho existente. Separe entregas históricas das mudanças necessárias; não declare bootstrap multi-RPG validado por uma suíte anterior.
2. Declare Scope CROSS-CUTTING e identifique Core, módulo e composição em cada critério do RQ. Use branch rq/NNN-slug; nunca desenvolva diretamente em main. Nenhum commit, push ou deploy implícito.
3. Mantenha apps/web, packages/domain, packages/contracts, packages/database-types e supabase. Não crie package por RPG ou apps/api. Domain puro em src/core e src/systems/individualidades. Contracts com envelopes genéricos e payloads específicos; tipos DB exclusivamente gerados.
4. Use Sheet, SheetMember, SheetRevision, sheet_id e sheet_revision para o recurso colaborativo. Character só é conceito/tipo do módulo. Preserve aliases e evidências históricas. Não renomeie marca, packages, repo, volumes ou projeto Supabase sem resolver DECISION-060.
5. Configure fronteiras que rejeitem imports diretos ou reexports de systems no Core, além de React/DOM/Supabase no domain e ciclos entre features. Módulos usam APIs públicas do Core; transporte não é dependência do domínio. Exports públicos não podem reintroduzir dependência circular pelo barrel raiz.
6. Prepare src/app para composição estática de sistemas compilados, com fronteira de metadados mínima id/name. Renderer React é da composição web; validador específico de domínio é resolvido pela composição do servidor. Não crie registry com dezenas de extensões futuras, UI funcional ou APIs fictícias só para completar diretórios.
7. Features gerais ficam em authentication/dashboard/sheets/templates/sharing/permissions/history/trash/library/settings/admin conforme uso. Sheet UI/equipment/techniques/talents/quirks/progression de Individualidades vivem em features/systems/individualidades. Não promova regra/editor específico para shared/ui.
8. Mantenha React/Vite/TypeScript strict/pnpm e demais decisões aceitas. Reutilize versões instaladas compatíveis quando apropriado; verifique documentação oficial atual antes de instalar/alterar APIs. Dependência precisa de uso no RQ e lockfile atualizado pelo gerenciador. Não instalar bibliotecas de builder/plugins/DSL.
9. Preserve system_id + template_id + template_version como invariantes esperados de criação. OfficialContent e CustomContent têm sistema; privado tem criador; SheetContentSnapshot exige mesmo sistema e não expõe biblioteca original. Não implementar schema/contratos funcionais incompletos enquanto o RQ não os autorizar.
10. Supabase LOCAL exclusivamente sintético. Sem SQL de produto, sem alteração de produção e sem tipos DB manuais. Dados específicos aguardam DECISION-057; opções estão mapeadas, nenhuma selecionada. Composição server-side precisa provar imports de APIs públicas Core/systems no runtime real apenas no limite necessário ao RQ técnico; nunca transportar renderer React para Edge.
11. Autosave/offline/history/sharing são Core. Não implementar seus fluxos finais neste bootstrap. O futuro protocolo deve validar conta, membership/concessão, sistema/versão e revisão antes da escrita e evitar perda de alterações; não resolver integração multi-RPG com payload JSON aberto.
12. O shell técnico permitido pelo RQ não é UI final. Penpot separa Individualidades / Character Sheet da nova página CORE PLATFORM / APP SHELL, cujo design está REVIEW. Verificar comentários pertinentes antes de implementar qualquer tela; nenhum board REVIEW é baseline aprovada. Livro e CALCs são do módulo e não autorizam automação antecipada.
13. Rode os checks reais pertinentes: documentação, lint/typecheck, fronteiras de imports e runtime/build necessários ao RQ; instalação congelada/CI conforme base existente. Inclua casos negativos úteis de importação e evite testes que apenas repetem configuração. Nenhuma prova de banco, UI, RPG ou E2E inexistente pode ser apresentada como aprovada. Segundo sistema sintético só como fixture de negação se necessário, nunca novo módulo de produto.
14. Entregue delta aplicado, árvore real vs planejada, dependências verificadas, comandos/evidências, decisões abertas e próximo RQ. Não declare funcionalidades finais, segundo RPG ou compatibilidade histórica demonstrados quando só houver fronteiras técnicas.

## Aceite esperado do RQ técnico

- Artefatos existentes conciliados, sem reverter trabalho alheio nem repetir bootstrap às cegas.
- Imports Core → systems e domínio → UI/backend proibidos por checks verificáveis, inclusive reexports.
- Separação de domain/contracts/frontend documentada e demonstrada somente no escopo técnico autorizado.
- Nenhuma mecânica de Individualidades no Core ou feature global de equipamento/Técnica.
- Geração de tipos, pipeline e ambiente reproduzíveis nos limites realmente implementados; nenhum teste em produção.
- Pendências de armazenamento, versões, ciclo administrativo e marca continuam visíveis; nenhuma escolha implícita de JSONB universal.

Se um critério exigir funcionalidade final ou uma decisão de produto aberta, registrar o gate e continuar os critérios técnicos independentes. O resultado desta adaptação é o contrato do próximo trabalho, não a autorização para executar todas as capacidades do produto.
