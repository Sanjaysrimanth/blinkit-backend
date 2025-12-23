#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../.env.local"

JWT=$("$SCRIPT_DIR/get-jwt.sh")

echo "📦 Fetching my orders..."

curl -s "$SUPABASE_URL/rest/v1/user_orders_view?select=*" \
  -H "Authorization: Bearer $JWT" \
  -H "apikey: $SUPABASE_ANON_KEY"
