#!/usr/bin/env bash
set -e

APISIX_ADMIN="http://127.0.0.1:9180/apisix/admin/routes/orders-details"
API_KEY="edd1c9f034335f136f87ad84b625c8f1"
SUPABASE_HOST="qyubjxjbiuqgymlzhdfn.supabase.co"
SUPABASE_ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InF5dWJqeGpiaXVxZ3ltbHpoZGZuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM3MjMyMTIsImV4cCI6MjA3OTI5OTIxMn0.ZsAH3YkeCPIw26Z02h7f7AJp4uaikLt99Et8igSmd8g"

curl -s -X PUT "$APISIX_ADMIN" \
  -H "X-API-KEY: $API_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"uri\": \"/api/orders/:order_id\",
    \"methods\": [\"GET\"],
    \"priority\": 20,
    \"plugins\": {
      \"proxy-rewrite\": {
        \"regex_uri\": [
          \"^/api/orders/([^/]+)$\",
          \"/rest/v1/order_details_view?order_id=eq.$1\"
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
      \"pass_host\": \"node\",
      \"nodes\": {
        \"$SUPABASE_HOST:443\": 1
      }
    }
  }"

echo "✅ APISIX order-details route installed (fixed)"
