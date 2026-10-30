# Integração dos ajustes em main — 2026-10-29

Scope: CROSS-CUTTING. Autorização explícita do usuário: reunir todos os ajustes realizados e levá-los à branch main. Integração local; não autoriza push, deploy ou alteração de projeto Supabase remoto.

## Conteúdo

- Arquitetura/documentação multi-RPG e bootstrap (ADR-018, RQ-004).
- Acesso controlado e operação local (RQ-003), incluindo OAuth, revogação e monitor de retenção; limites hospedados permanecem documentados.
- Criação por Template, ficha interativa, perícias, autosave/revisões/histórico e catálogos privados/oficiais (RQ-005/006/007).
- Administração de habilidades, enfoques, expressões nas descrições e organização editorial de habilidades/talentos/treinamentos (RQ-008 a RQ-013).
- Livro atual, fontes históricas, arquivos de fonte tipográfica e respectivas licenças, testes e evidências necessários à reprodução.

## Preservação

Os arquivos de acesso já incorporados por snapshot em RQ-005 foram comparados com o checkout original. Alterações posteriores da ficha prevalecem sobre versões anteriores do mesmo arquivo; mudanças documentais independentes são conciliadas. A configuração OAuth local pendente da worktree main é preservada e conferida contra a configuração atual. Credenciais .env, caches, logs e artefatos temporários não são versionados.

## Validação e resultado

Integração em andamento. Registrar commits e checks finais antes do fast-forward de main. As evidências individuais dos RQs permanecem históricas; integração não promove critérios pendentes a DONE nem cria baseline visual aprovada.
