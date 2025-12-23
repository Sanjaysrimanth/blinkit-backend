#!/usr/bin/env bash
set -e

source .env.local

JWT=$(./scripts/get-jwt.sh)

curl -X POST "$SUPABASE_URL/functions/v1/create-order" \
  -H "Authorization: Bearer $JWT" \
  -H "Content-Type: application/json" \
  -d '{
    "restaurant_id": "REPLACE_RESTAURANT_ID",
    "items": [
      { "menu_item_id": "REPLACE_MENU_ITEM_ID", "qty": 1 }
    ]
  }'
