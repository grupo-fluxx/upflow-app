-- Add soft-delete column to session_logs for audit trail preservation
begin;

-- Add deleted_at column to session_logs
alter table public.session_logs
add column deleted_at timestamptz;

-- Create index for soft-delete queries
create index idx_session_logs_not_deleted on public.session_logs(user_id, created_at desc)
where deleted_at is null;

-- Add helper function to soft-delete session logs
create or replace function public.soft_delete_session_log(log_id uuid)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.session_logs
  set deleted_at = now()
  where id = log_id and deleted_at is null;

  return true;
exception when others then
  return false;
end;
$$;

commit;
