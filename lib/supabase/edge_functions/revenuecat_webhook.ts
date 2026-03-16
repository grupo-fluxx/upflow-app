import { serve } from "https://deno.land/std@0.208.0/http/server.ts";
import { createHmac } from "https://deno.land/std@0.208.0/crypto/mod.ts";

const supabaseUrl = Deno.env.get("SUPABASE_URL") || "";
const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
const revenueCatSecret = Deno.env.get("REVENUECAT_WEBHOOK_SECRET") || "";

interface RevenueCatEvent {
  event: {
    type: string;
    app_user_id: string;
    expiration_at_ms?: number;
  };
}

async function validateRevenueCatSignature(
  body: string,
  signature: string
): Promise<boolean> {
  if (!revenueCatSecret) {
    console.error("REVENUECAT_WEBHOOK_SECRET not configured");
    return false;
  }

  const encoder = new TextEncoder();
  const data = encoder.encode(body);
  const key = await crypto.subtle.importKey(
    "raw",
    encoder.encode(revenueCatSecret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"]
  );

  const signatureBuffer = await crypto.subtle.sign("HMAC", key, data);
  const computed = btoa(String.fromCharCode(...new Uint8Array(signatureBuffer)));

  return computed === signature;
}

function mapRevenueCatEventType(rcType: string): string {
  const mapping: Record<string, string> = {
    INITIAL_PURCHASE: "INITIAL_PURCHASE",
    RENEWAL: "RENEWAL",
    CANCELLATION: "CANCELLATION",
    UNCANCELLATION: "UNCANCELLATION",
    EXPIRATION: "EXPIRATION",
    BILLING_ISSUE: "BILLING_ISSUE",
  };
  return mapping[rcType] || rcType;
}

async function callSupabaseRpc(
  userId: string,
  eventType: string,
  expiresAtMs?: number
) {
  const expiresAt = expiresAtMs
    ? new Date(expiresAtMs).toISOString()
    : null;

  const response = await fetch(
    `${supabaseUrl}/rest/v1/rpc/handle_subscription_webhook`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${supabaseServiceKey}`,
      },
      body: JSON.stringify({
        p_user_id: userId,
        p_provider: "revenuecat",
        p_event_type: eventType,
        p_expires_at: expiresAt,
      }),
    }
  );

  if (!response.ok) {
    const text = await response.text();
    throw new Error(
      `Supabase RPC failed: ${response.status} ${text}`
    );
  }

  return response.json();
}

serve(async (req) => {
  if (req.method !== "POST") {
    return new Response("Method not allowed", { status: 405 });
  }

  try {
    const signature = req.headers.get("x-revenuecat-signature");
    if (!signature) {
      console.warn("Missing RevenueCat signature header");
      return new Response("Invalid signature", { status: 401 });
    }

    const body = await req.text();
    const isValid = await validateRevenueCatSignature(body, signature);

    if (!isValid) {
      console.warn("Invalid RevenueCat signature");
      return new Response("Invalid signature", { status: 401 });
    }

    const event: RevenueCatEvent = JSON.parse(body);
    const userId = event.event.app_user_id;
    const rcEventType = event.event.type;
    const expiresAtMs = event.event.expiration_at_ms;

    // Ignore non-subscription events
    if (!["INITIAL_PURCHASE", "RENEWAL", "CANCELLATION", "UNCANCELLATION", "EXPIRATION", "BILLING_ISSUE"].includes(rcEventType)) {
      console.log(`Ignoring RevenueCat event: ${rcEventType}`);
      return new Response(JSON.stringify({ ok: true, ignored: true }), {
        status: 200,
        headers: { "Content-Type": "application/json" },
      });
    }

    const mappedType = mapRevenueCatEventType(rcEventType);
    console.log(
      `Processing RevenueCat: user=${userId}, event=${mappedType}, expiresAt=${expiresAtMs}`
    );

    const result = await callSupabaseRpc(userId, mappedType, expiresAtMs);

    return new Response(JSON.stringify(result), {
      status: 200,
      headers: { "Content-Type": "application/json" },
    });
  } catch (error) {
    console.error("RevenueCat webhook error:", error);
    return new Response(
      JSON.stringify({ ok: false, error: error.message }),
      {
        status: 500,
        headers: { "Content-Type": "application/json" },
      }
    );
  }
});
