import type { CombatFocus } from "./combatChoices";

// Current PDF pp. 27–28, 34–35, 41–42; reviewed RQ-011 formatting overlay.
export const focusAbilities = {
  "vanguarda": [
    {
      "title": "Inicial",
      "level": 1,
      "description": "Uma vez por turno, repita um dado de dano de um ataque da Individualidade e use o melhor resultado."
    },
    {
      "title": "Avançado",
      "level": 6,
      "description": "Quando usar a repetição do estágio Inicial, também pode empurrar o alvo por {0,5 × FOR} metros, com mínimo de 1,5 metro. O alvo evita o empurrão se passar em Fortitude contra CD {10 + PROF + FOR}. O ataque precisa produzir um impacto compatível."
    },
    {
      "title": "Máximo",
      "level": 12,
      "description": "Uma vez por Cena, use o valor máximo de dois dados de dano de um ataque da Individualidade. Nesse uso, a maximização substitui a repetição de dado deste enfoque."
    }
  ],
  "duelista": [
    {
      "title": "Inicial",
      "level": 1,
      "description": "Uma vez por turno, receba +1 em um ataque da Individualidade contra um único alvo."
    },
    {
      "title": "Avançado",
      "level": 6,
      "description": "A penalidade de Previsão passa de −4 para −3 contra um atacante percebido. Os demais custos, riscos e efeitos dessa defesa permanecem."
    },
    {
      "title": "Máximo",
      "level": 12,
      "description": "Uma vez por Cena, repita uma Previsão que falhou e use o melhor resultado. Se a nova tentativa também falhar, aplique normalmente o aumento de dano e as demais consequências."
    }
  ],
  "artilheiro": [
    {
      "title": "Inicial",
      "level": 1,
      "description": "Uma vez por turno, repita um dado de dano de uma execução em área da Individualidade e use o melhor resultado. Aplique esse resultado aos alvos que compartilham a mesma rolagem de dano; isso não gera novas execuções."
    },
    {
      "title": "Avançado",
      "level": 6,
      "description": "Ao executar uma área da Individualidade, pode poupar até {PROF} criaturas. Essa quantidade não se soma às exclusões de outras fontes: use a maior quantidade disponível."
    },
    {
      "title": "Máximo",
      "level": 12,
      "description": "Uma vez por Cena, use o valor máximo de três dados de dano de uma execução em área, em vez da repetição deste enfoque nesse uso. A área produz seus resultados apenas uma vez."
    }
  ],
  "atirador": [
    {
      "title": "Inicial",
      "level": 1,
      "description": "Uma vez por turno, receba +1 em um ataque à distância da Individualidade. Também pode declarar seus ataques não letais."
    },
    {
      "title": "Avançado",
      "level": 6,
      "description": "Em um ataque à distância por turno, ignore o bônus de cobertura parcial do alvo, conforme a seção 7.17. Cobertura total continua impedindo ataques sem um caminho válido."
    },
    {
      "title": "Máximo",
      "level": 12,
      "description": "Uma vez por Cena, repita um ataque à distância da Individualidade que falhou e use o melhor resultado."
    }
  ],
  "escaramucador": [
    {
      "title": "Inicial",
      "level": 1,
      "description": "Escolha uma modalidade de deslocamento já disponível e acrescente 3 metros contínuos a ela. Esse bônus conta no teto de +9 metros."
    },
    {
      "title": "Avançado",
      "level": 6,
      "description": "Ignore terreno difícil que suas capacidades existentes permitam superar. Além disso, os primeiros 3 metros do seu movimento no turno não provocam Golpe Inesperado."
    },
    {
      "title": "Máximo",
      "level": 12,
      "description": "Uma vez por rodada, após passar em Esquiva, percorra até {1,5 × VEL} metros como parte da mesma Reação. Siga as regras de movimento concedido da seção 2.3."
    }
  ],
  "controlador": [
    {
      "title": "Inicial",
      "level": 1,
      "description": "Os deslocamentos forçados já permitidos pela Base podem empurrar ou puxar. Uma vez por turno, acrescente (0,75 × atributo da Técnica) metros ao deslocamento de um alvo."
    },
    {
      "title": "Avançado",
      "level": 6,
      "description": "Como ação bônus, reposicione o centro de uma área sustentada em até (1,5 × atributo da Técnica) metros ou mude sua orientação. Preserve o alcance, o tamanho e os pagamentos da área."
    },
    {
      "title": "Máximo",
      "level": 12,
      "description": "Uma vez por Cena, prolongue uma condição não Excepcional até dois turnos, sem PI adicional. O alvo faz novamente o teste ao fim de cada turno. A fonte da condição precisa continuar válida."
    }
  ],
  "guardiao": [
    {
      "title": "Inicial",
      "level": 1,
      "description": "Receba +1 em Esquiva e Bloqueio. Receba também +3 nos testes que já forem permitidos para resistir a deslocamentos forçados ou derrubadas."
    },
    {
      "title": "Avançado",
      "level": 6,
      "description": "Uma vez por rodada, acrescente {PROF} à redução de dano de um Bloqueio, mesmo se falhar. Também pode gastar uma Reação para aplicar RD igual a {CON + PROF} contra dano ambiental percebido e interceptável. Não aplique os dois benefícios ao mesmo dano."
    },
    {
      "title": "Máximo",
      "level": 12,
      "description": "Uma vez por Cena, repita um Bloqueio que falhou. Se a nova tentativa também falhar, dobre apenas a RD concedida por {CON} nesse Bloqueio."
    }
  ],
  "amparador": [
    {
      "title": "Inicial",
      "level": 1,
      "description": "Uma vez por turno, repita um dado de cura ou de PV de Barreira de uma aplicação sua e use o melhor resultado."
    },
    {
      "title": "Avançado",
      "level": 6,
      "description": "O estágio Inicial passa a permitir repetir até dois dados do mesmo uso de cura ou Barreira, em vez de um. Preserve os demais efeitos e pagamentos da aplicação."
    },
    {
      "title": "Máximo",
      "level": 12,
      "description": "Uma vez por Cena, use o valor máximo de até três dados de cura ou PV de Barreira de uma aplicação. Nesse uso, a maximização substitui as repetições deste enfoque."
    }
  ],
  "estrategista": [
    {
      "title": "Inicial",
      "level": 1,
      "description": "Uma vez por turno, após beneficiar um aliado com a Individualidade, conceda +1 ao próximo ataque dele até o fim do seu próximo turno. Esse bônus não se soma a outra orientação aplicada ao mesmo ataque."
    },
    {
      "title": "Avançado",
      "level": 6,
      "description": "O benefício Inicial pode alcançar até {PROF} aliados que já tenham sido beneficiados pela mesma aplicação. Cada um recebe +1 em um ataque; o enfoque não aumenta a quantidade de alvos da aplicação."
    },
    {
      "title": "Máximo",
      "level": 12,
      "description": "Reação; uma vez por Cena. Quando um aliado falhar em um ataque, defesa ou perícia, permita que ele repita o teste e use o melhor resultado. Você precisa tê-lo beneficiado desde o início do seu turno anterior; ele deve ouvir você e estar a até {9 + (1,5 × CAR)} metros. Repita apenas o teste que falhou; o aliado não recebe uma Reação adicional."
    }
  ]
} as const satisfies Record<CombatFocus, readonly { title: string; level: number; description: string }[]>;
