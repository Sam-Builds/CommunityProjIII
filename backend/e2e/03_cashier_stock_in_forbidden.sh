#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://127.0.0.1:5199}"

LOGIN_JSON=$(curl -fsS -X POST "$BASE_URL/api/auth/login" \
  -H 'Content-Type: application/json' \
  -d '{"username":"cashier1","password":"cashier123"}')
TOKEN=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["token"])' <<< "$LOGIN_JSON")

STATUS=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$BASE_URL/api/stock-movements" \
  -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"productId":1,"type":"In","quantity":1,"reason":"StockIn"}')

if [[ "$STATUS" != "403" ]]; then
  echo "FAIL 03_cashier_stock_in_forbidden: expected 403, got $STATUS" >&2
  exit 1
fi

echo "PASS 03_cashier_stock_in_forbidden: HTTP $STATUS"
