-- Enforce: program_reviews can only be created if the user completed the program.

begin;

create or replace function public.guard_program_review_insert()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_status text;
begin
  if auth.uid() is null then
    raise exception 'Not authenticated';
  end if;

  if auth.uid() <> new.user_id then
    raise exception 'Cannot create review for another user';
  end if;

  select status into v_status
  from public.user_programs
  where user_id = new.user_id and program_id = new.program_id;

  if v_status is distinct from 'completed' then
    raise exception 'Program must be completed before creating a review';
  end if;

  return new;
end;
$$;

revoke all on function public.guard_program_review_insert() from public;

do $$
begin
  if not exists (select 1 from pg_trigger where tgname = 'trg_guard_program_review_insert') then
    create trigger trg_guard_program_review_insert
    before insert on public.program_reviews
    for each row execute function public.guard_program_review_insert();
  end if;
end;
$$;

commit;
