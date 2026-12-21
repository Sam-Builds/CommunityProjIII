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

const SITE_STRINGS = {
  en: {
    pageTitle: 'Shop POS — Inventory, Billing & Sales for Small Shops',
    navFeatures: 'Features',
    navDemo: 'Live Demo',
    navImpact: 'Field Survey',
    navAbout: 'About',
    navContact: 'Contact',
    heroPill: 'Course Societal Project',
    heroTitle: 'Fast counter billing, stock tracking, and audit trails for small shops.',
    heroSubtitle: 'Shop POS pairs a local ASP.NET Core & SQLite server with a full-screen counter kiosk, a role-aware web portal, and a mobile stock & price-check app.',
    heroTryDemo: 'Try Read-Only Demo',
    heroExplore: 'Explore Screens',
    featuresTitle: 'Built for every role in the shop',
    featuresSubtitle: 'One shared Material 3 design system across counter kiosk, web portal, and mobile.',
    cardKioskTitle: 'Counter Kiosk',
    cardKioskBody: 'USB barcode scanning, hold/resume bills, manager-PIN discount guard, shift cash drawer reconciliation, and Cash/Card/UPI/Other payments.',
    cardMobileTitle: 'Mobile Inventory',
    cardMobileBody: 'Camera barcode scanning, instant stock-in with offline caching, low-stock alerts, and cashier price check.',
    cardWebTitle: 'Web Portal',
    cardWebBody: 'Manage products, categories, stock adjustments, user roles, shop settings, and full audit logs.',
    cardReportsTitle: 'Sales & Reports',
    cardReportsBody: 'Daily revenue charts, top products, stock valuation, and Cash vs Card/UPI/Other breakdowns.',
    demoTitle: 'Interactive Web Portal Demo',
    demoBanner: 'Read-Only Demo (Mock Data) — This preview runs entirely in your browser and is not connected to a live Shop POS server.',
    demoSearchPlaceholder: 'Search by product name or SKU',
    catAll: 'All',
    colProduct: 'Product',
    colSku: 'SKU',
    colCategory: 'Category',
    colCost: 'Cost',
    colPrice: 'Price',
    colStock: 'Stock',
    colStatus: 'Status',
    statusInStock: 'In stock',
    statusLowStock: 'Low stock',
    statusOutOfStock: 'Out of stock',
    impactTitle: 'How it helps small shops',
    impactWhoTitle: 'Who it is for',
    impactWhoBody: 'Neighborhood kirana stores, mini-marts, and small electronics/general shops that need fast counter billing on affordable Linux/Windows hardware without monthly SaaS lock-in.',
    impactSurveyTitle: 'Field Survey Results',
    impactSurveyBody: '[PLACEHOLDER: Insert number of shops surveyed, key pain points observed (e.g. manual stock counts, billing delays, price lookup errors), and post-demo feedback from shopkeepers.]',
    aboutTitle: 'About the Project',
    aboutCourseLabel: 'Course:',
    aboutCourseValue: '[PLACEHOLDER: Course Name — 3rd Semester Community / Societal Project]',
    aboutTeamLabel: 'Team Members:',
    aboutTeamValue: '[PLACEHOLDER: Add team member names and roles]',
    aboutRepoLabel: 'Repository:',
    contactTitle: 'Contact & Feedback',
    contactNote: 'To activate this form on GitHub Pages, create a free form at formspree.io and replace [PLACEHOLDER: FORMSPREE_FORM_ID] in the form action URL below with your Formspree ID.',
    contactNamePlaceholder: 'Your name',
    contactEmailPlaceholder: 'Your email',
    contactMsgPlaceholder: 'Feedback or shop inquiry',
    contactSubmit: 'Send feedback',
    footerText: 'Shop POS · Built with ASP.NET Core, SQLite, and Flutter'
  },
  kn: {
    pageTitle: 'Shop POS — ಸಣ್ಣ ಅಂಗಡಿಗಳಿಗಾಗಿ ಸ್ಟಾಕ್, ಬಿಲ್ಲಿಂಗ್ ಮತ್ತು ಮಾರಾಟ',
    navFeatures: 'ವೈಶಿಷ್ಟ್ಯಗಳು',
    navDemo: 'ಲೈವ್ ಡೆಮೊ',
    navImpact: 'ಕ್ಷೇತ್ರ ಸಮೀಕ್ಷೆ',
    navAbout: 'ಯೋಜನೆ ಬಗ್ಗೆ',
    navContact: 'ಸಂಪರ್ಕ',
    heroPill: 'ಕೋರ್ಸ್ ಸಮಾಜಮುಖಿ ಯೋಜನೆ',
    heroTitle: 'ಸಣ್ಣ ಅಂಗಡಿಗಳಿಗೆ ವೇಗದ ಕೌಂಟರ್ ಬಿಲ್ಲಿಂಗ್, ಸ್ಟಾಕ್ ಟ್ರ್ಯಾಕಿಂಗ್ ಮತ್ತು ಆಡಿಟ್ ದಾಖಲೆಗಳು.',
    heroSubtitle: 'Shop POS ಸ್ಥಳೀಯ ASP.NET Core ಮತ್ತು SQLite ಸರ್ವರ್ ಜೊತೆಗೆ ಫುಲ್-ಸ್ಕ್ರೀನ್ ಕೌಂಟರ್ ಕಿಯೋಸ್ಕ್, ವೆಬ್ ಪೋರ್ಟಲ್ ಮತ್ತು ಮೊಬೈಲ್ ಸ್ಟಾಕ್ ಅಪ್ಲಿಕೇಶನ್ ಅನ್ನು ಒದಗಿಸುತ್ತದೆ.',
    heroTryDemo: 'ಡೆಮೊ ನೋಡಿ',
    heroExplore: 'ಸ್ಕ್ರೀನ್‌ಗಳನ್ನು ನೋಡಿ',
    featuresTitle: 'ಅಂಗಡಿಯ ಪ್ರತಿಯೊಂದು ಪಾತ್ರಕ್ಕೂ ಸಿದ್ಧವಾಗಿದೆ',
    featuresSubtitle: 'ಕೌಂಟರ್ ಕಿಯೋಸ್ಕ್, ವೆಬ್ ಪೋರ್ಟಲ್ ಮತ್ತು ಮೊಬೈಲ್‌ನಲ್ಲಿ ಒಂದೇ Material 3 ವಿನ್ಯಾಸ.',
    cardKioskTitle: 'ಕೌಂಟರ್ ಕಿಯೋಸ್ಕ್',
    cardKioskBody: 'USB ಬಾರ್‌ಕೋಡ್ ಸ್ಕ್ಯಾನಿಂಗ್, ಬಿಲ್ ಹೋಲ್ಡ್/ಮರುಪ್ರಾರಂಭ, ಮ್ಯಾನೇಜರ್ ಪಿನ್ ರಿಯಾಯಿತಿ ನಿಯಂತ್ರಣ, ಶಿಫ್ಟ್ ನಗದು ಲೆಕ್ಕಾಚಾರ ಮತ್ತು ನಗದು/ಕಾರ್ಡ್/UPI/ಇತರೆ ಪಾವತಿಗಳು.',
    cardMobileTitle: 'ಮೊಬೈಲ್ ಸ್ಟಾಕ್',
    cardMobileBody: 'ಕ್ಯಾಮೆರಾ ಬಾರ್‌ಕೋಡ್ ಸ್ಕ್ಯಾನ್, ಆಫ್‌ಲೈನ್ ಕ್ಯಾಶ್ ಜೊತೆ ತಕ್ಷಣದ ಸ್ಟಾಕ್ ಒಳಕ್ಕೆ, ಕಡಿಮೆ ಸ್ಟಾಕ್ ಎಚ್ಚರಿಕೆಗಳು ಮತ್ತು ಬೆಲೆ ಪರಿಶೀಲನೆ.',
    cardWebTitle: 'ವೆಬ್ ಪೋರ್ಟಲ್',
    cardWebBody: 'ಉತ್ಪನ್ನಗಳು, ವರ್ಗಗಳು, ಸ್ಟಾಕ್ ಹೊಂದಾಣಿಕೆ, ಬಳಕೆದಾರರ ಪಾತ್ರಗಳು, ಅಂಗಡಿ ಸೆಟ್ಟಿಂಗ್‌ಗಳು ಮತ್ತು ಪೂರ್ಣ ಆಡಿಟ್ ಲಾಗ್‌ಗಳನ್ನು ನಿರ್ವಹಿಸಿ.',
    cardReportsTitle: 'ಮಾರಾಟ ಮತ್ತು ವರದಿಗಳು',
    cardReportsBody: 'ದೈನಂದಿನ ಆದಾಯ ಚಾರ್ಟ್‌ಗಳು, ಟಾಪ್ ಉತ್ಪನ್ನಗಳು, ಸ್ಟಾಕ್ ಮೌಲ್ಯಮಾಪನ ಮತ್ತು ಪಾವತಿ ವಿಧಾನಗಳ ವಿವರ.',
    demoTitle: 'ವೆಬ್ ಪೋರ್ಟಲ್ ಡೆಮೊ',
    demoBanner: 'ಓದಲು ಮಾತ್ರ ಡೆಮೊ (ಮಾದರಿ ಡೇಟಾ) — ಇದು ನಿಮ್ಮ ಬ್ರೌಸರ್‌ನಲ್ಲಿ ಮಾತ್ರ ಚಲಿಸುತ್ತದೆ ಮತ್ತು ಲೈವ್ Shop POS ಸರ್ವರ್‌ಗೆ ಸಂಪರ್ಕಗೊಂಡಿಲ್ಲ.',
    demoSearchPlaceholder: 'ಉತ್ಪನ್ನದ ಹೆಸರು ಅಥವಾ SKU ಹುಡುಕಿ',
    catAll: 'ಎಲ್ಲಾ',
    colProduct: 'ಉತ್ಪನ್ನ',
    colSku: 'SKU',
    colCategory: 'ವರ್ಗ',
    colCost: 'ಖರೀದಿ ಬೆಲೆ',
    colPrice: 'ಮಾರಾಟ ಬೆಲೆ',
    colStock: 'ಸ್ಟಾಕ್',
    colStatus: 'ಸ್ಥಿತಿ',
    statusInStock: 'ಸ್ಟಾಕ್ ಇದೆ',
    statusLowStock: 'ಕಡಿಮೆ ಸ್ಟಾಕ್',
    statusOutOfStock: 'ಸ್ಟಾಕ್ ಮುಗಿದಿದೆ',
    impactTitle: 'ಸಣ್ಣ ಅಂಗಡಿಗಳಿಗೆ ಹೇಗೆ ಸಹಾಯವಾಗುತ್ತದೆ',
    impactWhoTitle: 'ಇದು ಯಾರಿಗಾಗಿ',
    impactWhoBody: 'ತಿಂಗಳ ಶುಲ್ಕವಿಲ್ಲದೆ ಕಡಿಮೆ ವೆಚ್ಚದ Linux/Windows ಕಂಪ್ಯೂಟರ್‌ಗಳಲ್ಲಿ ವೇಗದ ಬಿಲ್ಲಿಂಗ್ ಬಯಸುವ ಕಿರಾಣಿ ಅಂಗಡಿಗಳು, ಮಿನಿ-ಮಾರ್ಟ್‌ಗಳು ಮತ್ತು ಸಣ್ಣ ಅಂಗಡಿಗಳಿಗೆ.',
    impactSurveyTitle: 'ಕ್ಷೇತ್ರ ಸಮೀಕ್ಷೆಯ ಫಲಿತಾಂಶಗಳು',
    impactSurveyBody: '[PLACEHOLDER: ಸಮೀಕ್ಷೆ ಮಾಡಿದ ಅಂಗಡಿಗಳ ಸಂಖ್ಯೆ, ಕಂಡುಬಂದ ಸಮಸ್ಯೆಗಳು ಮತ್ತು ಅಂಗಡಿಕಾರರ ಪ್ರತಿಕ್ರಿಯೆಯನ್ನು ಇಲ್ಲಿ ಸೇರಿಸಿ.]',
    aboutTitle: 'ಯೋಜನೆಯ ಬಗ್ಗೆ',
    aboutCourseLabel: 'ಕೋರ್ಸ್:',
    aboutCourseValue: '[PLACEHOLDER: ಕೋರ್ಸ್ ಹೆಸರು — 3ನೇ ಸೆಮಿಸ್ಟರ್ ಸಮಾಜಮುಖಿ ಯೋಜನೆ]',
    aboutTeamLabel: 'ತಂಡದ ಸದಸ್ಯರು:',
    aboutTeamValue: '[PLACEHOLDER: ತಂಡದ ಸದಸ್ಯರ ಹೆಸರುಗಳು ಮತ್ತು ಪಾತ್ರಗಳನ್ನು ಸೇರಿಸಿ]',
    aboutRepoLabel: 'ರೆಪೊಸಿಟರಿ:',
    contactTitle: 'ಸಂಪರ್ಕ ಮತ್ತು ಪ್ರತಿಕ್ರಿಯೆ',
    contactNote: 'GitHub Pages ನಲ್ಲಿ ಈ ಫಾರ್ಮ್ ಅನ್ನು ಸಕ್ರಿಯಗೊಳಿಸಲು formspree.io ನಲ್ಲಿ ಉಚಿತ ಫಾರ್ಮ್ ರಚಿಸಿ ಮತ್ತು [PLACEHOLDER: FORMSPREE_FORM_ID] ಬದಲಾಯಿಸಿ.',
    contactNamePlaceholder: 'ನಿಮ್ಮ ಹೆಸರು',
    contactEmailPlaceholder: 'ನಿಮ್ಮ ಇಮೇಲ್',
    contactMsgPlaceholder: 'ಪ್ರತಿಕ್ರಿಯೆ ಅಥವಾ ಅಂಗಡಿ ವಿಚಾರಣೆ',
    contactSubmit: 'ಪ್ರತಿಕ್ರಿಯೆ ಕಳುಹಿಸಿ',
    footerText: 'Shop POS · ASP.NET Core, SQLite ಮತ್ತು Flutter ನಿಂದ ನಿರ್ಮಿಸಲಾಗಿದೆ'
  }
};

let currentLang = localStorage.getItem('shoppos_lang') === 'kn' ? 'kn' : 'en';
let activeCategory = 'All';

function formatPaiseINR(paise) {
  const rupees = Math.floor(paise / 100);
  const str = rupees.toString();
  if (str.length <= 3) return `₹${str}`;
  const lastThree = str.slice(-3);
  const rest = str.slice(0, -3).replace(/\B(?=(\d{2})+(?!\d))/g, ',');
  return `₹${rest},${lastThree}`;
}

function stockBadge(stock, threshold) {
  const t = SITE_STRINGS[currentLang];
  if (stock <= 0) return `<span class="badge badge-out">${t.statusOutOfStock}</span>`;
  if (stock <= threshold) return `<span class="badge badge-low">${t.statusLowStock}</span>`;
  return `<span class="badge badge-ok">${t.statusInStock}</span>`;
}

function applySiteLanguage() {
  const t = SITE_STRINGS[currentLang];
  document.documentElement.lang = currentLang;
  document.title = t.pageTitle;

  document.querySelectorAll('[data-i18n]').forEach((el) => {
    const key = el.getAttribute('data-i18n');
    if (t[key]) el.textContent = t[key];
  });

  document.querySelectorAll('[data-i18n-placeholder]').forEach((el) => {
    const key = el.getAttribute('data-i18n-placeholder');
    if (t[key]) el.setAttribute('placeholder', t[key]);
  });

  const btn = document.getElementById('lang-toggle');
  if (btn) {
    btn.innerHTML = currentLang === 'kn'
      ? 'English / <strong>ಕನ್ನಡ</strong>'
      : '<strong>English</strong> / ಕನ್ನಡ';
  }

  renderDemoTable();
}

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
  const langBtn = document.getElementById('lang-toggle');
  if (langBtn) {
    langBtn.addEventListener('click', () => {
      currentLang = currentLang === 'en' ? 'kn' : 'en';
      localStorage.setItem('shoppos_lang', currentLang);
      applySiteLanguage();
    });
  }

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

  applySiteLanguage();
});
