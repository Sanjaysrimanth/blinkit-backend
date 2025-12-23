import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  if (req.method !== "POST") {
    return new Response("Method not allowed", { status: 405 });
  }

  const authHeader = req.headers.get("authorization");
  if (!authHeader) {
    return new Response("Missing Authorization header", { status: 401 });
  }

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    {
      global: {
        headers: {
          Authorization: authHeader,
        },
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
  const { restaurant_id, items } = body;

  if (!restaurant_id || !Array.isArray(items) || items.length === 0) {
    return new Response("Invalid payload", { status: 400 });
  }

  const menuItemIds = items.map((i) => i.menu_item_id);

  const { data: menuItems, error: menuError } = await supabase
    .from("menu_items")
    .select("id, restaurant_id, name, price, is_available")
    .in("id", menuItemIds);

  if (menuError || !menuItems || menuItems.length !== items.length) {
    return new Response("Invalid menu items", { status: 400 });
  }

  const menuMap = new Map(menuItems.map((m) => [m.id, m]));

  let orderTotal = 0;
  const orderItems: any[] = [];

  for (const item of items) {
    const menu = menuMap.get(item.menu_item_id);

    if (!menu || menu.restaurant_id !== restaurant_id || !menu.is_available) {
      return new Response("Menu item not available", { status: 400 });
    }

    const unitPrice = Number(menu.price);
    const qty = Number(item.qty);
    const lineTotal = unitPrice * qty;

    orderTotal += lineTotal;

    orderItems.push({
      menu_item_id: menu.id,
      item_name: menu.name,
      unit_price: unitPrice,
      qty,
      line_total: lineTotal,
    });
  }

  const { data: order, error: orderError } = await supabase
    .from("orders")
    .insert({
      user_id: user.id,
      restaurant_id,
      total_amount: orderTotal,
    })
    .select()
    .single();

  if (orderError) {
    return new Response(orderError.message, { status: 400 });
  }

  const { error: itemsError } = await supabase
    .from("order_items")
    .insert(
      orderItems.map((i) => ({
        ...i,
        order_id: order.id,
      }))
    );

  if (itemsError) {
    return new Response(itemsError.message, { status: 400 });
  }

  return new Response(
    JSON.stringify({
      ok: true,
      order_id: order.id,
      total_amount: orderTotal,
    }),
    { headers: { "Content-Type": "application/json" } }
  );
});
