#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
TMP_DIR="$(mktemp -d)"
API_PID=""

cleanup() {
  if [[ -n "$API_PID" ]]; then
    kill "$API_PID" 2>/dev/null || true
    wait "$API_PID" 2>/dev/null || true
  fi
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

export DOTNET_ROOT="${DOTNET_ROOT:-$HOME/.dotnet}"
export PATH="$DOTNET_ROOT:$PATH"

dotnet build "$REPO_ROOT/backend/api/ShopPos.Api.csproj" --nologo -v q

ASPNETCORE_ENVIRONMENT=Production \
ReverseProxy__Enabled=true \
Jwt__Key="E2E-Test-Signing-Key-At-Least-32-Chars-Long!" \
ConnectionStrings__DefaultConnection="Data Source=$TMP_DIR/e2e.db" \
dotnet run --no-build --project "$REPO_ROOT/backend/api/ShopPos.Api.csproj" -- --urls http://127.0.0.1:5199 >"$TMP_DIR/api.log" 2>&1 &
API_PID=$!

for _ in $(seq 1 60); do
  if curl -fsS http://127.0.0.1:5199/health >/dev/null 2>&1; then
    break
  fi
  sleep 0.5
done

if ! curl -fsS http://127.0.0.1:5199/health >/dev/null; then
  cat "$TMP_DIR/api.log" >&2
  exit 1
fi

chmod +x "$SCRIPT_DIR"/0*.sh
"$SCRIPT_DIR/01_cashier_other_sale.sh" http://127.0.0.1:5199
"$SCRIPT_DIR/02_stockkeeper_stock_in.sh" http://127.0.0.1:5199
"$SCRIPT_DIR/03_cashier_stock_in_forbidden.sh" http://127.0.0.1:5199
