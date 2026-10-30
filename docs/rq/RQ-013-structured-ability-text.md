# RQ-013 — Textos no padrão do formulário administrativo

Scope: SYSTEM/INDIVIDUALIDADES. Status: REVIEW. Branch: rq/013-structured-ability-text.

Pedido explícito: organizar textos das habilidades e talentos como se tivessem sido preenchidos pelo formulário administrativo existente. Continuação editorial de RQ-010/011; sem criar engine de regras ou ampliar permissões.

## Critérios

- Revisar 174 definições: 81 habilidades escolhíveis, 18 básicas e 75 talentos. 159 precisam de redistribuição (81/18/60); os demais já têm somente o efeito sem metadados extraíveis explícitos.
- Usar os campos existentes: descrição/efeito, requisitos, ativação, frequência/recuperação, alcance/alvos, duração, custo/recurso e resistência. Remover cabeçalhos prefixados da descrição; preservar o sufixo completo do efeito e seus limites/condições. Cláusulas contextuais de alcance/duração/resistência também podem informar campos, preservadas no efeito para manter sentido e alvo.
- Não inventar informação ausente. Metadados das básicas conferidos no livro atual, PDF pp. 28–29/35–36/42–43, mantêm os resumos aprovados como efeito. Ativação não informada de talentos permanece vazia. Custos condicionais/compostos não são reduzidos a números isolados; repetição paga não limita o bônus passivo gratuito.
- Preservar fórmulas `{}` já aprovadas e sua avaliação pela ficha. O [overlay antes/depois](../sources/rq013-structured-abilities.json) compõe o catálogo histórico com RQ-011; não reescrever fontes antigas.
- Cards de básicas, escolhíveis e talentos mostram o mesmo conjunto de campos e requisitos. Biblioteca/seletores e formulário Admin já consomem essas propriedades. Nenhuma restrição de aquisição ou nova permissão administrativa.
- Migration de dados apenas: guarda coerente de todos os campos textuais do formulário, incluindo o efeito mesmo quando ele não muda. Se houver edição independente divergente, preservar a entrada inteira. Replay inócuo, versão incremental, sem fabricar autor/recibo administrativo; privados/snapshots e revisões históricas não são reescritos.
- Sem schema/grants/RLS/contratos novos. Aplicar somente LOCAL, sem reset, após fixture isolada. Dados de efeito não executam mecânicas ou gastos.

## Validação

[Integração](../sources/rq013-structured-integration-2026-10-29.json): 176 verificações pgTAP, 13 jornadas Chromium, 66 testes Node e 47 web passaram. Testes conferem conservação do efeito/fórmulas, recursos compostos, parâmetros de talento pela Data API, replay idempotente e proteção coerente de edição administrativa. Browser confirmou Admin preenchido e parâmetros/fórmulas nos cards; capturas tmp/rq013-ui inspecionadas. Documentação/fronteiras/lint/tipos/build/scan e convergência declarativa passaram. Nenhuma mudança de schema/tipos/grants/RLS.

[Aplicação LOCAL inicial](../sources/rq013-local-application-2026-10-29.json): 156 entradas atualizadas; três divergentes preservadas pela guarda. A revisão dessas [edições existentes](../sources/rq013-reviewed-existing-edits.json) identificou cadência em Ativação/Custo. Uma migration complementar corrigiu somente os campos, mantendo os efeitos próprios: [validação DML em fixture](../sources/rq013-reviewed-edits-validation-2026-10-29.json) (176 pgTAP, conversão dos três estados, replay e proteção de edição mais nova) e [aplicação LOCAL](../sources/rq013-reviewed-local-application-2026-10-29.json). Total: 159 reorganizadas. Essas três correções tiveram prova complementar de dados; não adicionam jornadas de browser aos 13 testes do renderer/formulário.

Privados/snapshots, revisões históricas, usuários/fichas, Vault e cargos preservados nas duas aplicações, sem reset. Fontes/evidências históricas mantidas. Sem remoto, commit, alteração no Penpot ou baseline visual nova.
