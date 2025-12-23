#!/usr/bin/env bash
set -e

echo "🚀 Installing APISIX order routes..."

./scripts/apisix/01-orders-list.sh
./scripts/apisix/02-order-details.sh
./scripts/apisix/03-order-history.sh

echo "✅ All order routes installed"
