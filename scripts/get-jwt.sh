#!/usr/bin/env bash
set -e

# Load env
source .env.local

JWT=$(curl -s "$SUPABASE_URL/auth/v1/token?grant_type=password" \
  -H "Content-Type: application/json" \
  -H "apikey: $SUPABASE_ANON_KEY" \
  -d "{
    \"email\": \"$DEV_EMAIL\",
    \"password\": \"$DEV_PASSWORD\"
  }" | jq -r '.access_token')

if [ -z "$JWT" ] || [ "$JWT" = "null" ]; then
  echo "❌ Failed to get JWT" >&2
  exit 1
fi

echo "$JWT"
