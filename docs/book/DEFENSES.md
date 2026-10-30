# Defesas: Esquiva, Bloqueio e Previsão

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.2, pp. 99–101. Este mapa descreve a escolha e resolução em sessão e separa os modificadores exibidos na ficha.

## Regra compartilhada

Antes do teste de defesa, escolher Esquiva, Bloqueio ou Previsão e gastar uma Reação. A escolha vale apenas para aquele ataque. O resultado precisa superar o ataque para passar; empate favorece o atacante.

Sem Reação disponível, usar Defesa Passiva: `6 + Velocidade + Proficiência se treinado em Esquiva + bônus permanentes aplicáveis à Esquiva`. O ataque precisa igualar ou superar esse valor. Defesa Passiva não permite contra-ataque.

## Esquiva — defesa padrão

Teste: `1d20 + Velocidade + Proficiência se treinado em Esquiva + bônus aplicáveis`. Sucesso evita ataque e efeitos; falha recebe dano e efeitos normais. Escolher Esquiva não gera penalidade adicional.

Um 20 natural na defesa evita o ataque (sem ser acerto automático) e permite contra-ataque com acerto garantido e dano normal, sujeito às regras de contra-ataque da seção.

## Bloqueio — mitigação

Teste: `1d20 + Técnica + Proficiência se treinado em Luta + bônus aplicáveis`. Não requer escudo; pode usar corpo, arma ou manifestação compatível.

Ao escolher Bloqueio, recebe RD igual a Constituição contra aquele ataque mesmo se falhar, inclusive em 1 natural. Essa RD é condicional à Reação e não é permanente. Na falha, aplica-se a RD. No sucesso, primeiro reduz o dano à metade (resistência ao dano), depois aplica RD. Bloquear mitiga o golpe, não anula o acerto.

Somar RD de escudo e demais reduções aplicáveis contando cada fonte uma vez. Resistências contra o mesmo dano não se acumulam. RD e resistência não anulam condições nem outros efeitos do ataque. O exemplo de CON 4 contra 20 de dano resulta em 16 na falha ou 6 no sucesso; é ilustração da ordem, não bônus fixo.

## Previsão — contra-ataque

Teste: `1d20 + Técnica + Proficiência se treinado em Previsão + bônus aplicáveis − 4`. É necessário perceber o atacante e a ameaça.

- Sucesso: evita ataque e efeitos e realiza contra-ataque imediato com +2 no acerto e margem crítica 18–20. Rola o ataque normalmente; o alvo não pode usar sua Reação. Dano é normal salvo crítico.
- Falha: recebe o ataque e aumenta seu dano em 50%, arredondado para baixo. Calcular depois de críticos e benefícios de aumento de dano, antes de resistências e RD. Em 1 natural, aplicar também a tabela de falhas críticas.

## Contra-ataques e exceções

Contra-ataque integra a mesma Reação; não gasta ação ou Reação adicional. Usar golpe/arma ao alcance ou Técnica instantânea de dano contra alvo único e pagar PI normal. Sem ataque válido, a defesa bem-sucedida permanece, mas perde-se o contra-ataque. Testes de ataque de contra-ataque seguem defesas normais. Um 20 natural no ataque acerta automaticamente e causa crítico garantido. Efeitos que exigem teste de resistência (por exemplo, Técnica em área) usam o teste indicado pelo efeito, não estas defesas.

## Penpot e fronteira de cálculo

- PENPOT-014/021 descrevem Defesa Passiva como valor sem rolagem, composto por base, treinamento aplicável e bônus permanentes/manuais; não incluir bônus temporários de rolagem indiscriminadamente.
- PENPOT-016/023 descrevem modificador de Esquiva sem d20, derivado da perícia e adicional válido, sem repetir `Outros` já incluído na perícia.
- PENPOT-017/024 descrevem modificador de Bloqueio com Técnica, treinamento em Luta e adicional válido sem duplicar Luta; RD de Constituição pertence à Reação e não à tabela de RD permanente.
- CALC-106/108/109 registram essas leituras como `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`. Isso cobre valores derivados da ficha, não rolagem, gasto de Reação, mitigação, previsão ou resolução de contra-ataque.
- Não foi identificado comentário de design específico que automatize a resolução em sessão. `SESSION_STATE` é classificação candidata para Reações, resultados e efeitos.

## Rastreabilidade e limites

- Livro: BOOK-040; §7.2, pp. 99–101; dependências §1 (teste/dano/crit/falha crítica), §7.6 (crítico), §7.18 (visibilidade) e pools da §4.12.
- Penpot: PENPOT-014, 016, 017, 021, 023, 024; cálculos design-indicated CALC-106, 108, 109.
- SPEC: [SPEC-011](../spec/SPEC-011.md); automação dos modificadores requer decisão de prioridade/bonus, casos-limite e aprovação visual; execução de defesa exige RQ de sessão.
- Texto integral e layout de pp. 99–101 conferidos visualmente. A revisão não revalida tabelas de críticos, falhas, dano ou condições referidas, nem substitui esses lotes.
