# RQ-029 — Fórmulas em Bônus escolhíveis

Scope: SYSTEM/INDIVIDUALIDADES.

Na Ficha Geral, Defesa passiva, Deslocamento, Esquiva, Bloqueio, PV máximos e PE máximos aceitam valor fixo ou expressão entre chaves. O editor de cálculos também lista os seis bônus.

- A expressão usa as variáveis efetivas de atributos, nível, proficiência e XP. `AUTO` corresponde ao valor fixo do campo.
- Cada resultado entra uma vez no cálculo do seu total. Frações são mantidas até o arredondamento do total. Técnicas que usam PV máximos ou deslocamento recebem os mesmos valores da Ficha Geral.
- Digitar um número substitui a fórmula pelo valor fixo. Apagar o texto no painel restaura o valor fixo anterior. Valores fixos e fórmulas podem ser negativos. Se entradas futuras invalidarem a expressão, o campo indica o erro e volta a usar o valor fixo.
- O número e a fórmula usam a mesma revisão e autorização da ficha. Ao aumentar o máximo de PV ou PE, o ajuste do valor atual preserva o dano ou gasto registrado.

O recorte segue o painel de seis campos da RQ-036 do projeto editorial e a sintaxe da [RQ-016](RQ-016-sheet-formula-overrides.md).

## Validação

Passaram 65 testes web, 90 testes Node, lint, tipos e build. A migração foi preparada a partir das declarações de schema. O Docker Engine indisponível impediu a comparação declarativa e a execução do pgTAP em Supabase local.
