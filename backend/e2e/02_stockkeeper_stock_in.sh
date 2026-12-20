#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://127.0.0.1:5199}"

STOCK_LOGIN=$(curl -fsS -X POST "$BASE_URL/api/auth/login" \
  -H 'Content-Type: application/json' \
  -d '{"username":"stockkeeper","password":"stock123"}')
STOCK_TOKEN=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["token"])' <<< "$STOCK_LOGIN")

# Look up Tata tea 1 kg (SKU 330871)
PROD_JSON=$(curl -fsS "$BASE_URL/api/products?search=330871" \
  -H "Authorization: Bearer $STOCK_TOKEN")
PROD_ID=$(python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["id"])' <<< "$PROD_JSON")
BEFORE_STOCK=$(python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["stockQuantity"])' <<< "$PROD_JSON")

MOVE_RESP=$(curl -fsS -X POST "$BASE_URL/api/stock-movements" \
  -H "Authorization: Bearer $STOCK_TOKEN" \
  -H 'Content-Type: application/json' \
  -d "{\"productId\":$PROD_ID,\"type\":\"In\",\"quantity\":5,\"reason\":\"StockIn\",\"note\":\"E2E delivery\"}")

BALANCE_AFTER=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["balanceAfter"])' <<< "$MOVE_RESP")

# Verify audit entry as admin
ADMIN_LOGIN=$(curl -fsS -X POST "$BASE_URL/api/auth/login" \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"admin123"}')
ADMIN_TOKEN=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["token"])' <<< "$ADMIN_LOGIN")

AUDIT_JSON=$(curl -fsS "$BASE_URL/api/audit-logs?category=Stock" \
  -H "Authorization: Bearer $ADMIN_TOKEN")

python3 - "$BEFORE_STOCK" "$BALANCE_AFTER" "$AUDIT_JSON" <<'PY'
import json, sys
before = int(sys.argv[1])
after = int(sys.argv[2])
logs = json.loads(sys.argv[3])
assert after == before + 5, f"Expected {before + 5}, got {after}"
assert any(l["action"] == "Stock in" and "E2E delivery" in l["detail"] for l in logs), "Missing Stock in audit entry"
print(f"PASS 02_stockkeeper_stock_in: stock {before} -> {after}, audit entry recorded")
PY
