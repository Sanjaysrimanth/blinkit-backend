#!/usr/bin/env bash
set -e
source .env.local

curl -X PUT "$APISIX_ADMIN/apisix/admin/routes/orders-history" \
  -H "X-API-KEY: $APISIX_ADMIN_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"uri\": \"/api/orders/*/history\",
    \"methods\": [\"GET\"],
    \"priority\": 25,
    \"plugins\": {
      \"proxy-rewrite\": {
        \"regex_uri\": [
          \"^/api/orders/(.*)/history$\",
          \"/rest/v1/order_status_history?order_id=eq.\\\\1&order=created_at.asc\"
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
