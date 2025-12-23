#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

"$SCRIPT_DIR/01-orders-list.sh"
"$SCRIPT_DIR/02-order-details.sh"

echo "✅ All order routes installed"
