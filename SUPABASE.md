# JG Tips — Fase 6: Supabase (base de dados central)

Sincronização **opcional**. Sem configurar, o JG Tips continua a funcionar
localmente no aparelho, com backups JSON verificáveis (Fase 5.1).

## O que o proprietário (João) precisa de criar/configurar

1. Criar conta em https://supabase.com (plano gratuito) e um projeto novo,
   ex.: `jg-tips`. Guardar a palavra-passe da base de dados num gestor de
   palavras-passe — **não** é usada no site.
2. No projeto: **SQL Editor → New query**, colar todo o conteúdo de
   [`supabase/schema.sql`](supabase/schema.sql) e executar (**Run**).
   Isto cria as tabelas `jg_predictions`, `jg_events`, `jg_audit_log`,
   Row Level Security, políticas só do dono, triggers de imutabilidade,
   validação da cadeia de hashes e registo de operações.
3. **Authentication → Providers**: confirmar Email ativo. Recomendado:
   **Authentication → Settings** desligar registos públicos depois de criar a
   tua conta (ou manter confirmação por email), para ninguém mais criar contas.
4. **Project Settings → API**: copiar
   - **Project URL** (ex.: `https://xxxx.supabase.co`)
   - **anon / publishable key** (chave pública)

   ⚠️ **Nunca** copiar nem usar a chave `service_role` no site, no GitHub ou
   no chat. O site rejeita-a se for introduzida.
5. No JG Tips (separador **6 · Histórico → Sincronização Supabase**):
   introduzir Project URL + chave anon/publishable, guardar, criar conta/
   entrar com email + palavra-passe (a conta é tua, no teu projeto) e tocar
   **Sincronizar agora**. A configuração e a sessão ficam **só nesse aparelho**
   (localStorage); repete em cada dispositivo que quiseres sincronizar.

## Como funciona

- Local continua a ser cache/recuperação: previsões nascem locais, imutáveis.
- Sincronizar = enviar previsões/eventos em falta (insert, duplicados
  ignorados por chave única) + descarregar registos em falta de outros
  aparelhos e fundir **sem sobrescrever originais** (conflito = mantém local
  e é contado).
- Cada evento referencia o hash do anterior (cadeia por previsão);
  **Auditar cadeia de hashes** verifica localmente; o servidor valida
  `prev_hash`, probabilidades, odds, EV só com odd real e registo antes do
  apito (checks SQL).
- Sem políticas UPDATE/DELETE + triggers: nem o dono altera/apaga originais
  pela API. Correções só como eventos novos.
- Painel mostra estado da ligação, última sincronização, pendentes, erros e
  estado dos backups.

## Limites honestos

- Plano gratuito Supabase: projeto pode pausar com inatividade prolongada;
  reativar no dashboard. Sem ligação, tudo continua local.
- Hash FNV-1a-64 é checksum de integridade (deteta alterações), não
  assinatura criptográfica nem prova de autoria.
- A chave anon é pública por desenho; a proteção são RLS + autenticação.
  Quem tiver a chave anon sem conta válida não lê nem escreve dados
  (acesso anónimo às tabelas revogado no schema).
- Não foi testado contra um projeto Supabase real (não há credenciais);
  testado com mock local da API REST. Primeira sincronização real deve ser
  confirmada no painel (pendentes → 0, sem erros).
