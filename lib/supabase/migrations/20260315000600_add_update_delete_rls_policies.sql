-- Explicit RLS policies for UPDATE and DELETE on session_logs
-- Replaces the generic "for all" policy with granular control

begin;

-- Drop the old generic policy
drop policy if exists "session_logs_crud_own" on public.session_logs;

-- SELECT: Users can see their own non-deleted logs
create policy "session_logs_select_own" on public.session_logs
for select using (auth.uid() = user_id and deleted_at is null);

-- INSERT: Users can create their own logs
create policy "session_logs_insert_own" on public.session_logs
for insert with check (auth.uid() = user_id);

-- UPDATE: Users can update their own logs (only within 1 hour of creation, for data corrections)
create policy "session_logs_update_own_recent" on public.session_logs
for update using (
  auth.uid() = user_id
  and deleted_at is null
  and (now() - created_at) < interval '1 hour'
)
with check (auth.uid() = user_id and deleted_at is null);

-- DELETE (soft): Users can soft-delete their own logs within 24 hours of creation
create policy "session_logs_delete_own_within_24h" on public.session_logs
for update using (
  auth.uid() = user_id
  and deleted_at is null
  and (now() - created_at) < interval '24 hours'
)
with check (auth.uid() = user_id);

-- ADMIN: Admin role can view and manage all logs (including deleted)
-- This requires an admin role to be set up in auth
-- Note: For now, this is a placeholder. Implement role-based access once admin role is defined.
create policy "session_logs_admin_access" on public.session_logs
for all using (
  auth.jwt() ->> 'role' = 'admin'
);

commit;
