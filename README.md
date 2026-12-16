# SPORT ANALYST AI

Plataforma independente de análise desportiva em HTML, CSS e JavaScript, sem dependências.

## Funcionalidades

- Análise 1X2 a partir das odds introduzidas pelo utilizador.
- Remoção aproximada da margem da casa.
- Ajuste próprio de probabilidades com base em:
  - qualidade e forma;
  - objetivo classificativo;
  - rotações;
  - lesões e suspensões;
  - descanso e viagem;
  - mood interno;
  - encaixe tático;
  - tendência para empate.
- Cenários especiais: empate útil para ambas, equipas obrigadas a vencer, equipas já apuradas, permutações ao vivo, condições difíceis e onzes confirmados.
- Odd justa, valor estimado e recomendação de não apostar quando não existe vantagem clara.
- Construtor de múltiplas com odd total, probabilidade combinada, retorno esperado e progresso para odd 100.
- Histórico local e registo de resultados para calibração.
- Jogos reais e odds 1X2 carregados no navegador a partir da API pública da AsianScore, com pesquisa e filtros por período/competição.
- Odds justas sem margem da TipsAudit quando existe correspondência para o jogo, com a atribuição exigida pela fonte.
- Integração opcional com a The Odds API usando uma chave do próprio utilizador, guardada apenas no `localStorage` do navegador, para obter a melhor odd H2H entre casas europeias/britânicas.
- Cache local de cinco minutos para reduzir pedidos às fontes públicas.

## Utilização

Abrir `index.html` num navegador ou publicar o repositório com GitHub Pages.

## Aviso

Ferramenta de análise e entretenimento. Não garante resultados nem constitui aconselhamento financeiro. 18+
