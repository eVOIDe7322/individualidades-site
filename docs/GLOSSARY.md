# Glossário

Vocabulário separado por responsabilidade conforme ADR-018. O modelo é conceitual; nomes não aprovam tabelas ou contratos.

## Core Glossary

| Termo | Significado |
| --- | --- |
| RpgSystem | Sistema de RPG suportado, identificado por system_id; não é conta ou papel administrativo |
| RpgSystemDefinition | Metadados essenciais do módulo conhecido pelo registro de composição; inicialmente id e name |
| Sheet | Arquivo colaborativo genérico, com sistema, origem de template, membros, estado e revisões |
| sheet_type | Tipo definido pelo módulo, como character; sem enum global de todos os RPGs |
| User / user_id | Identidade persistente da pessoa; email não identifica propriedade |
| Conta / allowlist | Estado da conta e autorização prévia de acesso; não são membership |
| SheetMember | Associação de user_id à Sheet e papel |
| Owner / Editor / Viewer | Papéis da ficha; Owner edita/exclui, Editor edita/não exclui, Viewer consulta |
| System Admin | Administrador da plataforma; não significa módulo RpgSystem nem ownership implícito |
| Template | Origem de criação pertencente a exatamente um RpgSystem |
| TemplateVersion | Versão de Template; estrutura interna definida pelo módulo e origem preservada na ficha |
| Template author | Usuário designado que gere concessões de acesso e versões de um Template |
| Template access grant | Concessão explícita a um usuário para consultar/usar um Template específico |
| OfficialContent | Conteúdo governado/versionado de um sistema, com tipo definido pelo módulo |
| CustomContent | Conteúdo privado de um usuário em um sistema; não é compartilhado por associação à ficha |
| SheetContentSnapshot | Instância isolada de conteúdo inserida na ficha; visível conforme permissão da Sheet |
| SheetRevision / sheet_revision | Revisão aceita da ficha para concorrência/autoria; não é nível RPG |
| SheetSnapshot | Estado histórico de Sheet/revisão/autor/tempo; distinto de snapshot de conteúdo |
| ShareLink / ShareSession | Termos históricos da proposta SPEC-007; fora do escopo atual e sem entidade/capacidade ativa (DECISION-017) |
| TRASHED | Estado de lixeira da Sheet; não é arquivamento |
| Dirty / offline queue | Alteração ainda não confirmada / fila durável local; não são histórico confirmado |
| ruleset_version | Edição das regras interpretadas pelo módulo, no contexto de seu sistema |
| schema_version | Versão do formato técnico; não é regra, template ou revisão |
| content_version | Versão de conteúdo de um sistema; independente da revisão da ficha |
| Scope | CORE, SYSTEM/INDIVIDUALIDADES ou CROSS-CUTTING no RQ/SPEC |

## Individualidades Glossary

[Vocabulário mecânico completo preservado](systems/individualidades/GLOSSARY.md): Força, Velocidade, demais atributos, PI/PT, Técnica, Talento, Individualidade, Personalidade, PV/PE, progressão e condições. Character/personagem e campaign/campanha são conceitos do módulo quando sustentados pelas fontes, sem entidade genérica Campaign inferida.

## Compatibilidade

Character, CharacterMember, CharacterRevision e character_id/character_revision dos antigos modelos de plataforma passam a Sheet, SheetMember, SheetRevision e sheet_id/sheet_revision. Character permanece válido para o personagem do módulo e em transcrições, nomes de arquivos e evidências históricas. Mapa de nomes/IDs em [adaptação](MULTI_RPG_ADAPTATION.md) e [namespaces](core/RULE_NAMESPACES.md). Livro não define o vocabulário do Core.
