-- RLS tests for session_logs to verify data isolation and soft-delete enforcement
-- These tests are meant to be run in Supabase SQL Editor with test users

-- Test Setup:
-- 1. Create two test users (test_user_1@example.com, test_user_2@example.com)
-- 2. Insert session logs for each user
-- 3. Verify isolation and soft-delete behavior

-- NOTE: In actual test environment, run these queries as different authenticated users

-- ============================================================================
-- TEST 1: Users can select their own non-deleted logs
-- ============================================================================
-- Run as test_user_1 - should see their own logs
-- SELECT * FROM public.session_logs
-- Expected: Shows only test_user_1's logs where deleted_at is null

-- ============================================================================
-- TEST 2: Users cannot select other users' logs
-- ============================================================================
-- Create a log as test_user_1, try to read as test_user_2
-- Expected: Returns empty result set (RLS blocks access)

-- ============================================================================
-- TEST 3: Users cannot update old logs (>1 hour old)
-- ============================================================================
-- Create a session_log dated 2 hours ago, try to update as owner
-- Expected: UPDATE fails silently (RLS denies, returns 0 affected rows)

-- ============================================================================
-- TEST 4: Users can update recent logs (<1 hour old)
-- ============================================================================
-- Create a session_log just now, try to update as owner
-- Expected: UPDATE succeeds, 1 row affected

-- ============================================================================
-- TEST 5: Soft-delete only allows deletion within 24 hours
-- ============================================================================
-- Create a session_log, set deleted_at within 24h
-- Expected: UPDATE succeeds, deleted_at is set, SELECT now excludes it

-- ============================================================================
-- TEST 6: Users cannot hard-delete logs
-- ============================================================================
-- Try DELETE FROM session_logs WHERE id = ...
-- Expected: DELETE fails (no policy allows it, only soft-delete via UPDATE)

-- ============================================================================
-- TEST 7: Admin role can view all logs (including deleted)
-- ============================================================================
-- Set user role to 'admin' in JWT claims
-- SELECT * FROM public.session_logs (including deleted_at IS NOT NULL)
-- Expected: Shows all logs

-- ============================================================================
-- TEST 8: Users cannot update deleted logs
-- ============================================================================
-- Soft-delete a log, try to update it
-- Expected: UPDATE fails (RLS checks deleted_at is null)

-- Programmatic test verification (Dart/Flutter):
-- These tests are documented in test/supabase/rls/session_logs_rls_test.dart

-- Manual audit query: Find any data leaks
-- This query should return empty if RLS is working correctly
select
  'AUDIT: User can see other user logs' as issue,
  count(*) as affected_rows
from public.session_logs sl1
where exists (
  select 1 from public.session_logs sl2
  where sl2.user_id != sl1.user_id
  and sl2.deleted_at is null
);
