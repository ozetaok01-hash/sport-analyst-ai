# SPORT ANALYST AI

App web simples, em português, para analisar os jogos do dia e montar múltiplas.

## Fluxo

1. **Jogos** — lista os jogos disponíveis hoje, amanhã ou próximos; permite selecionar várias ligas e desmarcar jogos individuais.
2. **Análise** — avalia todos os jogos selecionados e todas as seleções de mercado.
3. **5 Múltiplas** — gera cinco múltiplas entre odd 5.00 e 50.00:
   - Segura: 5.00–8.00
   - Equilibrada: 8.00–15.00
   - Valor: 15.00–25.00
   - Agressiva: 25.00–40.00
   - Longshot controlada: 40.00–50.00

## Dados e mercados

- Jogos e odds 1X2 reais: API pública da AsianScore.
- Jogos adicionais e probabilidades/odds justas sem margem: TipsAudit, com atribuição visível.
- Mercados derivados pelo modelo Poisson de golos esperados:
  - dupla hipótese;
  - empate anula aposta;
  - ambas marcam;
  - mais/menos de 1,5, 2,5 e 3,5 golos.
- Cada seleção mostra probabilidade, odd e se a odd é real, justa ou estimada.
- As múltiplas não repetem o mesmo jogo, limitam a concentração por liga e mostram probabilidade combinada e retorno esperado.

## Aviso

As odds estimadas/justas devem ser confirmadas na casa de apostas. Onzes, lesões, rotações e contexto podem alterar a análise. Ferramenta de entretenimento; não garante resultados. 18+
