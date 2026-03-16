import { serve } from "https://deno.land/std@0.208.0/http/server.ts";

const supabaseUrl = Deno.env.get("SUPABASE_URL") || "";
const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
const hotmartSecret = Deno.env.get("HOTMART_WEBHOOK_SECRET") || "";

interface HotmartSubscriptionEvent {
  data?: {
    subscription?: {
      customer?: {
        email?: string;
      };
      status?: string; // 'active', 'expired', 'cancelled', 'refunded'
      next_charge_date?: string;
    };
    event?: {
      code?: string; // 'subscription.charge_completed', 'subscription.charge_refunded', etc
    };
  };
}

async function validateHotmartSignature(
  body: string,
  signature: string
): Promise<boolean> {
  if (!hotmartSecret) {
    console.error("HOTMART_WEBHOOK_SECRET not configured");
    return false;
  }

  const encoder = new TextEncoder();
  const data = encoder.encode(hotmartSecret + body);

  const hashBuffer = await crypto.subtle.digest("SHA-256", data);
  const computed = Array.from(new Uint8Array(hashBuffer))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");

  return computed === signature.toLowerCase();
}

function getUserIdFromEmail(email?: string): string | null {
  // This is a placeholder — in production, you'd query the DB to find user by email
  // or use a custom claim in JWT that maps email to UUID
  if (!email) return null;

  // For now, return null and log — you'll need to implement proper email→UUID mapping
  console.warn(`Hotmart: Need to map email ${email} to UUID`);
  return null;
}

function mapHotmartEventType(status: string): string | null {
  const mapping: Record<string, string> = {
    active: "INITIAL_PURCHASE", // or RENEWAL if we track previous status
    expired: "EXPIRATION",
    cancelled: "CANCELLATION",
  };
  return mapping[status] || null;
}

async function callSupabaseRpc(
  userId: string,
  eventType: string,
  expiresAt?: string
) {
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
        p_provider: "hotmart",
        p_event_type: eventType,
        p_expires_at: expiresAt || null,
      }),
    }
  );

  if (!response.ok) {
    const text = await response.text();
    throw new Error(`Supabase RPC failed: ${response.status} ${text}`);
  }

  return response.json();
}

serve(async (req) => {
  if (req.method !== "POST") {
    return new Response("Method not allowed", { status: 405 });
  }

  try {
    // Hotmart sends signature in query param or header (check your config)
    const signature =
      new URL(req.url).searchParams.get("signature") ||
      req.headers.get("x-hotmart-signature");

    if (!signature) {
      console.warn("Missing Hotmart signature");
      return new Response("Invalid signature", { status: 401 });
    }

    const body = await req.text();
    const isValid = await validateHotmartSignature(body, signature);

    if (!isValid) {
      console.warn("Invalid Hotmart signature");
      return new Response("Invalid signature", { status: 401 });
    }

    const event: HotmartSubscriptionEvent = JSON.parse(body);
    const subscription = event.data?.subscription;
    const email = subscription?.customer?.email;
    const status = subscription?.status;
    const nextChargeDate = subscription?.next_charge_date;

    if (!email || !status) {
      console.warn("Hotmart: Missing email or status in payload");
      return new Response(
        JSON.stringify({ ok: false, error: "Missing required fields" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    const userId = await getUserIdFromEmail(email);
    if (!userId) {
      console.warn(`Hotmart: Could not map email ${email} to userId`);
      // Don't fail — just skip. In production, implement proper mapping.
      return new Response(
        JSON.stringify({ ok: true, skipped: true, reason: "email_not_mapped" }),
        { status: 200, headers: { "Content-Type": "application/json" } }
      );
    }

    const eventType = mapHotmartEventType(status);
    if (!eventType) {
      console.log(`Hotmart: Ignoring status: ${status}`);
      return new Response(JSON.stringify({ ok: true, ignored: true }), {
        status: 200,
        headers: { "Content-Type": "application/json" },
      });
    }

    console.log(`Processing Hotmart: user=${userId}, event=${eventType}, status=${status}`);

    const result = await callSupabaseRpc(
      userId,
      eventType,
      nextChargeDate
    );

    return new Response(JSON.stringify(result), {
      status: 200,
      headers: { "Content-Type": "application/json" },
    });
  } catch (error) {
    console.error("Hotmart webhook error:", error);
    return new Response(
      JSON.stringify({ ok: false, error: error.message }),
      {
        status: 500,
        headers: { "Content-Type": "application/json" },
      }
    );
  }
});
