# Modelo de conteúdo

Regras: CONTENT-001–005, TEMPLATE-001–003; SPEC-009/010/011.

| Origem | Autoridade | Visibilidade | Inserção na ficha |
| --- | --- | --- | --- |
| Oficial | Admin autorizado publica versões | Política de catálogo em SPEC-009 | Rastrear origem/versão; política de fixação oficial pendente |
| Privada personalizada | Criador user_id | Somente criador, protegida por RLS | Copiar snapshot no escopo da ficha |
| Instância/snapshot da ficha | Membros com edição autorizada | Quem pode consultar a ficha | Não expõe coleção privada nem atualiza origem |
| Template | Administração/autoridade a especificar | SPEC-008 | Gera nova ficha com versão preservada |

Snapshot inclui dados necessários para uso e referência da versão utilizada; campos finais/proveniência identificável a fechar na SPEC-010. Não permitir JOIN que atravesse para a biblioteca de outro usuário. Atualização da origem é explícita se vier a existir.
Modelo deve distinguir definição de condição e condição ativa, definição de treinamento e compra confirmada, catálogo de equipamento e item no inventário.

## Categorias candidatas do livro

Variante Pessoal, Personalidade/habilidade vinculada, Talento, especialização/habilidades, Estilo, Qualidade, Defeito, Arquétipo, Modificação, Limitação, Treinamento, Perícia, Equipamento/propriedade e Condição. São categorias do inventário, não tabelas finais.
Campos textuais preservam regras não estruturadas. Não converter descrição em efeito automático.
Técnicas e Base são construções compostas; não assumir formulário 1:1 com tabela.

## Editores compartilhados

EquipmentEditor, AbilityEditor, TechniqueEditor e TalentEditor são nomes conceituais de futuras APIs visuais. Formulário/validação reaproveitados; operação autorizada define destino official/custom/character. Mesmo componente não significa mesma permissão.
Catálogo com busca/prévia é distinto de aquisição; criação personalizada volta ao seletor (UX-004). Rascunho não debita recursos.

## Pendências

Publicação oficial, fixação de versões, atualização explícita de instâncias, exclusão da origem e autoria em snapshot: OPEN_DECISIONS. Sem catálogo semeado ou contratos definitivos agora.
