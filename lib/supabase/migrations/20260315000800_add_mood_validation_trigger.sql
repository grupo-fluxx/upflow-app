-- Add trigger to validate mood_after on session_logs
-- Ensures database-level constraint that mood_after is between 1-5

begin;

-- Drop existing trigger if any
drop trigger if exists trg_session_logs_validate_mood_after on public.session_logs;

-- Drop existing function if any
drop function if exists validate_mood_after();

-- Create trigger function
create function validate_mood_after()
returns trigger
language plpgsql
as $$
begin
  -- Allow NULL (mood not yet collected)
  if new.mood_after is not null then
    if new.mood_after < 1 or new.mood_after > 5 then
      raise exception 'mood_after must be between 1 and 5, got %', new.mood_after
        using hint = 'Mood rating scale: 1=Very negative, 2=Negative, 3=Neutral, 4=Positive, 5=Very positive',
              errcode = 'check_violation';
    end if;
  end if;

  return new;
end;
$$;

-- Create trigger on INSERT
create trigger trg_session_logs_validate_mood_after_insert
before insert on public.session_logs
for each row
execute function validate_mood_after();

-- Create trigger on UPDATE
create trigger trg_session_logs_validate_mood_after_update
before update on public.session_logs
for each row
execute function validate_mood_after();

commit;
