#!/usr/bin/env bash
set -e

ADMIN_KEY="edd1c9f034335f136f87ad84b625c8f1"

SUPABASE_HOST="qyubjxjbiuqgymlzhdfn.supabase.co"
SUPABASE_ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InF5dWJqeGpiaXVxZ3ltbHpoZGZuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM3MjMyMTIsImV4cCI6MjA3OTI5OTIxMn0.ZsAH3YkeCPIw26Z02h7f7AJp4uaikLt99Et8igSmd8g"

curl -X PUT http://127.0.0.1:9180/apisix/admin/routes/orders-history \
  -H "X-API-KEY: $ADMIN_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"uri\": \"/api/orders/*/history\",
    \"priority\": 25,
    \"methods\": [\"GET\"],
    \"plugins\": {
      \"proxy-rewrite\": {
        \"regex_uri\": [
          \"^/api/orders/([^/]+)/history$\",
          \"/rest/v1/order_status_history?order_id=eq.\\\\1&order=changed_at.asc\"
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

echo "✅ orders-history route updated"
