# RQ-016 — Fórmulas personalizadas nos cálculos da ficha

Scope: SYSTEM/INDIVIDUALIDADES. Status: IN PROGRESS. Continua a direção aprovada pelo usuário em 2026-11-01; não amplia o Core nem altera RQ-015 retroativamente.

## Objetivo

Permitir que Owner e Editor ajustem, por ficha, as fórmulas que produzem valores numéricos calculados automaticamente. O editor global de fórmulas é aberto como submodal a partir de “Ajustes com a mesa” no editor de Técnica; seus ajustes se aplicam à ficha inteira e permanecem ativos em todas as páginas e Técnicas.

## Critérios fechados

- Cada saída calculada mantém a fórmula padrão do módulo como padrão. Uma fórmula personalizada substitui a saída correspondente; limpar a personalização restaura o cálculo padrão.
- A personalização pertence à Sheet de Individualidades, é compartilhada com os membros autorizados, participa da revisão/histórico existente e usa a autorização atual da ficha. Owner/Editor podem alterar; Viewer pode somente consultar resultados.
- O submodal agrupa os resultados por atributos, progressão, recursos, perícias, combate e Técnicas. Cada linha identifica o valor, mostra o resultado atual, permite editar a expressão e restaurar o padrão. Atributos têm um alvo para o total efetivo; sua distribuição/base permanece como entrada separada.
- Alvos incluem: total efetivo de FOR, VEL, INT, CAR, CON, TEC e POD; nível, proficiência e PT disponíveis; PV/PE máximos, PI Reservado total, subtotal de Passivas em Reserva e PI máximo em jogo; total de cada perícia; defesa passiva, deslocamento, esquiva, bloqueio, Ataque/CD base e final; valores numéricos derivados por Técnica (alcance/área, quantidade e faces de dados, benefício, PI por Intensidade, Espaços e descontos de Qualidade).
- O formato continua sendo expressão textual entre chaves com aritmética limitada: números, `+ - * /`, parênteses e variáveis permitidas. `AUTO` significa o resultado calculado pelo módulo antes do override e permite ajustar fórmulas baseadas em lookup/decisões existentes. Valores derivados com componentes (por exemplo, quantidade de dados e faces) permanecem tipados e cada componente recebe chave própria.
- Expressão inválida, fora dos limites ou sem entradas suficientes não substitui o cálculo padrão: a linha mostra erro/pêndencia e conserva o resultado oficial até correção. Preview e resultados atualizam imediatamente; persistência ocorre pela operação versionada da ficha.
- A avaliação permanece restrita, sem JavaScript, funções arbitrárias, efeitos, gastos ou ações de jogo. Piso ocorre somente no resultado final conforme decisão vigente. Fórmulas não alteram valores de entrada e não debitam PT/PI.
- Dados são versionados, estritamente validados no contrato e no banco, limitados a 400 overrides por ficha e a chaves de cálculo registradas pelo módulo, e protegidos pela mesma RLS/RPC da ficha. Não armazenar fórmula arbitrária em tabela Core.
- Sem fórmulas para rótulos, texto narrativo, enums ou escolhas manuais. Valores ausentes continuam pendentes; não viram zero.

A [RQ-029](RQ-029-choice-bonus-formulas.md) estende a sintaxe aos seis Bônus escolhíveis da Ficha Geral.

## Fonte e decisões

- Pedido explícito do usuário em 2026-11-01: todos os valores derivados da ficha podem ter a fórmula editada; o editor pode abrir como submodal.
- Formato-base: [CALC-123](../CALCULATIONS.md#calc-123--expressões-em-descrições-edição-atual), reutilizado e estendido com `AUTO` para substituição contextual.
- Permissões: membership corrente da Sheet; System Admin sem membership não recebe acesso implícito.
- Fórmulas personalizadas são por ficha, não globais por usuário, sistema ou campanha.

## Fora de escopo

Construtor universal de fórmulas, condicionais/funções/loop, execução de efeitos, rolagem automática, débito de recursos, alteração da distribuição/base dos atributos, mudanças em outros sistemas de RPG, novos privilégios, edição direta em produção.

## Validação necessária

Contrato, parser, cobertura de todas as saídas listadas, privacidade/RLS e concorrência/revisão; valores padrão e personalizados; erro/reset; recálculo após mudança de entradas; layouts do modal e encaixe sobre o editor de Técnica.
