#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://127.0.0.1:5199}"

LOGIN_JSON=$(curl -fsS -X POST "$BASE_URL/api/auth/login" \
  -H 'Content-Type: application/json' \
  -d '{"username":"cashier1","password":"cashier123"}')

TOKEN=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["token"])' <<< "$LOGIN_JSON")

# Look up Colgate 200 g (SKU 409912)
PRODUCTS_JSON=$(curl -fsS "$BASE_URL/api/products?search=409912" \
  -H "Authorization: Bearer $TOKEN")

PRODUCT_ID=$(python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["id"])' <<< "$PRODUCTS_JSON")

# Create a sale paid with Other (10500 + 18% tax 1890 = 12390 paise)
CREATE_RESP=$(curl -fsS -X POST "$BASE_URL/api/sales" \
  -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' \
  -d "{\"paymentMethod\":\"Other\",\"discountPaise\":0,\"amountTenderedPaise\":12390,\"lines\":[{\"productId\":$PRODUCT_ID,\"quantity\":1}]}")

SALE_ID=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])' <<< "$CREATE_RESP")

# Verify sale appears in sales list as Other and cash-only total is 0
SALES_JSON=$(curl -fsS "$BASE_URL/api/sales" -H "Authorization: Bearer $TOKEN")

python3 - "$SALE_ID" "$SALES_JSON" <<'PY'
import json, sys
sale_id = int(sys.argv[1])
sales = json.loads(sys.argv[2])
target = next(s for s in sales if s["id"] == sale_id)
assert target["paymentMethod"] == "Other", f"Expected Other, got {target['paymentMethod']}"
cash_total = sum(s["totalPaise"] for s in sales if s["status"] == "Completed" and s["paymentMethod"] == "Cash")
assert cash_total == 0, f"Expected 0 cash total, got {cash_total}"
print(f"PASS 01_cashier_other_sale: Bill {target['billNumber']} saved as {target['paymentMethod']}, expected cash={cash_total}")
PY
