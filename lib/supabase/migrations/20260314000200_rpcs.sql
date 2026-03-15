-- Phase 1 (AGENTS.md) — RPCs

begin;

-- RPC: complete_session
-- Encapsulates post-completion logic in a single transaction.
create or replace function public.complete_session(
  p_session_id uuid,
  p_program_id uuid default null,
  p_started_at timestamptz default now(),
  p_completed_at timestamptz default null,
  p_duration_played int default 0,
  p_mood_after int default null,
  p_completed boolean default true,
  p_progress_seconds int default 0,
  p_source text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_log_id uuid;
  v_session_date date;
  v_prev_date date;
  v_new_current int;
  v_longest int;
  v_total_completed bigint;
  v_program_days int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Not authenticated';
  end if;

  -- 1) Insert session_log
  insert into public.session_logs(
    user_id, session_id, program_id, started_at, completed_at,
    duration_played, mood_after, completed, progress_seconds, source
  ) values (
    v_user_id, p_session_id, p_program_id, p_started_at, p_completed_at,
    coalesce(p_duration_played, 0), p_mood_after, coalesce(p_completed, true), coalesce(p_progress_seconds, 0), p_source
  ) returning id into v_log_id;

  -- 2) Recalculate streaks
  if coalesce(p_completed, true) then
    v_session_date := (coalesce(p_completed_at, p_started_at, now()))::date;

    insert into public.streaks(user_id, current_streak, longest_streak, last_session_date, updated_at)
    values (v_user_id, 0, 0, null, now())
    on conflict (user_id) do nothing;

    select last_session_date, current_streak, longest_streak
    into v_prev_date, v_new_current, v_longest
    from public.streaks
    where user_id = v_user_id
    for update;

    if v_prev_date is null then
      v_new_current := 1;
    elsif v_prev_date = v_session_date then
      -- same day: keep
      v_new_current := v_new_current;
    elsif v_prev_date = (v_session_date - 1) then
      v_new_current := v_new_current + 1;
    else
      v_new_current := 1;
    end if;

    v_longest := greatest(coalesce(v_longest, 0), v_new_current);

    update public.streaks
    set current_streak = v_new_current,
        longest_streak = v_longest,
        last_session_date = v_session_date,
        updated_at = now()
    where user_id = v_user_id;

    -- 3) Increment sessions.play_count
    update public.sessions
    set play_count = play_count + 1
    where id = p_session_id;

    -- 4) Achievements unlock
    select count(*) into v_total_completed
    from public.session_logs
    where user_id = v_user_id and completed = true;

    insert into public.user_achievements(user_id, achievement_id, unlocked_at)
    select v_user_id, a.id, now()
    from public.achievements a
    where (
      (a.criteria_type = 'sessions_completed' and v_total_completed >= a.criteria_value)
      or
      (a.criteria_type = 'streak' and v_new_current >= a.criteria_value)
    )
    on conflict (user_id, achievement_id) do nothing;

    -- 5) Update user_programs progress if applicable
    if p_program_id is not null then
      select duration_days into v_program_days from public.programs where id = p_program_id;
      v_program_days := coalesce(v_program_days, 0);

      update public.user_programs
      set current_day = least(current_day + 1, greatest(v_program_days, 1)),
          status = case
            when v_program_days > 0 and (current_day + 1) >= v_program_days then 'completed'
            else status
          end,
          completed_at = case
            when v_program_days > 0 and (current_day + 1) >= v_program_days then now()
            else completed_at
          end,
          updated_at = now()
      where user_id = v_user_id and program_id = p_program_id;
    end if;
  end if;

  return v_log_id;
end;
$$;

revoke all on function public.complete_session(uuid, uuid, timestamptz, timestamptz, int, int, boolean, int, text) from public;
grant execute on function public.complete_session(uuid, uuid, timestamptz, timestamptz, int, int, boolean, int, text) to authenticated;

-- RPC: get_mood_insights
create or replace function public.get_mood_insights()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_best_category text;
  v_best_mood numeric;
  v_total_sessions int;
  v_avg_mood numeric;
  v_reco text;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Not authenticated';
  end if;

  with base as (
    select sl.mood_after, s.category
    from public.session_logs sl
    join public.sessions s on s.id = sl.session_id
    where sl.user_id = v_user_id
      and sl.completed = true
      and sl.mood_after is not null
      and sl.created_at >= (now() - interval '14 days')
  ),
  agg as (
    select category, avg(mood_after)::numeric as avg_mood, count(*)::int as cnt
    from base
    group by category
  )
  select a.category, a.avg_mood
  into v_best_category, v_best_mood
  from agg a
  order by a.avg_mood desc nulls last, a.cnt desc
  limit 1;

  select count(*)::int, avg(mood_after)::numeric
  into v_total_sessions, v_avg_mood
  from (
    select mood_after
    from public.session_logs
    where user_id = v_user_id
      and completed = true
      and mood_after is not null
      and created_at >= (now() - interval '14 days')
  ) x;

  if v_best_category is null then
    v_reco := 'Faça algumas sessões nesta semana para liberarmos seus insights personalizados.';
  else
    v_reco := format(
      'Nas últimas 2 semanas, suas sessões de %s têm o melhor impacto no seu humor (média %.2f). Quer priorizar essa categoria no seu plano?',
      v_best_category,
      v_best_mood
    );
  end if;

  return jsonb_build_object(
    'best_category', v_best_category,
    'best_mood', v_best_mood,
    'total_sessions_14d', coalesce(v_total_sessions, 0),
    'avg_mood_after', v_avg_mood,
    'recommendation_text', v_reco
  );
end;
$$;

revoke all on function public.get_mood_insights() from public;
grant execute on function public.get_mood_insights() to authenticated;

commit;
