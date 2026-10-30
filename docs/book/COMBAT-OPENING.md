# Combate: início, rodada e surpresa

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.1, pp. 98–99. Este recorte mapeia a abertura e ordem de combate; não especifica nem implementa um motor de combate.

## Início e ordem

Para iniciar: definir participantes e posições; fazer Iniciativa (`1d20 + Velocidade + Proficiência se treinado + bônus aplicáveis`); ordenar do maior resultado ao menor; em empate, age primeiro quem tiver maior Velocidade. Cada participante age no próprio turno; a rodada termina depois que todos agirem.

Turno é a vez de um participante agir. Rodada reúne os turnos de todos, representa aproximadamente 6 segundos e não dura mais por haver mais participantes. Esta sequência e os resultados de rolagem são estado de sessão; não há indicação Penpot para rolar Iniciativa ou controlar turnos automaticamente.

## Duração em rodadas

O efeito começa imediatamente e termina no mesmo ponto da iniciativa depois do número registrado de rodadas. Exemplo do livro: duração de 1 rodada aplicada na iniciativa 12 termina na iniciativa 12 da rodada seguinte. Fora de combate, uma rodada de duração corresponde a cerca de 6 segundos. Prazos explícitos, como “até o fim do próximo turno do alvo”, prevalecem. Recarga mantém sua contagem própria conforme §4.2; não é duração de efeito.

## Surpresa e emboscada

- Antes de resolver o primeiro ataque, fazer Iniciativa e seguir os turnos; declarar ataque não concede ataque gratuito.
- Em emboscada, Furtividade (Velocidade) é oposta a Percepção (Inteligência) de cada observador relevante para definir quem percebe o atacante.
- Quem não percebe o atacante segue as regras de alvo não visto e Desprevenido da §7.18. Não há rodada extra de surpresa: todos participam da primeira rodada, e Desprevenido não faz perder automaticamente turno ou Reações.
- Habilidades que exigem ver/perceber um gatilho ainda dependem dessa condição.
- Vencer Iniciativa não revela inimigo escondido. A pessoa age com as informações disponíveis; Procurar segue custo/teste da §7.3.

O exemplo de alvo que vence Iniciativa sem descobrir atacante oculto ilustra essas relações; não cria procedimento adicional.

## Design, classificação e pendências

- Livro: BOOK-053; §7.1, pp. 98–99; referências relacionadas §4.2 (Recarga), §7.3 (Procurar) e §7.18 (alvo não visto/Desprevenido).
- Penpot: PENPOT-011 identifica Iniciativa como uma das perícias/controla treinamento, mas não especifica interface de combate, rolagem, ordem ou estado de surpresa. O comentário não aprova automatizar esses processos.
- Iniciativa é regra mecânica com fórmula no livro, mas a ficha não tem automação indicada para rolar/ordenar combate; classificar a fórmula como `DISPLAY_ONLY`/referência e resultados como `SESSION_STATE` até SPEC/RQ visual e de produto.
- Não aplicar penalidades ou efeitos de Desprevenido sem consultar §7.18; não definir UI/escopo de combate a partir destas duas páginas.

## Evidência e limites

Texto integral e páginas 98–99 conferidos visualmente. A p. 99 inicia §7.2; o lote termina antes de mapear defesa, contra-ataque e reações defensivas. Os detalhes das §§7.3 e 7.18 permanecem para seus próprios lotes.
