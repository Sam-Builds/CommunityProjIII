#!/usr/bin/env python3
"""Import Kaggle Grocery Inventory & Sales dataset into Shop POS.

Supports two modes:
  1. Live API mode (--api-url, --username, --password): pushes categories,
     products, and today's simulated sales via REST API.
  2. SQLite / SQL mode (--sqlite or --sql-out): inserts categories, products,
     and 14 days of backdated sales so all dashboard & report charts populate.

Also generates an HTML sheet of scannable EAN-13 SVG barcodes (--barcodes-html).
"""

from __future__ import annotations

import argparse
import csv
import datetime as dt
import io
import json
import os
import random
import sqlite3
import sys
import urllib.error
import urllib.request
import zipfile
from dataclasses import dataclass
from pathlib import Path


@dataclass
class DatasetProduct:
    sku: str
    barcode: str
    name: str
    category: str
    cost_paise: int
    sell_paise: int
    tax_rate: float
    stock_qty: int
    low_threshold: int
    sales_volume: int
    is_active: bool


def ean13_with_check_digit(prefix12: str) -> str:
    if len(prefix12) != 12 or not prefix12.isdigit():
        raise ValueError(f"Expected 12 digits, got {prefix12!r}")
    total = 0
    for i, ch in enumerate(prefix12):
        d = int(ch)
        total += d if i % 2 == 0 else d * 3
    check = (10 - (total % 10)) % 10
    return f"{prefix12}{check}"


# --- EAN-13 SVG generator (no external deps) ---
_L_CODES = {
    "0": "0001101", "1": "0011001", "2": "0010011", "3": "0111101", "4": "0100011",
    "5": "0110001", "6": "0101111", "7": "0111011", "8": "0110111", "9": "0001011",
}
_G_CODES = {
    "0": "0100111", "1": "0110011", "2": "0011011", "3": "0100001", "4": "0011101",
    "5": "0111001", "6": "0000101", "7": "0010001", "8": "0001001", "9": "0010111",
}
_R_CODES = {
    "0": "1110010", "1": "1100110", "2": "1101100", "3": "1000010", "4": "1011100",
    "5": "1001110", "6": "1010000", "7": "1000100", "8": "1001000", "9": "1110100",
}
_PARITY = {
    "0": "LLLLLL", "1": "LLGLGG", "2": "LLGGLG", "3": "LLGGGL", "4": "LGLLGG",
    "5": "LGGLLG", "6": "LGGGLL", "7": "LGLGLG", "8": "LGLGGL", "9": "LGGLGL",
}


def ean13_svg(code: str, bar_width: int = 2, height: int = 72) -> str:
    parity = _PARITY[code[0]]
    bits = ["101"]
    for i, ch in enumerate(code[1:7]):
        bits.append(_L_CODES[ch] if parity[i] == "L" else _G_CODES[ch])
    bits.append("01010")
    for ch in code[7:13]:
        bits.append(_R_CODES[ch])
    bits.append("101")
    pattern = "".join(bits)

    quiet = 10 * bar_width
    width = quiet * 2 + len(pattern) * bar_width
    rects = []
    x = quiet
    for b in pattern:
        if b == "1":
            rects.append(f'<rect x="{x}" y="4" width="{bar_width}" height="{height}" fill="#0F172A"/>')
        x += bar_width
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height + 24}" '
        f'viewBox="0 0 {width} {height + 24}" role="img" aria-label="EAN-13 {code}">'
        f'<rect width="100%" height="100%" fill="#FFFFFF"/>'
        f'{"".join(rects)}'
        f'<text x="{width // 2}" y="{height + 20}" text-anchor="middle" '
        f'font-family="monospace" font-size="13" fill="#0F172A">{code}</text>'
        f"</svg>"
    )


def load_dataset(source_path: Path, limit: int = 120) -> list[DatasetProduct]:
    if source_path.suffix.lower() == ".zip":
        with zipfile.ZipFile(source_path) as zf:
            csv_names = [n for n in zf.namelist() if n.lower().endswith(".csv")]
            if not csv_names:
                raise RuntimeError("No CSV found inside zip.")
            raw = zf.read(csv_names[0]).decode("utf-8-sig")
            rows = list(csv.DictReader(io.StringIO(raw)))
    else:
        with source_path.open("r", encoding="utf-8-sig", newline="") as f:
            rows = list(csv.DictReader(f))

    products: list[DatasetProduct] = []
    seen_names: set[str] = set()
    seen_skus: set[str] = set()
    idx = 0

    for row in rows:
        name = (row.get("Product_Name") or "").strip()
        sku = (row.get("Product_ID") or "").strip()
        if not name or not sku:
            continue
        # Deduplicate by name when limit is used so the catalog stays diverse.
        if limit > 0 and name.lower() in seen_names:
            continue
        if sku in seen_skus:
            continue

        seen_names.add(name.lower())
        seen_skus.add(sku)
        idx += 1

        category = (row.get("Catagory") or row.get("Category") or "").strip() or "General"
        price_str = (row.get("Unit_Price") or "0").replace("$", "").replace(",", "").strip()
        usd = float(price_str or 0)
        # Convert to realistic Indian rupee sell price in paise (~₹85/USD, rounded to ₹1).
        sell_rupees = max(10, int(round(usd * 85)))
        sell_paise = sell_rupees * 100
        cost_paise = int(round(sell_rupees * 0.78)) * 100

        stock_qty = max(0, int(float(row.get("Stock_Quantity") or 0)))
        low_threshold = max(5, int(float(row.get("Reorder_Level") or 10)))
        sales_vol = max(1, int(float(row.get("Sales_Volume") or 10)))
        barcode = ean13_with_check_digit(f"890990{idx:06d}")

        tax_rate = 5.0 if category in ("Grains & Pulses", "Fruits & Vegetables", "Dairy", "Bakery", "Seafood") else 12.0

        products.append(
            DatasetProduct(
                sku=sku,
                barcode=barcode,
                name=name,
                category=category,
                cost_paise=cost_paise,
                sell_paise=sell_paise,
                tax_rate=tax_rate,
                stock_qty=stock_qty,
                low_threshold=low_threshold,
                sales_volume=sales_vol,
                is_active=True,
            )
        )
        if limit > 0 and len(products) >= limit:
            break

    return products


def write_barcodes_html(products: list[DatasetProduct], out_path: Path, sample_count: int = 60) -> None:
    sample = products[:sample_count]
    cards = []
    for p in sample:
        rupees = p.sell_paise // 100
        cards.append(
            f"""
            <div class="card" data-search="{p.name.lower()} {p.sku.lower()} {p.barcode} {p.category.lower()}">
              <div class="title">{p.name}</div>
              <div class="meta">SKU: {p.sku} · {p.category} · ₹{rupees} · Stock: {p.stock_qty}</div>
              <div class="svg-wrap">{ean13_svg(p.barcode)}</div>
            </div>
            """
        )
    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Shop POS — Test Barcodes ({len(sample)} Products)</title>
  <style>
    body {{ font-family: system-ui, sans-serif; background: #F6F8FC; color: #0F172A; margin: 24px; }}
    h1 {{ margin-bottom: 4px; }}
    p {{ color: #64748B; margin-top: 0; }}
    .search {{ width: 100%; max-width: 420px; padding: 10px 14px; border: 1px solid #D5DCE8; border-radius: 12px; font-size: 15px; margin-bottom: 18px; }}
    .grid {{ display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 16px; }}
    .card {{ background: #FFF; border: 1px solid #D5DCE8; border-radius: 14px; padding: 16px; text-align: center; }}
    .title {{ font-weight: 600; font-size: 16px; margin-bottom: 4px; }}
    .meta {{ font-size: 13px; color: #64748B; margin-bottom: 10px; }}
    .svg-wrap {{ display: flex; justify-content: center; }}
  </style>
</head>
<body>
  <h1>Shop POS — Scannable Test Barcodes ({len(sample)} Products)</h1>
  <p>Scan these EAN-13 barcodes with the mobile app camera or type the 13-digit number into the kiosk scan field.</p>
  <input id="q" class="search" type="search" placeholder="Filter by product, category, SKU, or barcode...">
  <div class="grid">{"".join(cards)}</div>
  <script>
    document.getElementById('q').addEventListener('input', (e) => {{
      const q = e.target.value.trim().toLowerCase();
      document.querySelectorAll('.card').forEach((c) => {{
        c.style.display = !q || c.dataset.search.includes(q) ? '' : 'none';
      }});
    }});
  </script>
</body>
</html>
"""
    out_path.write_text(html, encoding="utf-8")


def api_request(url: str, method: str = "GET", body: dict | None = None, token: str | None = None) -> dict | list:
    data = json.dumps(body).encode("utf-8") if body is not None else None
    headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "User-Agent": "ShopPosImporter/1.0",
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    with urllib.request.urlopen(req, timeout=30) as resp:
        raw = resp.read().decode("utf-8")
        return json.loads(raw) if raw else {}


def push_via_api(api_url: str, username: str, password: str, products: list[DatasetProduct]) -> None:
    base = api_url.rstrip("/")
    login = api_request(
        f"{base}/auth/login",
        method="POST",
        body={"username": username, "password": password},
    )
    token = login["token"]
    print(f"Authenticated as {login['user']['username']} ({login['user']['role']}).")

    existing_cats = {c["name"].lower(): c["id"] for c in api_request(f"{base}/categories", token=token)}
    for cat in sorted({p.category for p in products}):
        if cat.lower() not in existing_cats:
            created = api_request(f"{base}/categories", method="POST", body={"name": cat}, token=token)
            existing_cats[cat.lower()] = created["id"]

    existing_products = api_request(f"{base}/products", token=token)
    existing_skus = {p["sku"] for p in existing_products}

    created_products = []
    for p in products:
        if p.sku in existing_skus:
            continue
        created = api_request(
            f"{base}/products",
            method="POST",
            token=token,
            body={
                "name": p.name,
                "sku": p.sku,
                "barcode": p.barcode,
                "categoryId": existing_cats[p.category.lower()],
                "costPricePaise": p.cost_paise,
                "sellPricePaise": p.sell_paise,
                "taxRatePercent": p.tax_rate,
                "openingStock": max(p.stock_qty, 25),
                "lowStockThreshold": p.low_threshold,
            },
        )
        created_products.append(created)
    print(f"Created {len(created_products)} new products.")

    all_products = [p for p in api_request(f"{base}/products", token=token) if p["stockQuantity"] > 5]
    rng = random.Random(42)
    methods = ["Cash", "Cash", "Card", "Upi", "Other"]
    sales_created = 0
    for i in range(min(20, len(all_products))):
        picks = rng.sample(all_products, k=min(3, len(all_products)))
        lines = []
        total_est = 0
        for item in picks:
            qty = rng.randint(1, 3)
            lines.append({"productId": item["id"], "quantity": qty})
            price = item["sellPricePaise"]
            tax = int(round(price * qty * item["taxRatePercent"] / 100.0))
            total_est += price * qty + tax
        method = methods[i % len(methods)]
        api_request(
            f"{base}/sales",
            method="POST",
            token=token,
            body={
                "paymentMethod": method,
                "discountPaise": 0,
                "amountTenderedPaise": total_est,
                "lines": lines,
            },
        )
        sales_created += 1
    print(f"Created {sales_created} sales via API (note: API timestamps all sales as today).")


def generate_sqlite_seed(products: list[DatasetProduct], sqlite_path: Path | None, sql_out: Path | None) -> None:
    """Insert categories, products, and 14 days of simulated sales directly into SQLite."""
    statements: list[str] = ["BEGIN TRANSACTION;"]

    def q(s: str | None) -> str:
        if s is None:
            return "NULL"
        return "'" + s.replace("'", "''") + "'"

    now_iso = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M:%S")
    categories = sorted({p.category for p in products})
    for c in categories:
        statements.append(
            "INSERT OR IGNORE INTO Categories (Name, Description, IsActive, CreatedAt) "
            f"VALUES ({q(c)}, {q('Imported from Kaggle Grocery dataset')}, 1, {q(now_iso)});"
        )

    for p in products:
        statements.append(
            "INSERT OR IGNORE INTO Products "
            "(Name, Sku, Barcode, CategoryId, CostPricePaise, SellPricePaise, TaxRatePercent, StockQuantity, LowStockThreshold, IsActive, Description, CreatedAt, UpdatedAt) "
            f"VALUES ({q(p.name)}, {q(p.sku)}, {q(p.barcode)}, "
            f"(SELECT Id FROM Categories WHERE Name = {q(p.category)} LIMIT 1), "
            f"{p.cost_paise}, {p.sell_paise}, {p.tax_rate}, {max(p.stock_qty, 30)}, {p.low_threshold}, 1, 'Kaggle dataset', {q(now_iso)}, {q(now_iso)});"
        )

    # Generate 30 days of sales for graphs (30-day trend + Mon-Sun + Payment breakdown + Top Products).
    rng = random.Random(2026)
    now = dt.datetime.now(dt.timezone.utc).replace(minute=0, second=0, microsecond=0)
    methods = [0, 0, 1, 2, 3]  # 0=Cash, 1=Card, 2=Upi, 3=Other
    bill_seq = 5000

    sellable = [p for p in products if p.stock_qty >= 0][:40]
    for day_offset in range(29, -1, -1):
        day_dt = now - dt.timedelta(days=day_offset)
        # More bills on weekends & recent days so 30-day charts show clear variation.
        is_weekend = day_dt.weekday() >= 5
        bills_today = rng.randint(5, 9) if is_weekend else rng.randint(2, 6)
        for b in range(bills_today):
            bill_seq += 1
            bill_no = f"KG-{day_dt.strftime('%Y%m%d')}-{bill_seq}"
            created_at = (day_dt - dt.timedelta(hours=rng.randint(1, 9))).strftime("%Y-%m-%d %H:%M:%S")
            picks = rng.sample(sellable, k=rng.randint(2, 4))
            subtotal = 0
            tax_total = 0
            line_rows = []
            for p in picks:
                qty = rng.randint(1, 4)
                line_sub = p.sell_paise * qty
                line_tax = int(round(line_sub * p.tax_rate / 100.0))
                line_tot = line_sub + line_tax
                subtotal += line_sub
                tax_total += line_tax
                line_rows.append((p, qty, line_tot))

            total = subtotal + tax_total
            method = methods[(day_offset + b) % len(methods)]
            tendered = total if method != 0 else ((total + 9999) // 10000) * 10000
            change = max(0, tendered - total)

            statements.append(
                "INSERT OR IGNORE INTO Sales "
                "(BillNumber, CreatedAt, CashierId, SubtotalPaise, DiscountPaise, TaxTotalPaise, TotalPaise, PaymentMethod, AmountTenderedPaise, ChangeDuePaise, Status, VoidReason) "
                f"VALUES ({q(bill_no)}, {q(created_at)}, (SELECT Id FROM Users ORDER BY Id LIMIT 1), "
                f"{subtotal}, 0, {tax_total}, {total}, {method}, {tendered}, {change}, 0, NULL);"
            )

            for p, qty, line_tot in line_rows:
                statements.append(
                    "INSERT INTO SaleLines "
                    "(SaleId, ProductId, ProductNameSnapshot, Quantity, UnitPricePaise, TaxRatePercent, LineTotalPaise) "
                    f"SELECT s.Id, pr.Id, {q(p.name)}, {qty}, {p.sell_paise}, {p.tax_rate}, {line_tot} "
                    f"FROM Sales s, Products pr WHERE s.BillNumber = {q(bill_no)} AND pr.Sku = {q(p.sku)};"
                )

    statements.append("COMMIT;")
    sql_text = "\n".join(statements) + "\n"

    if sql_out:
        sql_out.write_text(sql_text, encoding="utf-8")
        print(f"Wrote 14-day SQLite seed SQL to {sql_out}")

    if sqlite_path:
        conn = sqlite3.connect(str(sqlite_path))
        try:
            conn.executescript(sql_text)
        finally:
            conn.close()
        print(f"Applied seed SQL directly to {sqlite_path}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Import Kaggle grocery dataset into Shop POS.")
    parser.add_argument(
        "--source",
        default=os.path.expanduser("~/Downloads/grocery-inventory-and-sales-dataset.zip"),
        help="Path to Kaggle zip or CSV.",
    )
    parser.add_argument("--limit", type=int, default=120, help="Max unique products to import (0 = all).")
    parser.add_argument("--api-url", help="Live API base URL, e.g. https://comproj.samstack.site/api")
    parser.add_argument("--username", help="Admin username for API mode.")
    parser.add_argument("--password", help="Admin password for API mode.")
    parser.add_argument("--sqlite", help="Path to shoppos.db for direct 14-day SQLite seeding.")
    parser.add_argument("--sql-out", help="Write SQLite seed SQL file here.")
    parser.add_argument("--barcodes-html", help="Write scannable EAN-13 barcode HTML sheet here.")
    args = parser.parse_args()

    products = load_dataset(Path(args.source), limit=args.limit)
    print(f"Loaded {len(products)} unique products from {args.source}.")

    if args.barcodes_html:
        out = Path(args.barcodes_html)
        write_barcodes_html(products, out)
        print(f"Wrote scannable barcode sheet to {out}")

    if args.api_url:
        if not args.username or not args.password:
            print("ERROR: --username and --password are required for --api-url.", file=sys.stderr)
            return 2
        push_via_api(args.api_url, args.username, args.password, products)

    if args.sqlite or args.sql_out:
        generate_sqlite_seed(
            products,
            Path(args.sqlite) if args.sqlite else None,
            Path(args.sql_out) if args.sql_out else None,
        )

    print("\nSample barcodes matching imported products:")
    for p in products[:10]:
        print(f"  {p.barcode}  | SKU {p.sku:<12} | {p.name:<25} | ₹{p.sell_paise // 100}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
