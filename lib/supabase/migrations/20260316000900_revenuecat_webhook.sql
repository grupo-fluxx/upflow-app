-- RevenueCat + Hotmart webhook handler
-- Called by Supabase Edge Functions to sync subscription status from payment providers.
-- Webhooks handle EVERYTHING: initial purchase → premium, cancellation → premium, expiration → free.

begin;

-- Add subscription metadata columns
alter table public.profiles
  add column if not exists subscription_provider text,
  add column if not exists subscription_expires_at timestamptz;

-- RPC: handle subscription update from webhook (called by Edge Function with service_role)
create or replace function public.handle_subscription_webhook(
  p_user_id uuid,
  p_provider text,
  p_event_type text,
  p_expires_at timestamptz default null
)
returns jsonb
language plpgsql
security definer
as $$
declare
  v_new_status text;
  v_current_status text;
begin
  -- Get current status
  select subscription_status into v_current_status
  from public.profiles
  where id = p_user_id;

  if v_current_status is null then
    return jsonb_build_object('ok', false, 'error', 'user_not_found');
  end if;

  -- Map event to new status
  case p_event_type
    when 'INITIAL_PURCHASE', 'RENEWAL', 'UNCANCELLATION' then
      v_new_status := 'premium';
    when 'EXPIRATION', 'BILLING_ISSUE', 'CANCELLATION' then
      v_new_status := 'free';
    else
      return jsonb_build_object('ok', false, 'error', 'unknown_event_type');
  end case;

  -- Update profile
  update public.profiles set
    subscription_status = v_new_status,
    subscription_provider = p_provider,
    subscription_expires_at = p_expires_at
  where id = p_user_id;

  return jsonb_build_object(
    'ok', true,
    'previous_status', v_current_status,
    'new_status', v_new_status
  );
end;
$$;

revoke execute on function public.handle_subscription_webhook from public;
revoke execute on function public.handle_subscription_webhook from authenticated;

commit;
