# ADR-018 — Multi-RPG Platform Architecture

Status: Accepted — decisão explícita de produto, 2026-10-26.
Fonte: solicitação de adaptação multi-RPG, itens 1–42, registrada em [SOURCES](../SOURCES.md).
Scope: CROSS-CUTTING.

## Contexto

O produto hospedará fichas de múltiplos sistemas de RPG. Individualidades é o primeiro sistema oficialmente suportado. O modelo anterior misturava o arquivo colaborativo com o personagem do livro e tratava seu design como design geral do produto. O bootstrap técnico de RQ-002 já integrado em main é evidência histórica; esta decisão exige sua adequação antes da próxima etapa de bootstrap e não o reclassifica como funcionalidade multi-RPG concluída.

## Decisão

Separar Core Platform e módulos de sistema no mesmo monorepo, sem novo package por RPG inicialmente. `packages/domain/src/core` contém conceitos genéricos; `src/systems/individualidades` contém regras específicas. Ambos são TypeScript puro. Um módulo pode importar APIs públicas do Core; Core não importa módulos. Contratos seguem a mesma separação, sem domínio depender do transporte. Frontend e operações server-side compõem as APIs públicas necessárias.

O Core conhece `RpgSystem`, `Sheet`, `SheetMember`, `Template`, `TemplateVersion`, `SheetRevision`, snapshots, propriedade de conteúdo, acesso, compartilhamento, lixeira, autosave e offline. Não conhece atributos, PI/PT, Técnica, Talento ou Individualidade. O módulo define `sheet_type`, tipos de conteúdo, payloads, validações, cálculos aprovados e UI específicos.

`RpgSystem → Template → TemplateVersion → Sheet → SheetRevision / SheetSnapshot` expressa proveniência. Sheet preserva `system_id`, `template_id`, `template_version`. Templates, conteúdo oficial, conteúdo privado e snapshots carregam contexto de sistema consistente; nunca inserir conteúdo de outro sistema na ficha. `system_id` não concede permissão: allowlist, estado, membership e concessões permanecem centrais.

Um registry simples de metadados pode expor `RpgSystemDefinition { id, name }`. A composição web resolve `system_id` para um renderer compilado e específico. O registry de UI pertence à composição, não ao Core Domain. Servidor resolve separadamente o validador apropriado usando o sistema confiável da ficha/template; não aceita troca de sistema enviada pelo cliente. Sistema/versão sem suporte produz erro explícito, sem fallback para Individualidades.

Metadados genéricos de Sheet não recebem campos mecânicos. A estratégia física dos dados específicos fica aberta: comparar composição relacional, payload tipado/versionado e alternativas híbridas em DATA_MODEL/SPEC-015. Não adotar JSONB irrestrito nem criar tabelas de produto nesta decisão.

Compartilhamento, histórico e sincronização usam identidade/revisão da Sheet. O módulo pode descrever mudanças, mas não autorizar acesso nem criar mecanismo alternativo de revisão. Tipos de conteúdo pertencem a cada sistema, sem enum global acumulando todos os RPGs.

O livro e o Penpot existentes são fontes de `SYSTEM/INDIVIDUALIDADES`; regras de produto explícitas governam o Core. O futuro design APP SHELL / CORE PLATFORM é separado. Fontes históricas, nomes de arquivo e IDs antigos são preservados com aliases documentados; não alterar transcrições para aparentar uma origem multi-RPG.

## Consequências

- Novo RPG acrescenta módulo, contratos específicos, renderer e validação na composição; reutiliza acesso, Sheet e colaboração, sem editar o domínio de Individualidades.
- Há pequena complexidade adicional de organização e validação de consistência entre sistemas, compensada por isolamento de domínio.
- Checks futuros devem rejeitar imports Core → systems e validar isolamento cruzado de dados e permissões.
- ADR-002/006/007/008/010/011/012/014/017 continuam válidas; esta ADR especializa seus limites. Seus registros históricos não são reescritos.
- Nome comercial, renomeação de packages e estratégia física não são escolhidos por esta decisão; pendências em DECISION-057–060.

## Alternativas descartadas

Manter Individualidades como domínio central acoplaria novos RPGs. Universal sheet builder, DSL, SDK de plugins, marketplace, carregamento de código externo, microfrontend, microserviços, event bus e engine genérico não fazem parte da arquitetura aprovada.

## Critérios da adequação futura

RQ declara CORE, SYSTEM/INDIVIDUALIDADES ou CROSS-CUTTING; código usa APIs públicas com dependências direcionadas; criação e conteúdo mantêm sistema consistente; autorização e revisão são comuns; validação específica também ocorre no servidor. Implementação depende de RQ READY e não é autorizada por esta adaptação documental.
