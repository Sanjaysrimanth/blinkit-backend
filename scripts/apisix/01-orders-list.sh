#!/usr/bin/env bash
set -e
source .env.local

curl -X PUT "$APISIX_ADMIN/apisix/admin/routes/orders-list" \
  -H "X-API-KEY: $APISIX_ADMIN_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"uri\": \"/api/orders\",
    \"methods\": [\"GET\"],
    \"priority\": 10,
    \"plugins\": {
      \"proxy-rewrite\": {
        \"regex_uri\": [\"^/api/orders$\", \"/rest/v1/user_orders_view\"],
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
