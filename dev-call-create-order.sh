#!/usr/bin/env bash
set -e

# Load env
source .env.local

echo "🔐 Logging in to Supabase..."

TOKEN=$(curl -s "$SUPABASE_URL/auth/v1/token?grant_type=password" \
  -H "Content-Type: application/json" \
  -H "apikey: $SUPABASE_ANON_KEY" \
  -d "{
    \"email\": \"$DEV_EMAIL\",
    \"password\": \"$DEV_PASSWORD\"
  }" | jq -r '.access_token')

if [ "$TOKEN" = "null" ] || [ -z "$TOKEN" ]; then
  echo "❌ Failed to get access token"
  exit 1
fi

echo "✅ Got JWT"
echo "🚀 Calling create-order Edge Function..."

curl -X POST "$SUPABASE_URL/functions/v1/create-order" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "restaurant_id": "f15abaf6-9f52-4a12-8131-5607b192a2f8",
    "items": [
      { "menu_item_id": "3da9899e-2288-4873-93d4-9f69daa72880", "qty": 2 }
    ]
  }'
