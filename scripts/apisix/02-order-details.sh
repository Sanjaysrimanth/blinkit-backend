#!/usr/bin/env bash
set -e
source .env.local

curl -X PUT "$APISIX_ADMIN/apisix/admin/routes/orders-details" \
  -H "X-API-KEY: $APISIX_ADMIN_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"uri\": \"/api/orders/*\",
    \"methods\": [\"GET\"],
    \"priority\": 20,
    \"plugins\": {
      \"proxy-rewrite\": {
        \"regex_uri\": [
          \"^/api/orders/(.*)$\",
          \"/rest/v1/order_details_view?order_id=eq.\\\\1\"
        ],
        \"headers\": {
          \"Host\": \"$SUPABASE_HOST\",
          \"apikey\": \"$SUPABASE_ANON_KEY\"
        }
      }
    },
    \"upstream\": {
      \"type\": \"roundrobin\",
      \"scheme\": \"https\",
      \"nodes\": {
        \"$SUPABASE_HOST:443\": 1
      }
    }
  }"
