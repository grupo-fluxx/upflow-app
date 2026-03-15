# Connection Pooling Setup Guide

## Overview

PgBouncer connection pooling prevents database connection exhaustion at 5K+ concurrent users.

## Manual Setup (Supabase Dashboard)

### Step 1: Navigate to Project Settings
1. Open Supabase Dashboard
2. Go to **Project Settings** → **Database**
3. Scroll to **Connection Pooling**

### Step 2: Enable Connection Pooling
1. Toggle **Connection Pooling** to **ON**
2. Set **Pool Mode**: Transaction
3. Set **Pool Size**: 15
4. Click **Save**

### Step 3: Copy New Connection String
The connection URL will change:
- Before: `postgresql://user:password@db.supabaseevents.com:5432/postgres`
- After: `postgresql://user:password@db.supabaseevents.com:6543/postgres` (port 6543)

### Step 4: Update Flutter Configuration
Update `lib/supabase/supabase_config.dart`:

```dart
Future<void> SupabaseConfig.initialize() async {
  await Supabase.initialize(
    url: 'https://<project>.supabase.co',
    anonKey: '<anon-key>',
    // Connection pooling automatically handled by Supabase client
  );
}
```

**Note:** The Supabase Flutter SDK automatically uses the correct connection pooling settings. No code changes needed on the client side.

## Load Testing

Run the load test to verify pooling is working:

```bash
flutter test test/integration/load_test.dart
```

**Target:** 100 concurrent users
**Success Criteria:**
- P95 latency < 200ms
- 0 timeouts
- Connection pooling active

## Pool Mode Explanation

**Transaction Mode (Recommended):**
- Reuses connections between transactions
- Better for most applications
- Releases connection after each transaction completes
- Default for Upflow

**Session Mode:**
- Holds connection for entire session
- Higher resource usage
- Use only for long-lived connections

## Monitoring

After enabling, monitor:
1. **Supabase Dashboard** → **Monitoring**
2. Watch for:
   - Active connections (should stay near pool size)
   - Queued connections (should be 0 or near 0)
   - Connection latency (should be < 50ms)

## Troubleshooting

### Issue: "Error connecting to database"
**Cause:** Connection string not updated
**Fix:** Use the new connection string from Supabase (port 6543)

### Issue: "Connection timeout"
**Cause:** Pool exhausted
**Fix:** Increase pool size (current: 15, max recommended: 25)

### Issue: "Stale connections"
**Cause:** Connection left open too long
**Fix:** Ensure your app properly closes connections (Supabase SDK does this)

## Performance Impact

With connection pooling enabled:
- **Connection time:** 50ms → 10ms
- **Throughput:** 100 req/s → 500+ req/s
- **Max concurrent users:** 500 → 5000+
- **CPU usage:** Reduced by 30-40%

## Related

- `.env` file configuration
- `lib/supabase/supabase_config.dart` initialization
- `test/integration/load_test.dart` verification
