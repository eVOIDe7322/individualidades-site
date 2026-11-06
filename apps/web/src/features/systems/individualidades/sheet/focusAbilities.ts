import type { CombatFocus } from "./combatChoices";

// Current V0.9 §4.2. `escaramucador` is retained as a storage key for existing sheets; its visible name is Flanqueador.
export const focusAbilities = {
  vanguarda: [
    { title: "Inicial", level: 1, description: "Uma vez por turno, repita um dado de dano de um ataque seu e use o melhor resultado. Vale para golpe, arma ou Individualidade." },
    { title: "Avançado", level: 6, description: "Uma vez por turno, ao acertar um ataque de impacto, pode pagar 2 PE para empurrar o alvo até {1,5 × FOR} metros. Ele evita o empurrão passando em Fortitude contra CD {10 + PROF + FOR}. Não acumula outro deslocamento no mesmo golpe; escolha um." },
    { title: "Máximo", level: 12, description: "Uma vez por Cena, após vencer Empurrar ou Derrubar, pode usar uma Reação e 3 PE para um ataque comum contra o mesmo alvo, se ainda estiver ao alcance. Pague os custos do ataque; ele não inicia outra sequência." },
  ],
  duelista: [
    { title: "Inicial", level: 1, description: "Uma vez por turno, receba +1 em um ataque contra um único alvo, usando golpe, arma ou Individualidade." },
    { title: "Avançado", level: 6, description: "A penalidade normal de Previsão passa de −4 para −3. Uma habilidade que elimine essa penalidade substitui a redução. Preserve custos e consequências da defesa." },
    { title: "Máximo", level: 12, description: "Uma vez por Cena, após falhar em Previsão, pague 2 PE para repetir e usar o melhor resultado na mesma Reação. Se ainda falhar, aplique normalmente as consequências." },
  ],
  artilheiro: [
    { title: "Inicial", level: 1, description: "Uma vez por turno, ao causar dano à distância, indique ao alvo que o trecho onde está permanece sob sua mira. Receba +2 em Percepção para acompanhar os movimentos dele até o início do próximo turno. Não revela movimentos ocultos nem concede disparos." },
    { title: "Avançado", level: 6, description: "Ao usar Preparar para um ataque comum à distância, pode declarar dois gatilhos observáveis alternativos. Resolva somente o primeiro que ocorrer, gastando a Reação normal e encerrando a preparação." },
    { title: "Máximo", level: 12, description: "Uma vez por Cena, quando uma preparação de ataque à distância expirar sem gatilho, pague 2 PE no início do seu turno para mantê-la até o próximo. Sua Ação Padrão fica livre. Preserve alvo, alcance, custos e limite de uma Reação; não cria segunda preparação." },
  ],
  atirador: [
    { title: "Inicial", level: 1, description: "Uma vez por turno, receba +1 em um ataque à distância com arma ou Individualidade. Identifique o alvo antes da rolagem." },
    { title: "Avançado", level: 6, description: "Em um ataque à distância por turno, ignore cobertura parcial se não se deslocou desde o início do turno. Cobertura total continua impedindo ataques sem trajetória válida." },
    { title: "Máximo", level: 12, description: "Uma vez por Cena, após errar um ataque à distância, pague 2 PE para repetir o teste e usar o melhor resultado. É o mesmo disparo; não paga outra munição nem gera ataque adicional." },
  ],
  escaramucador: [
    { title: "Inicial", level: 1, description: "Escolha uma modalidade de deslocamento já disponível e acrescente 3 metros contínuos a ela. Esse bônus conta no teto de +9 metros." },
    { title: "Avançado", level: 6, description: "Uma vez por turno, os primeiros {1,5 × VEL} metros do seu movimento normal não provocam Golpe Inesperado de um inimigo escolhido que você perceba. Outros inimigos e perigos continuam valendo." },
    { title: "Máximo", level: 12, description: "Uma vez por Cena, depois de terminar seu turno, pode pagar 2 PE e usar uma Reação antes de começar o turno seguinte na iniciativa para percorrer até {1,5 × VEL} metros. O percurso provoca reações normalmente." },
  ],
  controlador: [
    { title: "Inicial", level: 1, description: "Uma vez por turno, ao vencer a manobra Empurrar, pode deslocar o alvo até {1,5 × FOR} metros em vez da distância normal. Não soma distâncias de outras melhorias; use a maior." },
    { title: "Avançado", level: 6, description: "Ao executar uma manobra sem dano contra um alvo que você mantém Agarrado, receba +2 no teste. Preserve mãos, alcance, ação e capacidade de manter a contenção." },
    { title: "Máximo", level: 12, description: "Uma vez por Cena, quando um alvo escapar de uma contenção sua, pode gastar uma Reação e 3 PE para uma nova tentativa de Agarrar antes que ele se mova. Faça o teste normal. Exige alcance e meios disponíveis; a tentativa não restaura outras condições." },
  ],
  guardiao: [
    { title: "Inicial", level: 1, description: "Receba +1 em Esquiva e Bloqueio. Receba também +3 nos testes que já forem permitidos para resistir a deslocamentos forçados ou derrubadas." },
    { title: "Avançado", level: 6, description: "Uma vez por rodada, acrescente PROF à RD de um Bloqueio, mesmo na falha. Alternativamente, gaste uma Reação para aplicar RD igual a {CON + PROF} contra um dano ambiental percebido e interceptável. Não aplique as duas opções ao mesmo dano." },
    { title: "Máximo", level: 12, description: "Uma vez por Cena, após falhar em Bloqueio, pague 2 PE para repetir na mesma Reação. Se ainda falhar, dobre apenas a RD de CON desse Bloqueio. Um teste só pode ser repetido uma vez." },
  ],
  amparador: [
    { title: "Inicial", level: 1, description: "Receba treinamento em Medicina; se já for treinado, receba +2 nessa perícia. Ao estabilizar alguém com sucesso, pode acomodá-lo no mesmo espaço sem ação adicional, respeitando lesões e meios disponíveis." },
    { title: "Avançado", level: 6, description: "Uma vez por turno, após concluir uma assistência a um aliado ao toque, pode entregar-lhe um consumível acessível ou ajudá-lo a sacar um item, sem custo de manipulação. Não permite usar o item nem executar outra assistência." },
    { title: "Máximo", level: 12, description: "Uma vez por Cena, pague 3 PE ao executar uma assistência de alvo único para incluir um segundo aliado ao toque. Execute os testes e pague os consumíveis separadamente. Só permite levantar, estabilizar ou conceder resistência adicional; não duplica cura, PV temporários ou Técnicas." },
  ],
  estrategista: [
    { title: "Inicial", level: 1, description: "Uma vez por turno, após ajudar concretamente um aliado com ação, recurso ou informação útil, conceda +1 no próximo ataque dele até o fim do seu próximo turno. Ele precisa compreender você. Não soma com outra orientação ao mesmo ataque." },
    { title: "Avançado", level: 6, description: "Quando uma mesma ação sua ajudar vários aliados, o benefício Inicial pode alcançar até PROF deles. Não aumenta os alvos da ação original nem concede um segundo bônus ao mesmo aliado." },
    { title: "Máximo", level: 12, description: "Uma vez por Cena, após um aliado que você ajudou desde o início do turno anterior falhar em um ataque, gaste uma Reação e 3 PE para permitir que repita e use o melhor resultado. Ele precisa compreender você e estar a até {9 + (1,5 × CAR)} metros. É o mesmo ataque, sem nova munição ou pagamento." },
  ],
} as const satisfies Record<CombatFocus, readonly { title: string; level: number; description: string }[]>;
