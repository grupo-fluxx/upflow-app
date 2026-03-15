# RLS Policies Documentation

## Overview

Row Level Security (RLS) policies in Upflow enforce data isolation and access control at the database level.

## Session Logs RLS (as of 2026-03-15)

### Current Policies

| Operation | Policy Name | Rule | Notes |
|-----------|-----------|------|-------|
| **SELECT** | `session_logs_select_own` | `user_id = auth.uid() AND deleted_at IS NULL` | Users see only their non-deleted logs |
| **INSERT** | `session_logs_insert_own` | `user_id = auth.uid()` | Users can only insert their own logs |
| **UPDATE** | `session_logs_update_own_recent` | `user_id = auth.uid() AND deleted_at IS NULL AND age < 1 hour` | Users can update recent logs for corrections |
| **DELETE (soft)** | `session_logs_delete_own_within_24h` | `user_id = auth.uid() AND deleted_at IS NULL AND age < 24 hours` | Users can soft-delete via UPDATE within 24h |
| **ADMIN** | `session_logs_admin_access` | `auth.jwt() ->> 'role' = 'admin'` | Admin role bypasses restrictions |

### Key Design Decisions

1. **Soft-delete (not hard-delete):**
   - Logs are marked with `deleted_at` timestamp instead of being removed
   - Preserves audit trail and session history
   - SELECT queries automatically exclude soft-deleted records

2. **Time-bound updates:**
   - Users can update session logs **within 1 hour** of creation
   - Allows fixing mistakes (wrong mood rating, duration, etc.)
   - Prevents tampering with old data

3. **Time-bound soft-delete:**
   - Users can soft-delete **within 24 hours** of creation
   - Respects "right to be forgotten" for recent data
   - Prevents deletion of historical data once preserved

4. **No hard delete:**
   - Hard DELETE is not allowed via RLS (no policy permits it)
   - Only soft-delete via UPDATE is allowed
   - Maintains data integrity for analytics and reporting

## Migrations

### 20260315000500_add_soft_delete_column.sql
- Adds `deleted_at` column to `session_logs`
- Creates index for soft-delete queries (optimization)
- Adds `soft_delete_session_log()` helper function

### 20260315000600_add_update_delete_rls_policies.sql
- Replaces generic "for all" policy with granular policies
- Implements explicit SELECT, INSERT, UPDATE, DELETE (soft) rules
- Adds admin role support

## Testing

See `test/supabase/rls/session_logs_rls_test.dart` for Dart tests.

Manual SQL tests in: `20260315000700_rls_tests_session_logs.sql`

### Test Scenarios

1. ✓ Users cannot select other users' logs
2. ✓ Soft-delete hides logs from SELECT
3. ✓ Users can only update logs < 1 hour old
4. ✓ Users can only soft-delete logs < 24 hours old
5. ✓ Hard DELETE is blocked (no policy allows it)
6. ✓ Admin role can see all logs (including deleted)
7. ✓ Users cannot update deleted logs
8. ✓ RLS prevents INSERT for other users

## Future Improvements

- [ ] Implement audit log table to track deletions
- [ ] Add admin role definition in Supabase Auth
- [ ] Add data retention policy (auto-delete after 90 days)
- [ ] Add compliance report generation

## Related Tables

- `profiles` — User identity
- `sessions` — Catalog of sessions (public)
- `session_logs` — User's session history (private per user)
- `streaks` — User streaks (private per user)
