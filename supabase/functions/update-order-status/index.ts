import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const ALLOWED_TRANSITIONS: Record<string, string[]> = {
  created: ["paid"],
  paid: ["preparing"],
  preparing: ["out_for_delivery"],
  out_for_delivery: ["delivered"],
  delivered: [],
};

serve(async (req) => {
  try {
    const authHeader = req.headers.get("authorization");
    if (!authHeader) {
      return new Response("Missing auth", { status: 401 });
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
      {
        global: {
          headers: { Authorization: authHeader },
        },
      }
    );

    const {
      data: { user },
      error: userError,
    } = await supabase.auth.getUser();

    if (userError || !user) {
      return new Response("Invalid user", { status: 401 });
    }

    const body = await req.json();
    const { order_id, next_status } = body;

    if (!order_id || !next_status) {
      return new Response("Missing order_id or next_status", { status: 400 });
    }

    // 1️⃣ Fetch order
    const { data: order, error: orderError } = await supabase
      .from("orders")
      .select("id, status, user_id")
      .eq("id", order_id)
      .single();

    if (orderError || !order) {
      return new Response("Order not found", { status: 404 });
    }

    const currentStatus = order.status;

    // 2️⃣ Validate transition
    const allowedNext = ALLOWED_TRANSITIONS[currentStatus] ?? [];

    if (!allowedNext.includes(next_status)) {
      return new Response(
        JSON.stringify({
          error: "Invalid status transition",
          from: currentStatus,
          attempted: next_status,
          allowed: allowedNext,
        }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    // 3️⃣ Update order
    const { error: updateError } = await supabase
      .from("orders")
      .update({ status: next_status })
      .eq("id", order_id);

    if (updateError) {
      return new Response(updateError.message, { status: 400 });
    }

    // 4️⃣ Insert history
    const { error: historyError } = await supabase
      .from("order_status_history")
      .insert({
        order_id: order.id,
        from_status: currentStatus,
        to_status: next_status,
        changed_by: user.id,
      });

    if (historyError) {
      return new Response(historyError.message, { status: 400 });
    }

    // 5️⃣ Respond
    return new Response(
      JSON.stringify({
        ok: true,
        order_id,
        from: currentStatus,
        to: next_status,
      }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (err) {
    return new Response(String(err), { status: 500 });
  }
});
