# Modelo de conteúdo

Scope: CROSS-CUTTING. Propriedade/isolamento são Core; tipos, campos, regras e editores pertencem ao módulo do sistema. ADR-018 prevalece sobre o acoplamento anterior.

Regras: CONTENT-001–005, TEMPLATE-001–003; [SPEC-009](spec/SPEC-009.md), SPEC-010/011. Esta página é mapa conceitual, não catálogo publicado nem schema.

| Origem | Autoridade | Visibilidade | Inserção na ficha |
| --- | --- | --- | --- |
| Oficial | Autoridade administrativa definida por governança ainda pendente | Categorias candidatas e critérios de prontidão em SPEC-009; nenhum catálogo integral é aprovado por este inventário | Rastrear origem/versão; fixação em ficha pendente de DECISION-021 |
| Privada personalizada | Criador user_id | Somente criador, protegida por RLS | Copiar snapshot no escopo da ficha |
| Instância/snapshot da ficha | Membros com edição autorizada | Quem pode consultar a ficha | Não expõe coleção privada nem atualiza origem |
| Template | Administração/autoridade a especificar | SPEC-008 | Gera nova ficha com versão preservada |

Snapshot inclui dados necessários para uso e referência da versão utilizada; campos finais/proveniência identificável a fechar na SPEC-010. Não permitir JOIN que atravesse para a biblioteca de outro usuário. Atualização da origem não ocorre automaticamente; qualquer operação futura é condicional e tem decisão de autoridade/conflito em DECISION-037.
Modelo deve distinguir definição de condição e condição ativa, definição de treinamento e compra confirmada, catálogo de equipamento e item no inventário.

## Individualidades — categorias candidatas do livro

Variante Pessoal, Personalidade/habilidade vinculada, Talento, especialização/habilidades, Estilo, Qualidade, Defeito, Arquétipo, Modificação, Limitação, Treinamento, Perícia, Equipamento/propriedade e Condição. São categorias do inventário, não tabelas finais. Cobertura e prontidão de cada categoria estão em SPEC-009 e docs/book/README.md; sem verificação do lote pertinente, exemplos não são seed oficial.
Campos textuais preservam regras não estruturadas. Não converter descrição em efeito automático.
Técnicas e Base são construções compostas; não assumir formulário 1:1 com tabela.

## Individualidades — editores compartilhados

EquipmentEditor, AbilityEditor, TechniqueEditor e TalentEditor vivem em features/systems/individualidades e são nomes conceituais de futuras APIs visuais. Formulário/validação reaproveitados; operação autorizada define destino official/custom/sheet. Mesmo componente não significa mesma permissão.
Catálogo com busca/prévia é distinto de aquisição; criação personalizada volta ao seletor (UX-004). Rascunho não debita recursos.

## Pendências

Publicação oficial, fixação de versões, atualização explícita de instâncias, exclusão da origem e autoria em snapshot: OPEN_DECISIONS. Sem catálogo semeado ou contratos definitivos agora.

## Contrato conceitual genérico

OfficialContent: identidade, system_id, content_type, version e dados definidos pelo módulo. CustomContent: identidade, owner_id/user_id, system_id, content_type e dados privados. SheetContentSnapshot: identidade da instância, sheet_id, system_id, tipo e dados copiados/validados, com proveniência quando permitida. São conceitos, não tabelas ou payload JSONB aprovados.

content_type é definido no namespace do sistema: Individualidades pode ter talent/technique/equipment; spell/ritual/class de outro RPG não viram enum global. Mesmo nome de tipo em dois RPGs não implica o mesmo schema. Biblioteca, seletores e APIs validam sistema de origem e destino; filtros visuais não substituem integridade/autorização no servidor.

O Core aplica propriedade, governança, versões e cópia isolada. O módulo valida forma/semântica, sem ler biblioteca alheia para montar snapshot. Nenhuma Sheet de outro sistema pode receber conteúdo de Individualidades. A mesma regra vale para templates e conteúdo oficial; payloads e migrações ficam para SPEC-009/010/015/016.

## Contrato vigente do RQ-007 — 2026-10-28

O pedido posterior de implementar os seletores amplia os limites históricos desta página. Conteúdo oficial acompanha a versão corrente publicada, por decisão explícita do usuário; conteúdo privado continua como snapshot independente. A publicação do catálogo passa por mudança revisada, não por observação automática do PDF no disco. Ver [catálogos de Individualidades](systems/individualidades/CONTENT_CATALOGS.md) para cobertura, fronteiras, regras de seleção, persistência e limites.
