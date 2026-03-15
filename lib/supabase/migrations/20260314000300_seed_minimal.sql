-- Phase 1 (AGENTS.md) — Minimal seed to unblock onboarding plan generation.
-- NOTE: Replace URLs with your Cloudflare R2 public URLs when ready.

begin;

-- Sessions (mix of types, categories, durations)
insert into public.sessions (id, title, description, narrator, audio_url, thumbnail_url, duration_seconds, type, category, tags, difficulty, is_standalone, science_note)
values
  (gen_random_uuid(), 'Respiração 4-7-8 (Express)', 'Micro-prática para acalmar o sistema nervoso em 60s.', 'Narrador(a)', 'https://example.com/audio/breathe_478.mp3', 'https://example.com/img/breathe_478.jpg', 60, 'micro', 'breathing', array['ansiedade','micro'], 'beginner', true, 'Respiração lenta ajuda a regular a resposta ao estresse.'),
  (gen_random_uuid(), 'Body Scan (5 min)', 'Varredura corporal curta para aterrissar no presente.', 'Narrador(a)', 'https://example.com/audio/bodyscan_5.mp3', 'https://example.com/img/bodyscan_5.jpg', 300, 'meditation', 'body_scan', array['atenção','relaxamento'], 'beginner', true, null),
  (gen_random_uuid(), 'Mindfulness (10 min)', 'Prática de atenção plena para clareza e foco.', 'Narrador(a)', 'https://example.com/audio/mindfulness_10.mp3', 'https://example.com/img/mindfulness_10.jpg', 600, 'meditation', 'mindfulness', array['foco','mente'], 'beginner', true, null),
  (gen_random_uuid(), 'Sono Profundo (História - 15 min)', 'História curta para iniciar o wind-down.', 'Narrador(a)', 'https://example.com/audio/sleep_story_15.mp3', 'https://example.com/img/sleep_story_15.jpg', 900, 'sleep', 'sleep_story', array['sono','rotina'], 'beginner', true, null),
  (gen_random_uuid(), 'Chuva & Vento (10 min)', 'Som ambiente para relaxamento e sono.', 'Narrador(a)', 'https://example.com/audio/rain_wind_10.mp3', 'https://example.com/img/rain_wind_10.jpg', 600, 'ambient', 'rain', array['ambiente','sono'], 'beginner', true, null),
  (gen_random_uuid(), 'Grounding 5-4-3-2-1 (90s)', 'Grounding rápido para reduzir ansiedade.', 'Narrador(a)', 'https://example.com/audio/grounding_90.mp3', 'https://example.com/img/grounding_90.jpg', 90, 'micro', 'grounding', array['ansiedade','micro'], 'beginner', true, null),
  (gen_random_uuid(), 'Respiração Coerente (5 min)', 'Respiração cadenciada para estabilizar o humor.', 'Narrador(a)', 'https://example.com/audio/coherent_5.mp3', 'https://example.com/img/coherent_5.jpg', 300, 'meditation', 'breathing', array['humor','ansiedade'], 'beginner', true, null),
  (gen_random_uuid(), 'Foco Antes da Reunião (3 min)', 'Micro sessão de foco para entrar em modo execução.', 'Narrador(a)', 'https://example.com/audio/focus_3.mp3', 'https://example.com/img/focus_3.jpg', 180, 'meditation', 'focus', array['dia','foco'], 'beginner', true, null),
  (gen_random_uuid(), 'Relaxamento Progressivo (10 min)', 'Solte tensão do corpo gradualmente.', 'Narrador(a)', 'https://example.com/audio/pmr_10.mp3', 'https://example.com/img/pmr_10.jpg', 600, 'meditation', 'relaxation', array['tensão','sono'], 'beginner', true, null),
  (gen_random_uuid(), 'Antes de Dormir (5 min)', 'Fechamento do dia e transição para o sono.', 'Narrador(a)', 'https://example.com/audio/winddown_5.mp3', 'https://example.com/img/winddown_5.jpg', 300, 'sleep', 'wind_down', array['sono'], 'beginner', true, null)
on conflict do nothing;

-- Achievements (minimal)
insert into public.achievements (key, title, description, emoji, criteria_type, criteria_value)
values
  ('first_session', 'Primeira sessão', 'Você completou sua primeira sessão.', '✨', 'sessions_completed', 1),
  ('streak_3', 'Sequência de 3 dias', 'Você praticou por 3 dias seguidos.', '🔥', 'streak', 3),
  ('sessions_10', '10 sessões', 'Você completou 10 sessões.', '🏁', 'sessions_completed', 10)
on conflict (key) do nothing;

-- Programs (minimal) + program_sessions mapping
with inserted_programs as (
  insert into public.programs (id, title, subtitle, description, category, duration_days, access_type, difficulty, is_featured, sort_order, method_pillar)
  values
    (gen_random_uuid(), '21 Dias — Base do Método (Mente)', 'Comece com o essencial', 'Trilha introdutória para ansiedade e foco.', 'mente', 21, 'subscription', 'beginner', true, 1, 'mente'),
    (gen_random_uuid(), 'Sono em 7 Noites', 'Wind-down consistente', 'Uma semana para melhorar a consistência do sono.', 'sono', 7, 'subscription', 'beginner', true, 2, 'sono')
  on conflict do nothing
  returning id, title
)
select 1;

-- NOTE: For a real seed, you should fill program_sessions with specific session IDs.
-- This minimal seed intentionally avoids hardcoding UUIDs from sessions above.

commit;
