# JG Tips

App web simples, em português, para analisar os jogos do dia e montar múltiplas.

## Fluxo

1. **Jogos** — lista os jogos disponíveis hoje, amanhã, depois de amanhã ou próximos; permite selecionar várias ligas e desmarcar jogos individuais. As ligas populares (⭐), incluindo a Liga Portugal, aparecem sempre primeiro, mesmo com 0 jogos no dia escolhido; as restantes ligas com jogos aparecem a seguir.
2. **Análise** — avalia todos os jogos selecionados e todas as seleções de mercado.
3. **5 Múltiplas** — gera cinco múltiplas entre odd 5.00 e 50.00:
   - Segura: 5.00–8.00
   - Equilibrada: 8.00–15.00
   - Valor: 15.00–25.00
   - Agressiva: 25.00–40.00
   - Longshot controlada: 40.00–50.00

## Dados e mercados

- Odds 1X2 reais da Betclic PT (endpoint público do site, sem chave/login; o Flashscore não tem API pública e não é copiado — a Betclic é uma das casas que ele mostra), rotuladas por jogo.
- Jogos e odds 1X2 de fallback: API pública da AsianScore e ESPN/DraftKings, rotulados pela fonte.
- Jogos adicionais e probabilidades/odds justas sem margem: TipsAudit, com atribuição visível.
- Mercados derivados pelo modelo Poisson de golos esperados:
  - dupla hipótese;
  - empate anula aposta;
  - ambas marcam;
  - mais/menos de 1,5, 2,5 e 3,5 golos.
- Cada seleção mostra probabilidade, odd e se a odd é real, justa ou estimada.
- Fatores diferenciais calculados automaticamente pelo modelo, sem sliders do utilizador:
  - qualidade e forma;
  - objetivo classificativo;
  - rotação provável;
  - lesões e suspensões quando a fonte pública devolve dados;
  - descanso e viagem;
  - mood interno/momento;
  - encaixe tático;
  - tendência para empate;
  - Moneyway: percentagem do dinheiro matched na Betfair Exchange em 1, X e 2, diferença face à probabilidade justa e volume total.
- O Moneyway é atualizado automaticamente a cada 30 minutos por GitHub Actions para `moneyway.json`, a partir do snapshot público da Arbworld.
- Probabilidades de resultado correto calculadas pela matriz Poisson, com os oito resultados mais prováveis por jogo.
- Cada fator mostra valor de -5 a +5, explicação e nível de confiança. Quando não há dados fiáveis de lesões/suspensões, o fator fica neutro em vez de inventar ausências.
- As probabilidades finais e as cinco múltiplas já incorporam estes fatores automáticos.
- As múltiplas não repetem o mesmo jogo, limitam a concentração por liga e mostram probabilidade combinada e retorno esperado.

## Aviso

As odds estimadas/justas devem ser confirmadas na casa de apostas. Onzes, lesões, rotações e contexto podem alterar a análise. Ferramenta de entretenimento; não garante resultados. 18+
