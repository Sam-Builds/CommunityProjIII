// Read-only mock data for the GitHub Pages showcase demo (never calls the live API).
const DEMO_PRODUCTS = [
  { name: 'Samsung 25W charger', sku: '884021', category: 'Electronics', costPaise: 180000, sellPaise: 245000, stock: 14, threshold: 5 },
  { name: 'Basmati rice 5 kg', sku: '100234', category: 'Grocery', costPaise: 52000, sellPaise: 60000, stock: 0, threshold: 10 },
  { name: 'Tata tea 1 kg', sku: '330871', category: 'Beverages', costPaise: 26000, sellPaise: 32000, stock: 6, threshold: 10 },
  { name: 'Bournvita 500 g', sku: '552190', category: 'Beverages', costPaise: 30000, sellPaise: 38500, stock: 3, threshold: 8 },
  { name: 'Amul butter 500 g', sku: '771120', category: 'Dairy', costPaise: 23000, sellPaise: 28500, stock: 9, threshold: 10 },
  { name: 'Maggi 70 g pack', sku: '118830', category: 'Grocery', costPaise: 1200, sellPaise: 1400, stock: 120, threshold: 10 },
  { name: 'Parle-G 800 g', sku: '224551', category: 'Grocery', costPaise: 7500, sellPaise: 9000, stock: 48, threshold: 10 },
  { name: 'Colgate 200 g', sku: '409912', category: 'Personal care', costPaise: 8500, sellPaise: 10500, stock: 30, threshold: 10 }
];

function formatPaiseINR(paise) {
  const rupees = Math.floor(paise / 100);
  const str = rupees.toString();
  if (str.length <= 3) return `₹${str}`;
  const lastThree = str.slice(-3);
  const rest = str.slice(0, -3).replace(/\B(?=(\d{2})+(?!\d))/g, ',');
  return `₹${rest},${lastThree}`;
}

function stockBadge(stock, threshold) {
  if (stock <= 0) return '<span class="badge badge-out">Out of stock</span>';
  if (stock <= threshold) return '<span class="badge badge-low">Low stock</span>';
  return '<span class="badge badge-ok">In stock</span>';
}

let activeCategory = 'All';

function renderDemoTable() {
  const query = (document.getElementById('demo-search')?.value || '').trim().toLowerCase();
  const tbody = document.getElementById('demo-tbody');
  if (!tbody) return;

  const filtered = DEMO_PRODUCTS.filter((p) => {
    if (activeCategory !== 'All' && p.category !== activeCategory) return false;
    if (!query) return true;
    return p.name.toLowerCase().includes(query) || p.sku.includes(query);
  });

  tbody.innerHTML = filtered
    .map(
      (p) => `<tr>
        <td><strong>${p.name}</strong></td>
        <td>${p.sku}</td>
        <td>${p.category}</td>
        <td>${formatPaiseINR(p.costPaise)}</td>
        <td>${formatPaiseINR(p.sellPaise)}</td>
        <td>${p.stock}</td>
        <td>${stockBadge(p.stock, p.threshold)}</td>
      </tr>`
    )
    .join('');
}

document.addEventListener('DOMContentLoaded', () => {
  const searchEl = document.getElementById('demo-search');
  if (searchEl) searchEl.addEventListener('input', renderDemoTable);

  document.querySelectorAll('[data-category]').forEach((btn) => {
    btn.addEventListener('click', () => {
      activeCategory = btn.getAttribute('data-category');
      document.querySelectorAll('[data-category]').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      renderDemoTable();
    });
  });

  renderDemoTable();
});
