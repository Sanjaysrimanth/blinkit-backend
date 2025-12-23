#!/usr/bin/env bash
set -e

if [ -z "$1" ]; then
  echo "Usage: $0 <order_id>"
  exit 1
fi

source .env.local
JWT=$(./scripts/get-jwt.sh)

curl "$SUPABASE_URL/rest/v1/order_details_view?order_id=eq.$1" \
  -H "Authorization: Bearer $JWT" \
  -H "apikey: $SUPABASE_ANON_KEY"
