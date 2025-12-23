#!/usr/bin/env bash
set -e

echo "📦 Installing orders-create route (POST /api/orders)..."

curl -X PUT http://127.0.0.1:9180/apisix/admin/routes/orders-create \
  -H "X-API-KEY: edd1c9f034335f136f87ad84b625c8f1" \
  -H "Content-Type: application/json" \
  -d '{
    "uri": "/api/orders",
    "methods": ["POST"],
    "priority": 30,
    "plugins": {
      "proxy-rewrite": {
        "regex_uri": ["^/api/orders$", "/functions/v1/create-order"],
        "headers": {
          "Host": "qyubjxjbiuqgymlzhdfn.supabase.co"
        }
      }
    },
    "upstream": {
      "type": "roundrobin",
      "scheme": "https",
      "nodes": {
        "qyubjxjbiuqgymlzhdfn.supabase.co:443": 1
      }
    }
  }'

echo "✅ orders-create route installed"
