# PRD

# Plano de Implementação — App de Meditação, Sono e Foco

> **Objetivo deste documento:** Servir como guia sequencial para uma IA (ou desenvolvedor) implementar o app fase a fase, sem ambiguidade sobre o que vem antes e o que depende do quê.
> 
> 
> **Stack:** Flutter (Dart) · Supabase · Cloudflare R2 · RevenueCat (IAP nativo) · Hotmart (vendas externas) · OneSignal · Sentry · PostHog · Riverpod · GoRouter
> 

---

## Método & Estratégia de Diferenciação

### Método Proprietário

O app opera sob um método proprietário com nome próprio (a ser definido ainda). Esse método é o eixo central de toda a comunicação, branding e estrutura de conteúdo. Ele se organiza em 3 pilares:

- **Pilar 1 - Mente:** Meditações guiadas (mindfulness, respiração, body scan, loving-kindness, etc). Foco em redução de ansiedade e regulação emocional.
- **Pilar 2 - Sono:** Histórias para dormir, sons ambiente, rotinas de wind-down. Foco em qualidade e consistência do sono.
- **Pilar 3 - Dia:** Micro-práticas ao longo do dia (30–90 segundos). Foco em trazer a prática para momentos reais — antes de reuniões, no trânsito, no intervalo do almoço.

O plano de 21 dias é a introdução estruturada ao método. Cada programa temático é uma **"Trilha Avançada do Método"**. Essa linguagem transforma features soltas em um sistema coeso que o usuário pode explicar para outros.

### Humor como Diferencial de Dados

O check-in de humor (mood_after) é coletado em toda sessão e transformado em diferencial visível:

- Gráficos claros de "como sua ansiedade está respondendo à prática" no Perfil.
- Recomendações adaptativas baseadas em dados reais: "Nas últimas 2 semanas, suas sessões de respiração melhoraram seu humor 40% mais que body scan — quer que ajustemos seu plano?" (lógica local baseada em médias de mood_delta por categoria).
- Isso gera o sentimento de "o app me conhece" e "funciona para mim especificamente" — o maior driver de retenção.

### Micro-Práticas (Pilar 3 — Dia)

Intervenções de 30–90 segundos que o app sugere via notificação contextual:

- Respiração 4-7-8 antes de uma reunião
- Grounding de 1 minuto após o almoço
- Body scan express de 60 segundos antes de dormir
- Pausa de 3 respirações ao sentir ansiedade

Essas micro-práticas são conteúdos do tipo `session` com `duration_seconds <= 90` e `category = micro`. Diferencia o app de todos os concorrentes que dependem de o usuário *ir* ao app — aqui, o app vai até o usuário.

---

## Visão Geral das Fases

| Fase | Nome | Foco Principal | Pré-requisito |
| --- | --- | --- | --- |
| 0 | Fundação | Projeto Flutter, arquitetura, CI | Nenhum |
| 1 | Banco de Dados | Supabase: tabelas, RLS, RPCs | Fase 0 |
| 2 | Autenticação & Onboarding | Auth, fluxo de 8 telas, geração do plano | Fase 1 |
| 3 | Player de Áudio | Reprodução, mini-player, check-in de humor | Fase 2 |
| 4 | Home | Tela principal, card do plano, streak, sessões rápidas | Fase 3 |
| 5 | Tab Sono | Histórias, sons ambiente, timer de sono, sleep log | Fase 3 |
| 6 | Tab Mente | Catálogo por situação, busca local, populares  | Fase 3 |
| 7 | Tab Programas | Catálogo de programas, compra avulsa, progresso | Fase 3 |
| 8 | Tab Perfil | Progresso, stats, gráficos, badges, sub-aba Conta | Fases 4–7 |
| 9 | Paywall & Assinatura | Tela de oferta, RevenueCat (IAP), Hotmart (web), entitlements | Fase 8 |
| 10 | Notificações | OneSignal push (diária, reengajamento, weekly) | Fase 4 |
| 11 | Analytics & Monitoramento | PostHog, Sentry, eventos do funil | Fase 9 |
| 12 | LGPD & Polimento | Consentimento, i18n, testes, ajustes finais | Todas |

---

## Fase 0 — Fundação

**Objetivo:** Ter o projeto Flutter rodando com a arquitetura definida, navegação configurada e dependências instaladas.

### Tarefas

- Criar projeto Flutter com estrutura de pastas por feature (`/features/onboarding`, `/features/home`, `/features/player`, `/features/programs`, etc.)
- Configurar Riverpod como gerenciador de estado global
- Configurar GoRouter com todas as rotas planejadas (inclusive `/session/:id` como rota empilhada sobre tabs e `/program/:id` para detalhes de programa)
- Definir Design System e tema global no `ThemeData`:
    - Cor primária: `#00879A` (teal profundo) — usada em botões, ícones ativos, barras de progresso, badges e elementos de destaque
    - Paleta secundária e gradientes derivados deste tom (variações mais claras para backgrounds, mais escuras para textos sobre fundo claro)
    - Gradientes contextuais: azul escuro para sono, roxo escuro para meditação, cinza-azulado para sons ambiente — todos harmonizados com a primária `#00879A`
    - Tipografia, espaçamentos, border-radius e elevações padronizados
- Configurar estrutura de i18n com `AppLocalizations` e arquivos `.arb` para `pt-BR`, `en`, `es`
- Adicionar dependências base: `supabase_flutter`, `riverpod`, `go_router`, `just_audio`, `audio_service`, `lottie`, `hive`, `share_plus`, `connectivity_plus`, `purchases_flutter` (RevenueCat), `onesignal_flutter` (OneSignal), `workmanager`
- Configurar flavors (dev/staging/prod) com variáveis de ambiente para URLs do Supabase e chaves

---

## Fase 1 — Banco de Dados (Supabase)

**Objetivo:** Ter todas as tabelas, políticas RLS, RPCs e Edge Functions prontas antes de tocar no frontend.

### Tabelas Principais

- **`profiles`** — id (pk, ref auth.users), name, email, avatar_url, primary_goal, life_context, meditation_experience, preferred_time, session_duration, notification_time, notification_enabled, subscription_status (trial/premium/expired), onboarding_completed, consent_accepted_at, terms_version, created_at, updated_at
- **`sessions`** — id, title, description, narrator, audio_url, thumbnail_url, duration_seconds, type (meditation/sleep/ambient/micro), category, tags[], difficulty (beginner/intermediate/advanced), is_standalone (boolean, default true — sessões exclusivas de programas usam false), play_count, science_note, created_at
- **`programs`** — id, title, subtitle, description, thumbnail_url, cover_url, author_name, author_bio, author_avatar_url, category, duration_days, total_sessions, difficulty, tags[], access_type (subscription/paid), price (nullable, em centavos — só para access_type == paid), hotmart_product_id (nullable — só para programas pagos avulsos), is_featured, sort_order, science_note, method_pillar, created_at, updated_at
- **`program_sessions`** — id, program_id (ref programs), session_id (ref sessions), day_number, sort_order, is_bonus (boolean — para sessões extras fora da sequência principal)
- **`user_programs`** — id, user_id (ref profiles), program_id (ref programs), started_at, completed_at, current_day, status (active/completed/abandoned), purchased_at (nullable — preenchido para programas pagos)
- **`user_plans`** — id, user_id (ref profiles), plan_type (21-day), sessions_order (jsonb array com day number → session_id), current_day, started_at, completed_at, status (active/completed/abandoned)
- **`session_logs`** — id, user_id, session_id, program_id (nullable — preenchido quando sessão veio de um programa), started_at, completed_at, duration_played, mood_after (1–5 nullable), completed (boolean), progress_seconds, source (plan/catalog/quick/program/micro)
- **`streaks`** — id, user_id, current_streak, longest_streak, last_session_date, updated_at
- **`sleep_logs`** — id, user_id, sleep_time, wake_time, quality (1–5), date, created_at
- **`achievements`** — id, key (unique slug), title, description, emoji, criteria_type, criteria_value
- **`user_achievements`** — id, user_id, achievement_id, unlocked_at
- **`program_reviews`** — id, user_id, program_id, rating (1–5), comment (nullable), created_at (apenas para programas com status completed — evita review antes de terminar)
- **`products`** — id, title, description, image_url, external_url, price (string formatada, ex: "R$79,90"), category, trigger_contexts[] (array de contextos onde o produto pode aparecer — ex: ["program_completed_sono", "achievement_dormidor", "streak_7", "store"]), is_active (boolean), sort_order, created_at, updated_at
- **`product_impressions`** — id, user_id, product_id (ref products), context (string — onde foi exibido), shown_at, clicked_at (nullable — preenchido se o usuário tocou), dismissed_at (nullable — preenchido se o usuário dispensou)

### RLS (Row Level Security)

- Toda tabela com `user_id` tem política: SELECT/INSERT/UPDATE apenas onde `auth.uid() = user_id`
- `sessions`, `programs`, `program_sessions` e `achievements`: SELECT público, sem INSERT/UPDATE pelo client
- `profiles`: UPDATE apenas do próprio usuário
- `program_reviews`: SELECT público (todos podem ver reviews), INSERT apenas do próprio usuário, com check de que `user_programs.status == completed` para aquele programa

### RPC — `complete_session`

Em vez de múltiplos triggers independentes em `session_logs`, toda a lógica pós-conclusão de sessão é encapsulada em uma única RPC (Stored Procedure) chamada `complete_session`. O client chama esta RPC uma única vez ao concluir uma sessão, e ela executa tudo dentro de uma transação atômica:

1. **Insere o registro em `session_logs`** com todos os campos (user_id, session_id, program_id, mood_after, duration_played, completed, source, etc.)
2. **Recalcula `streaks`** do usuário (current_streak, longest_streak, last_session_date) com base na data da sessão
3. **Incrementa `sessions.play_count`** quando `completed = true`
4. **Verifica critérios de `achievements`** e insere em `user_achievements` se algum critério foi atingido
5. **Atualiza `user_programs`** quando `program_id` não é nulo e `completed = true`: incrementa `current_day`, e se for a última sessão do programa, marca `status = completed` e preenche `completed_at`

Vantagens desta abordagem: transação única (tudo funciona ou nada funciona), sem race conditions entre triggers independentes, mais fácil de debugar, e o client faz uma única chamada RPC em vez de um INSERT que dispara efeitos colaterais opacos.

O client **nunca** manipula `streaks`, `play_count`, `user_achievements` ou `user_programs.current_day` diretamente, tudo passa pela RPC.

### RPC — `get_mood_insights`

RPC que retorna insights adaptativos baseados nos dados de humor do usuário. Chamada pela tela de Perfil e pela lógica de recomendação:

1. **Calcula `mood` médio por categoria** nos últimos 14 dias (média de `mood_after` agrupada por `sessions.category`).
2. **Identifica a categoria com maior impacto positivo** no humor do usuário.
3. **Retorna JSON** com: `best_category`, `best_mood`, `total_sessions_14d`, `avg_mood_after`, `recommendation_text` (template preenchido server-side — ex: "Suas sessões de respiração melhoraram seu humor 40% mais que body scan nas últimas 2 semanas").

O client usa esse retorno para:

- Exibir o Weekly Insight Card no Perfil com dados reais (não templates genéricos).
- Sugerir ajustes no plano: "Quer que priorizemos sessões de [best_category]?"
- Alimentar a seção "Recomendados para Você" com conteúdo personalizado por eficácia comprovada nos dados do próprio usuário.

### Regra de Paginação

Toda query de listagem no app deve implementar paginação com limite padrão de 20 itens por página. Isso se aplica a:

- Listagem de `sessions` (catálogo, busca, populares)
- Listagem de `programs` (por categoria, recomendados)
- Listagem de `session_logs` (histórico)
- Listagem de `program_reviews`

A paginação usa cursor-based pagination (offset + limit via `.range()` do Supabase) para evitar problemas com dados inseridos entre páginas. O frontend implementa scroll infinito com loading indicator no rodapé da lista.

### Edge Functions

- Edge Function `revenuecat-webhook`: recebe webhook do RevenueCat para todas as transações (assinaturas e compras avulsas de programas). Valida payload via shared secret. Para assinaturas → atualiza `profiles.subscription_status`. Para compra avulsa de programa → cria registro em `user_programs` com `purchase_source = individual` e `purchased_at`

### Seed Data

- Popular tabela `sessions` com conteúdo inicial (mínimo: 30 sessões cobrindo todos os tipos, categorias e tags)
- Popular tabela `programs` com pelo menos 4 programas iniciais (1 por categoria, mix de access_type)
- Popular tabela `program_sessions` com a relação programa → sessões ordenadas por dia
- Popular tabela `achievements` com as conquistas definidas no PRD (atualizada, ver Fase 8)
- Criar buckets no Cloudflare R2 para áudios e thumbnails

---

## Fase 2: Autenticação & Onboarding

**Objetivo:** Implementar o fluxo completo de 8 telas de onboarding + cadastro, gerando o plano de 21 dias ao final.

### Tarefas

- **Tela 1 — Boas-vindas:** Fundo gradiente com a primária, animação Lottie em loop, botão "Começar", texto de consentimento LGPD com links (Política de Privacidade e Termos de Uso em WebView), sem botão de voltar
- **Tela 2 — Primary Goal:** 4 cards grandes (dormir melhor, reduzir ansiedade, focar mais, melhorar humor), seleção única
- **Tela 3 — Life Context:** Chips de seleção múltipla (trabalho remoto, estudante, mãe/pai, empreendedor, escritório, outro)
- **Tela 4 — Meditation Experience:** 3 opções (nunca tentei, tentei mas parei, pratico às vezes)
- **Tela 5 — Preferred Time:** 4 cards de horário (manhã, tarde, noite, antes de dormir)
- **Tela 6 — Session Duration:** Slider visual com stops em 3, 5, 10 e 15 min, texto dinâmico reativo ao valor
- **Tela 7 — Cadastro (Lead Capture):** Antes de gerar o plano, captura o lead. Headline: "Quase lá! Crie sua conta para salvar seu plano." Formulário de email/senha, botão de Google Sign-In via Supabase Auth. Essa inversão (cadastro antes do plano) garante que mesmo se o usuário abandonar na tela seguinte, o lead já foi capturado. O tom é de continuidade, não de barreira.
- **Tela 8 — Geração do Plano:** Animação Lottie de construção, 3 textos em sequência (intervalo de 600ms), duração total de 3s. Em background: lógica de geração do plano baseada em `primaryGoal` + `sessionDuration` + `meditationExperience`. Ao concluir, exibe preview do plano (3 primeiros cards com ícone, título e duração) e botão "Começar meu plano" que navega para a Home.

### Lógica de Geração do Plano

- Mapear `primaryGoal` → templates de semanas 1/2/3 (tipos de sessão e faixas de duração conforme PRD)
- Filtrar catálogo `sessions` por tipo + duração (máx 130% do `sessionDuration` escolhido)
- Cada semana do plano inclui 2–3 micro-práticas intercaladas entre sessões principais
- Montar array `sessions_order` com 21 entries (day → session_id)
- Salvar em `user_plans`

### Pós-cadastro (executado na Tela 7)

- Criar conta via Supabase Auth (email/senha ou Google)
- Salvar onboarding_data no `profiles` (respostas das telas)
- Registrar `consent_accepted_at` e `terms_version`

### Pós-geração do plano (executado na Tela 8)

- Gerar plano com a lógica descrita abaixo
- Criar registro em `user_plans` com `sessions_order` preenchido
- Marcar `onboarding_completed = true`
- Navegar para Home

---

## Fase 3: Player de Áudio

**Objetivo:** Ter o player funcional como camada flutuante sobre todas as tabs, com mini-player, check-ins de humor e controle de dois canais de áudio.

### Tarefas

- Configurar `just_audio` com dois AudioPlayers com papéis distintos:
    - **Player Principal (Narração):** É o único player integrado ao `audio_service`. Ele controla a tela de bloqueio do iOS/Android (lock screen controls), as notificações de mídia e o comportamento de interrupção de áudio do sistema. É ele quem responde a play/pause dos fones de ouvido e da Central de Controle/Notification Shade.
    - **Player Secundário (Trilha Ambiente):** Player estritamente interno, sem integração com `audio_service`. Opera como ouvinte (listener) dos estados do Player Principal — quando o principal dá play, o secundário dá play; quando o principal pausa, o secundário pausa; quando o principal faz seek, o secundário não faz seek (trilha ambiente é contínua). O volume do secundário é independente e controlado pelo overlay de volume do app.
- Implementar tela do player completo na rota `/session/:id` como overlay (não tab)
- Background dinâmico por tipo de sessão (azul escuro/sono, roxo/meditação, cinza-azul/ambiente)
- Thumbnail quadrada com bordas arredondadas com animação de pulso sincronizada ao estado de reprodução
- Seekbar com scrubber arrastável, tempo decorrido e tempo total
- Controles: retroceder 10s, play/pause, avançar 10s
- Overlay de volume com dois sliders independentes (voz e fundo)
- Timer de sono (apenas quando o type == sleep): ícone de lua → bottom sheet com 15/30/45/60 min ou fim do áudio, fade out de 60s
- Mini-player fixo no rodapé (thumbnail, play/pause, barra de progresso) quando player é minimizado
- Tela de conclusão: animação Lottie, mensagem, check-in pós-sessão (5 emojis → salva `mood_after`)
- Salvamento automático de progresso local a cada 5 segundos (Hive)
- Card "Continuar de onde parou" ao retornar ao app com sessão interrompida
- Lógica de fade out de 3s ao final natural do áudio
- Card da próxima sessão na tela de conclusão — se veio de um programa, mostra próxima sessão do programa; se veio do plano, mostra próxima do plano ("Iniciar próxima" / "Fechar")
- Audio service para reprodução em background (usuário pode sair do app sem o áudio parar)
- Na tela do player (abaixo dos controles, em área scrollável), exibir o `science_note` da sessão quando disponível — texto curto de 2–3 linhas com embasamento científico em linguagem acessível. Exibido com ícone de lâmpada e fundo sutil

---

## Fase 4: Home

**Objetivo:** Montar a tela principal com as 4 seções + banner de sessão pausada.

### Tarefas

- Header com saudação dinâmica por horário (Bom dia/tarde/noite + nome + emoji) e badge de streak
- Card do dia atual do plano (número do dia, título, duração, botão Iniciar/Concluído/Rever)
    - Lógica de dias pulados: mostrar próxima sessão pendente sem mensagem negativa
- Streak calendar: 7 círculos (últimos 7 dias), preenchido = sessão concluída, hoje pulsa se pendente
- Seção Micro-Práticas Rápidas: Scroll horizontal de 4–6 cards compactos de micro-práticas (ícone + título + duração "60s"), filtrando pelo horário atual — manhã mostra micro-práticas de foco e energia, tarde mostra de pausa e reset, noite mostra de relaxamento. Toque abre Player em modo micro-prática.
- Grid de sessões rápidas 2×3 (6 cards com emoji + label), toque navega para tab Mente com situação expandida
- Banner "Continuar de onde parou" no topo quando há sessão com progresso salvo
- Seção "Programa em andamento" (se o usuário tem um `user_programs` ativo): card compacto com thumbnail do programa, título, progresso ("Dia 4 de 14"), botão "Continuar". Aparece abaixo do card do plano de 21 dias. Se não há programa ativo, essa seção não aparece.
- Card de Insight Adaptativo (condicional): Aparece após o usuário completar pelo menos 7 sessões com check-in de humor. Exibe resultado da RPC `get_mood_insights` em formato compacto: "Suas sessões de [categoria] estão fazendo mais diferença para você 💡" com botão "Ver mais" → navega para Perfil > Progresso. Máx 1 card desse tipo visível na Home, atualizado semanalmente.

---

## Fase 5: Tab Sono

**Objetivo:** Experiência imersiva de sono com histórias, sons ambiente, timer e registro.

### Tarefas

- Fundo escuro com animação de estrelas em loop
- Scroll horizontal de histórias para dormir (thumbnail, título, duração)
- Grid 3×2 de sons ambiente (Chuva na Floresta, Fogueira, Café com Conversa, Floresta à Noite, Ruído Branco, Brown Noise)
- Sons ambiente: abre Player em modo loop infinito (sem barra de progresso, apenas pause + timer)
- Card do timer de sono → bottom sheet (15/30/45/60 min ou fim do áudio)
- Mini gráfico de 7 barras verticais (duração estimada de sono das últimas 7 noites via `sleep_logs`)
- Banner de registro de sono quando ontem não tem log: bottom sheet com hora dormiu, hora acordou, slider 1–5 estrelas → salva em `sleep_logs`

---

## Fase 6: Tab Mente

**Objetivo:** Catálogo de sessões por situação emocional com busca local.

### Tarefas

- Barra de busca no topo: filtragem local por tags (sem request por tecla)
- Grid de situações 2 colunas (8 cards: icon, label, contagem de sessões)
- Expansão inline ao tocar em situação (não navega para outra tela), mostra lista de sessões com thumbnail, título, duração
- Toque em sessão → abre Player
- Seção "Populares esta semana": 5 sessões com maior `play_count` nos últimos 7 dias (scroll horizontal), oculta para usuários com menos de 3 sessões completadas
- Seção "Para começar": sessões com `difficulty == beginner`
- Seção "Micro-Práticas": Scroll horizontal com as micro-práticas (`type == micro`), diferenciadas visualmente com badge "30s" ou "60s" e cor do Pilar Dia. Posicionada abaixo de "Para começar".

---

## Fase 7: Tab Programas

**Objetivo:** Catálogo de programas temáticos com diferentes modelos de acesso (gratuito, incluído na assinatura, compra avulsa) e acompanhamento de progresso.

### Conceito

A tab de Programas é onde o app entrega profundidade. Enquanto a Home oferece o plano diário e a tab Mente oferece sessões avulsas, os Programas são jornadas completas com começo, meio e fim — desenhados por especialistas — que atacam um problema específico com método e sequência. É também o principal canal de upsell além da assinatura.

### Modelo de Acesso (2 níveis)

- **Assinatura** (`access_type == subscription`): Incluído no plano premium. Assinantes acessam sem custo extra.
- **Compra avulsa** (`access_type == paid`): Programas premium de especialistas vendidos individualmente via RevenueCat. Exemplo: "Programa de Sono com Dra. Fulana — 21 Dias" (R$49,90), "Journaling Guiado com Psicólogo — 30 Dias" (R$39,90).

### Estrutura da Tela

A tela tem cinco seções empilhadas verticalmente em scroll.

**Seção 1 — Programas em Andamento (condicional)**
Aparece somente se o usuário tem pelo menos um `user_programs` com `status == active`. Exibe um scroll horizontal de cards compactos, cada um mostrando: thumbnail do programa, título, barra de progresso linear com percentual ("Dia 8 de 21 — 38%"), e botão "Continuar" que navega para a tela de detalhe do programa. Se não há programa ativo, essa seção inteira é omitida.

**Seção 2 — Destaque**
Um card grande em formato banner com imagem de capa, título, subtítulo, nome do autor e um badge indicando o tipo de acesso: "Incluído" (cor primária, para assinantes), ou preço "R$49,90" (dourado). Esse banner exibe o programa com `is_featured == true` e maior `sort_order`. Ao tocar, abre a tela de detalhe do programa.

**Seção 3 — Por Categoria (4 seções horizontais)**
Quatro seções, uma para cada categoria, cada uma com título de seção e scroll horizontal de cards:

- 🌙 **Sono** — programas com `category == sono`
- 💆 **Ansiedade** — programas com `category == ansiedade`
- 🪷 **Autoconhecimento** — programas com `category == autoconhecimento`
- 🧑‍⚕️ **Especialistas** — programas com `category == especialista`

Cada card mostra: thumbnail quadrada, título, autor, duração ("14 dias"), badge de acesso (Incluído ou Premium), e rating médio com número de reviews se houver dados. Cards de programas pagos avulsos têm um sutil destaque visual (borda dourada ou badge diferenciado) para comunicar que são conteúdos exclusivos.

**Seção 4 — Concluídos (condicional)**
Aparece somente se o usuário tem pelo menos um `user_programs` com `status == completed`. Scroll horizontal de cards menores mostrando os programas finalizados, com a data de conclusão e o rating que o usuário deu. Ao tocar, abre o detalhe do programa com opção de refazer.

**Seção 5 — Recomendados para Você**
Lista horizontal de até 5 programas filtrados por `primary_goal` do usuário (salvo no onboarding). Se o `primaryGoal` é sono, prioriza programas de sono; se é ansiedade, prioriza ansiedade; e assim por diante. Exclui programas já em andamento ou concluídos.

### Tela de Detalhe do Programa (`/program/:id`)

Tela dedicada aberta ao tocar em qualquer card de programa. Layout:

- **Header:** Imagem de capa em modo hero (ocupa topo da tela), com overlay gradiente escuro para legibilidade
- **Informações do autor:** Avatar circular, nome, bio curta (1 linha)
- **Descrição:** Texto do programa com expand/collapse ("Ver mais") se ultrapassar 4 linhas
- **Números:** Três chips inline — duração total em dias, número de sessões, duração média por sessão
- **O que você vai aprender:** Lista de 3–5 itens curtos (vindos de um campo `highlights` jsonb na tabela `programs`, ou extraídos da description)
- **Lista de sessões:** Cards empilhados verticalmente, um por dia, mostrando: número do dia, título da sessão, duração, e status (concluída com check verde ou disponível). Sessões bônus (`is_bonus == true`) aparecem separadas abaixo da lista principal com label "Conteúdo Extra"
- **Reviews:** Se houver reviews em `program_reviews`, mostra rating médio com estrelas, número de reviews, e as 3 mais recentes. Se não houver, seção omitida
- **Botão principal fixo no rodapé:** O botão muda de acordo com o estado:
    - Programa não iniciado + acesso liberado → "Começar Programa"
    - Programa não iniciado + `access_type == paid` + não comprado → "Comprar por R$XX,XX". Ativa IAP
    - Programa em andamento → "Continuar — Dia X"
    - Programa concluído → "Refazer Programa"

### Fluxo de Compra Avulsa (Programas Pagos)

1. Usuário toca em "Comprar por R$XX,XX" na tela de detalhe
2. App inicia compra via RevenueCat SDK (`purchases_flutter`), que aciona o IAP nativo da loja (App Store / Google Play) com o produto correspondente ao `revenuecat_product_id` do programa
3. RevenueCat processa o pagamento via loja nativa e retorna entitlement atualizado
4. RevenueCat webhook → Edge Function `revenuecat-webhook`: identifica que é compra de produto avulso, cria registro em `user_programs` com `purchase_source = individual` e `purchased_at = now()`
5. App recebe confirmação do SDK, atualiza estado local via Riverpod, botão muda para "Começar Programa"
6. Nenhum restart necessário — a UI reage ao estado via Riverpod

### Fluxo de Reprodução dentro de um Programa

1. Usuário toca em "Continuar — Dia X" ou toca na sessão desbloqueada na lista
2. Player abre com a sessão correspondente. O `session_log` é criado com `source = program` e `program_id` preenchido
3. Ao concluir, tela de conclusão mostra check-in pós-sessão e em seguida o card da próxima sessão do programa
4. Trigger no banco atualiza `user_programs.current_day`
5. Ao concluir a última sessão, tela de celebração com animação especial: "Você concluiu [nome do programa]! 🎉" seguida de convite para deixar um review (5 estrelas + comentário opcional)
6. Produto físico contextual pós-conclusão (condicional): Após o review (ou skip do review), se existe um `product` com `trigger_contexts` contendo `"program_completed_[category]"` (ex: `"program_completed_sono"`), exibir um card de produto relacionado na tela de celebração. Card é discreto (abaixo da celebração, não modal). Se o usuário dispensa, registrar em `product_impressions` com `dismissed_at`. O mesmo produto não reaparece por 14 dias.

---

## Fase 8 — Tab Perfil

**Objetivo:** Dashboard de progresso + configurações de conta.

### Sub-aba Progresso

- Weekly Insight Card: card com gradiente + ícone lâmpada, texto gerado localmente via templates + dados da semana (sessões, humor, programas em andamento)
- Grid de stats 2×3: sessões da semana, total minutos, streak, média sono 7d, programas em andamento, média humor pós-sessão — cada célula com número grande + variação vs semana anterior
- Gráfico humor: linhas nos últimos 14 dias, eixo Y 1–5, gaps sem interpolação
- Calendário de streak mensal: grid de dias, colorido por intensidade (cinza/30% primária/100% primária), tooltip ao tocar com sessões e minutos
- Badges: ícones circulares, coloridos se desbloqueados, cinza com cadeado se não. Conquistas atualizadas (sem as de Foco):
    - Primeira Meditação (concluir qualquer sessão)
    - 7 Dias Seguidos (streak de 7)
    - 21 Dias Completos (completar o plano)
    - Dormidor (registrar 7 noites de sono)
    - Explorador (iniciar 3 programas diferentes)
    - Dedicado (concluir 1 programa inteiro)
    - 1 Hora Meditada (acumular 60 minutos)
    - Madrugador (meditar antes das 7h)
    - Notívago (meditar depois das 22h)
- Próxima conquista com barra de progresso. Tela de celebração ao desbloquear com botão "Compartilhar" → imagem 1080×1920 via `RenderRepaintBoundary` + `share_plus`
- Ao desbloquear conquistas específicas (Dormidor, 21 Dias Completos, Dedicado), exibir um card discreto de produto relacionado abaixo da celebração. Filtrado por `products.trigger_contexts` contendo `"achievement_[key]"`. Registra impressão em `product_impressions`. Regra anti-spam: mesmo produto não reaparece por 14 dias se dispensado.

### Sub-aba Conta

- Seção Notificações: toggle + time picker
- Seção Conta: email, alterar senha (Supabase Auth), sair com confirmação
- Seção Assinatura: status, data renovação, gerenciar assinatura
- Seção Compras: lista de programas comprados avulsos com data de compra (só aparece se houver compras)
- Seção Idioma: seletor (pt-BR, en, es)
- Seção Sobre: Política de Privacidade, Termos de Uso, versão, enviar feedback
- Botão "Excluir minha conta" em vermelho no final. Várias etapas de confirmação.

---

## Fase 9 — Paywall & Assinatura (RevenueCat + Hotmart)

**Objetivo:** Tela de oferta contextualizada + integração de pagamento nativo via RevenueCat (App Store / Google Play) e webhook Hotmart para vendas externas.

### Arquitetura de Pagamentos (CRÍTICO)

O app utiliza dois canais de monetização com papéis distintos:

- **RevenueCat (dentro do app):** Processa todas as assinaturas e compras avulsas feitas dentro do app via IAP nativo (Apple App Store / Google Play). O SDK `purchases_flutter` do RevenueCat gerencia entitlements, trials, renovações e restauração de compras.
- **Hotmart (fora do app):** Recebe compras feitas externamente — landing pages, tráfego web, campanhas de email. O webhook da Hotmart comunica essas compras ao Supabase via Edge Function para liberar o acesso no app. Hotmart **nunca** é chamada diretamente de dentro do app.

### Tarefas

- Implementar tela de Paywall de assinatura como modal bottom-up
- Header personalizado com dado real do usuário (streak, minutos meditados — nunca headline genérico)
- 3 bullets de benefícios concretos
- Seletor de planos: mensal (R$29,90) e anual (R$149,90 / R$202,80 mês) — anual selecionado por padrão com badge "Mais popular"
- Botão principal: "Começar 7 dias grátis" (se trial disponível) ou "Assinar agora"
- Sub-texto com data do fim do trial
- **Integração RevenueCat:**
    - Configurar produtos no App Store Connect e Google Play Console (assinatura mensal, anual, e produtos avulsos para programas pagos)
    - Configurar offerings e entitlements no dashboard do RevenueCat
    - Implementar `purchases_flutter`: inicialização no app start, identificação do usuário com Supabase UID, listener de estado de assinatura
    - Ao confirmar compra: RevenueCat processa o IAP nativo, retorna entitlement atualizado, app atualiza estado local via Riverpod imediatamente — sem restart
    - Restauração de compras: botão "Restaurar compra" chama `Purchases.restorePurchases()`
    - RevenueCat webhook → Supabase Edge Function: atualiza `profiles.subscription_status` server-side para manter banco sincronizado
- **Integração Hotmart (apenas vendas externas):**
    - Edge Function `hotmart-webhook`: recebe callback de compras feitas via web/landing page. Valida payload. Se for compra avulsa de programa (fora do app) → cria registro em `user_programs` com `purchase_source = individual` e `purchased_at`
    - Hotmart **não** é invocada de dentro do app em nenhum momento
- Lógica de entitlement: verificar `subscription_status`. Para programas pagos: verificar se existe `user_programs` com `purchased_at` preenchido ou se RevenueCat retorna o entitlement correspondente

---

## Fase 10 — Notificações

**Objetivo:** Implementar notificações via OneSignal (push remoto) para os 3 tipos de notificação do app.

### Tarefas

- Integrar OneSignal SDK (`onesignal_flutter`) no app: inicialização no app start, registro do device token, identificação do usuário com Supabase UID via `setExternalUserId`
- Configurar projetos no dashboard do OneSignal (iOS + Android) com certificados APNs e Firebase Cloud Messaging
- **Notificação diária:** Configurada como scheduled notification via OneSignal API. Horário definido pelo usuário no onboarding/configurações. Título varia por horário (manhã/tarde/noite com emojis). Deep link para sessão do dia. Ao alterar horário nas configurações, cancela a anterior e recria via API.
- **Notificação de reengajamento:** Implementada via OneSignal Segments ou Automated Messages: se o usuário não abre o app por 3 dias → push às 20h com mensagem motivacional. Se 7 dias → deep link para sessão mais curta. Configurado via tags do OneSignal atualizadas a cada abertura do app (`last_session_date`, `days_inactive`).
- **Notificação Weekly Insight:** Toda segunda-feira 8h via OneSignal scheduled message. Deep link para `/profile/progress`.
- Solicitar permissão de notificação no momento adequado (após onboarding, não antes). Usar o prompt nativo do OneSignal com soft-prompt customizado antes do alerta do sistema.
- Tratar caso de permissão negada (mostrar link para configurações do sistema na tela de Conta)
- Configurar tags do OneSignal para segmentação futura: `primary_goal`, `subscription_status`, `streak_count`, `last_session_date` — atualizadas em eventos relevantes do app

---

## Fase 11 — Analytics & Monitoramento

**Objetivo:** Instrumentar eventos de funil e crash reporting.

### Tarefas

- Integrar PostHog SDK
- Implementar eventos:
    - `onboarding_step_completed` — `{ step: int, primaryGoal: String }`
    - `session_started` — `{ contentId, module, source, isPremium }`
    - `session_completed` — `{ contentId, durationPlayed, moodBefore, moodAfter }`
    - `paywall_viewed` — `{ trigger: String }`
    - `subscription_started` — `{ plan: String, revenue: double }`
    - `streak_milestone` — `{ days: int }`
    - `program_started` — `{ programId, category, accessType }`
    - `program_completed` — `{ programId, category, daysToComplete }`
    - `program_purchased` — `{ programId, price, isSubscriber }`
    - `program_review_submitted` — `{ programId, rating }`
- Integrar Sentry para crash reporting
- Validar integração OneSignal (já implementada na Fase 10): confirmar que eventos de push (recebido, aberto, dispensado) estão sendo registrados no PostHog para análise de eficácia das notificações

---

## Fase 12 — LGPD, i18n & Polimento

**Objetivo:** Conformidade legal, internacionalização e qualidade final.

### Tarefas

- Validar consentimento LGPD: `consent_accepted_at` e `terms_version` salvos corretamente
- Redigir Política de Privacidade e Termos de Uso (dados coletados, finalidade, retenção, não-venda de dados de saúde mental)
- Hospedar documentos e exibir em WebView
- Implementar exclusão de conta: deletar dados em cascata em até 30 dias, confirmar com o usuário
- Auditar strings: garantir zero strings hardcoded, tudo via `AppLocalizations`
- Testes de widgets e integração para fluxos críticos (onboarding, player, paywall, compra de programa)
- Performance: verificar tempo de cold start, uso de memória com áudio em background

---

## Dependências entre Fases (Resumo Visual)

```
Fase 0 (Fundação)
  └─→ Fase 1 (Banco de Dados)
        └─→ Fase 2 (Auth & Onboarding)
              └─→ Fase 3 (Player de Áudio)
                    ├─→ Fase 4 (Home)
                    │     └─→ Fase 10 (Notificações)
                    ├─→ Fase 5 (Sono)
                    ├─→ Fase 6 (Mente)
                    ├─→ Fase 7 (Programas)
                          │
              Fases 4–7 ──┴─→ Fase 8 (Perfil)
                                └─→ Fase 9 (Paywall & RevenueCat/Hotmart)
                                      └─→ Fase 11 (Analytics)
                                            └─→ Fase 12 (LGPD & Polimento)
```

---

## Notas para a IA Implementadora

1. **Nunca pule a fase de banco de dados.** Todas as tabelas, RLS e a RPC `complete_session` devem existir antes de qualquer tela.
2. **O Player tem dois AudioPlayers com papéis distintos.** O Principal (narração) é o único integrado ao `audio_service` para lock screen / fones. O Secundário (trilha ambiente) é listener do Principal — nunca opera independente.
3. **Onboarding captura o lead na Tela 7, antes do plano.** A Tela 8 gera e exibe o plano. Se o usuário abandonar na Tela 8, o cadastro já foi feito.
4. **Toda string visível passa por i18n.**
5. **Streak e progresso são calculados pela RPC, nunca no client.** O client chama `complete_session` uma vez e a RPC cuida de tudo (streak, play_count, achievements, progresso de programa) em transação atômica.
6. **Fases 4, 5, 6 e 7 podem ser paralelas** entre si — todas dependem apenas do Player (Fase 3) estar pronto.
7. **Programas têm 2 níveis de acesso distintos.** A lógica de entitlement precisa distinguir: subscription (requer assinatura ativa), paid (requer compra individual via IAP). Nunca misturar essas verificações.
8. Programas `paid` exigem compra separada mesmo para assinantes.
9. **IAP nativo é obrigatório dentro do app.** RevenueCat processa todas as compras feitas no app (assinaturas e programas avulsos) via Apple App Store / Google Play. Hotmart é usado **apenas** para vendas feitas fora do app (landing pages, web). Abrir checkout da Hotmart via WebView dentro do app causa rejeição nas lojas.
10. **Cor primária é `#00879A`.** Todos os elementos de destaque (botões, ícones ativos, progresso, badges) usam esta cor. Gradientes contextuais (sono, meditação, ambiente) são harmonizados com ela.
11. **Paginação em toda listagem.** Limite de 20 itens por página, cursor-based, com scroll infinito no frontend. Isso inclui sessões, programas, logs e reviews.
12. **Otimização de Funil (OTO Pós-Onboarding).** Imediatamente após a Tela 8 (Geração do Plano), exiba o Paywall configurado como uma One-Time Offer (Oferta Única) oferecendo o plano anual. O racional: o usuário acabou de ver o plano personalizado gerado para ele — o valor percebido está no pico.
13. **Resiliência do Estado de Onboarding.** Configure a rota inicial no GoRouter para tratar interrupções. Se o usuário estiver autenticado (`auth.currentUser != null`) mas a flag `onboarding_completed == false` — por exemplo, o app foi fechado no meio da animação da Tela 8, ou o sistema matou o processo — o fluxo deve pular o quiz (telas 2 a 7, cujas respostas já estão salvas no `profiles`) e renderizar a Tela 8 diretamente para montar e exibir o plano pendente. Nunca forçar o usuário a refazer o quiz.
14. **Escalabilidade do Banco de Dados.** Configure Table Partitioning nativo do PostgreSQL no Supabase para a tabela `session_logs` utilizando particionamento mensal (ex: `session_logs_2026_01`, `session_logs_2026_02`). Essa é a tabela com maior volume de escrita e leitura do sistema — cada sessão concluída gera um registro, e o dashboard de Perfil consulta os últimos 7–14 dias a cada abertura. Sem particionamento, table scans ficam progressivamente mais lentos conforme o app escala. Com particionamento mensal, as queries analíticas do Perfil só tocam 1–2 partições, mantendo a performance constante mesmo com milhões de registros.