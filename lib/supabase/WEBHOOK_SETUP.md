# Webhook Setup — RevenueCat + Hotmart

## Step 1: Deploy Edge Functions

### Option A: Using Supabase CLI (Recommended)
```bash
supabase functions deploy revenuecat_webhook
supabase functions deploy hotmart_webhook
```

### Option B: Manual Deploy via Dashboard
1. **Supabase Dashboard → Edge Functions → Create Function**
2. Name: `revenuecat_webhook`
3. Copy content from `lib/supabase/edge_functions/revenuecat_webhook.ts`
4. Deploy

Repeat for `hotmart_webhook`.

---

## Step 2: Set Environment Secrets

```bash
# RevenueCat secret (find in Dashboard)
supabase secrets set REVENUECAT_WEBHOOK_SECRET="your_rc_secret_here"

# Hotmart secret
supabase secrets set HOTMART_WEBHOOK_SECRET="your_hotmart_secret_here"
```

Or via **Supabase Dashboard → Settings → Edge Functions → Secrets**.

---

## Step 3: Configure Webhooks in Providers

### RevenueCat
1. Dashboard → Settings → Webhook Configuration
2. Add URL: `https://<project-id>.supabase.co/functions/v1/revenuecat_webhook`
3. Events to subscribe:
   - `INITIAL_PURCHASE`
   - `RENEWAL`
   - `CANCELLATION`
   - `EXPIRATION`
   - `BILLING_ISSUE`

### Hotmart
1. Dashboard → Account → Webhooks
2. Add URL: `https://<project-id>.supabase.co/functions/v1/hotmart_webhook`
3. Configure signature validation (Secret Key)
4. Subscribe to subscription events

---

## Step 4: Database Migration

Run the SQL migration to create the RPC:

```bash
supabase db push
```

Or manually in **Supabase Dashboard → SQL Editor**, paste content from:
`lib/supabase/migrations/20260316000900_revenuecat_webhook.sql`

---

## Testing

### Test RevenueCat Webhook
```bash
curl -X POST https://<project-id>.supabase.co/functions/v1/revenuecat_webhook \
  -H "Content-Type: application/json" \
  -H "X-RevenueCat-Signature: fake-sig" \
  -d '{"event":{"type":"INITIAL_PURCHASE","app_user_id":"<user-uuid>"}}'
```

Expected: `401 Unauthorized` (signature validation fails — expected for manual test)

### Check Logs
```bash
supabase functions list
supabase functions show revenuecat_webhook --logs
```

---

## Hotmart Email → UUID Mapping

The Hotmart webhook receives **email**, not UUID. You need to map:

```typescript
// In hotmart_webhook.ts, replace:
async function getUserIdFromEmail(email: string): Promise<string | null> {
  const response = await fetch(
    `${supabaseUrl}/rest/v1/profiles?email=eq.${encodeURIComponent(email)}&select=id`,
    {
      headers: { Authorization: `Bearer ${supabaseServiceKey}` },
    }
  );

  if (!response.ok) return null;
  const rows = await response.json();
  return rows.length > 0 ? rows[0].id : null;
}
```

---

## Monitoring

Check webhook delivery and subscription status in **Supabase Dashboard → Query Editor**:

```sql
-- View recent webhook calls (check logs in Edge Functions)
select subscription_provider, subscription_status, subscription_expires_at
from profiles
where id = '<user-id>'
limit 10;
```

---

## Troubleshooting

**Issue: "403 Forbidden" on webhook**
- Check if `REVENUECAT_WEBHOOK_SECRET` and `HOTMART_WEBHOOK_SECRET` are set in secrets
- Verify signature format in request

**Issue: "user_not_found" in RPC response**
- Ensure RevenueCat `app_user_id` matches Supabase user UUID exactly
- For Hotmart, verify email mapping works

**Issue: Edge Function not deployed**
```bash
supabase functions list
supabase functions show <function-name> --logs
```
