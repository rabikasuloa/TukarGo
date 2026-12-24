const compSyncChannel = typeof BroadcastChannel !== 'undefined' ? new BroadcastChannel('tukargo_sync') : null;

const companyState = {
  company: {
    id: 'f1',
    name: 'Ferretería El Constructor',
    category: 'ferreteria',
    nit: '900.123.456-1',
    phone: '314 555 9012',
    address: 'Cra 5 # 12-40, Centro, Cartago'
  },
  dailyCode: '3104',
  orders: [],
  products: [
    {
      id: 'p1',
      name: 'Cemento Gris Argos 50 kg',
      price: 32500,
      weightKg: 50,
      dimensions: '60 x 40 x 15 cm',
      coverageM2: '1.5 m² (pañete 2cm)',
      specs: 'Resistencia 28 MPa • Norma NTC 121',
      delicate: false,
      image: 'assets/prod-cemento.jpg'
    },
    {
      id: 'p2',
      name: 'Tubo PVC Sanitario 1/2" x 6m',
      price: 18900,
      weightKg: 4,
      dimensions: '600 x 2.1 cm',
      coverageM2: '6 metros lineales',
      specs: 'Presión 250 PSI • Unión soldada',
      delicate: false,
      image: 'assets/prod-tubo-pvc.jpg'
    }
  ]
};

function formatCOP(val) {
  return '$' + Math.round(val).toLocaleString('es-CO');
}

let compToastTimer = null;
function showCompToast(msg) {
  const el = document.getElementById('compToast');
  el.textContent = msg;
  el.classList.remove('hidden');
  clearTimeout(compToastTimer);
  compToastTimer = setTimeout(() => el.classList.add('hidden'), 2600);
}

function renderCompanyOrders() {
  const list = document.getElementById('compOrdersList');
  document.getElementById('compOrdersCount').textContent = `${companyState.orders.length} órdenes`;
  list.innerHTML = '';

  // Organizadas por orden de llegada (1, 2, 3...)
  if (companyState.orders.length === 0) {
    list.innerHTML = `<div class="comp-order-card" style="text-align:center;color:#6B7280;padding:24px;">Esperando nuevas órdenes de clientes...</div>`;
    return;
  }

  const ordered = [...companyState.orders].sort((a, b) => a.arrivalNum - b.arrivalNum);

  ordered.forEach((ord) => {
    const card = document.createElement('div');
    card.className = 'comp-order-card';
    card.innerHTML = `
      <div class="comp-order-top">
        <span class="arrival-badge">Llegada #${ord.arrivalNum} • ${ord.arrivalTime}</span>
        <span class="pickup-code-pill">Código de entrega: <strong>${ord.pickupCode}</strong></span>
      </div>
      <div class="comp-order-body">
        <strong>Materiales:</strong> ${ord.detail} (${ord.weightKg} kg)
      </div>
      <div class="driver-line">
        <span>🚚 <strong>Recoge:</strong> ${ord.driverName} (${ord.driverPlate})</span>
        <span style="color:#059669;font-weight:800;">${ord.status}</span>
      </div>
    `;
    list.appendChild(card);
  });
}

function renderCompanyProducts() {
  const list = document.getElementById('compProductsList');
  document.getElementById('prodCount').textContent = companyState.products.length;
  list.innerHTML = '';

  companyState.products.forEach((p) => {
    const el = document.createElement('div');
    el.className = 'prod-item';
    el.innerHTML = `
      <div>
        <strong>${p.name}</strong>
        <span>${p.weightKg} kg • ${p.dimensions} • ${p.coverageM2}${p.delicate ? ' • Delicado' : ''}</span>
      </div>
      <strong>${formatCOP(p.price)}</strong>
    `;
    list.appendChild(el);
  });
}

function enterDashboard() {
  document.getElementById('dashCompanyName').textContent = companyState.company.name;
  document.getElementById('dashCompanyMeta').textContent = `${companyState.company.address} • ${companyState.company.phone}`;
  document.getElementById('dailyStoreCode').textContent = companyState.dailyCode;

  document.getElementById('companyAuthView').classList.add('hidden');
  document.getElementById('companyDashboard').classList.remove('hidden');
  renderCompanyOrders();
  renderCompanyProducts();
}

const compTabLoginBtn = document.getElementById('compTabLoginBtn');
const compTabRegBtn = document.getElementById('compTabRegBtn');
const companyLoginForm = document.getElementById('companyLoginForm');
const companyRegisterForm = document.getElementById('companyRegisterForm');

compTabLoginBtn.addEventListener('click', () => {
  compTabLoginBtn.classList.add('active');
  compTabRegBtn.classList.remove('active');
  companyLoginForm.classList.remove('hidden');
  companyRegisterForm.classList.add('hidden');
});

compTabRegBtn.addEventListener('click', () => {
  compTabRegBtn.classList.add('active');
  compTabLoginBtn.classList.remove('active');
  companyRegisterForm.classList.remove('hidden');
  companyLoginForm.classList.add('hidden');
});

companyLoginForm.addEventListener('submit', (e) => {
  e.preventDefault();
  enterDashboard();
  showCompToast('Bienvenido al Portal de Empresas ✓');
});

companyRegisterForm.addEventListener('submit', (e) => {
  e.preventDefault();
  const storeId = `custom-${Date.now()}`;
  companyState.company = {
    id: storeId,
    name: document.getElementById('compName').value.trim(),
    category: document.getElementById('compCategory').value,
    nit: document.getElementById('compNit').value.trim(),
    phone: document.getElementById('compPhone').value.trim(),
    address: document.getElementById('compAddress').value.trim()
  };

  try {
    const customStores = JSON.parse(localStorage.getItem('tukargo_custom_stores') || '[]');
    customStores.push({
      id: storeId,
      category: companyState.company.category,
      name: companyState.company.name,
      address: companyState.company.address,
      distance: '1.5 km',
      distanceKm: 1.5,
      rating: '5.0',
      eta: '20-30 min',
      badge: 'Nuevo comercio',
      items: 'Productos recién registrados en TuKarGO',
      image: 'assets/ferreteria1.jpg',
      products: []
    });
    localStorage.setItem('tukargo_custom_stores', JSON.stringify(customStores));
  } catch (_) {}

  enterDashboard();
  showCompToast('Empresa inscrita y publicada en TuKarGO ✓');
});

document.getElementById('demoCompanyBtn').addEventListener('click', enterDashboard);

document.getElementById('compLogoutBtn').addEventListener('click', () => {
  document.getElementById('companyDashboard').classList.add('hidden');
  document.getElementById('companyAuthView').classList.remove('hidden');
});

document.getElementById('regenDailyCodeBtn').addEventListener('click', () => {
  companyState.dailyCode = String(Math.floor(1000 + Math.random() * 9000));
  document.getElementById('dailyStoreCode').textContent = companyState.dailyCode;
  showCompToast(`Nuevo código diario: ${companyState.dailyCode}`);
});

document.getElementById('addProductForm').addEventListener('submit', (e) => {
  e.preventDefault();
  const newProd = {
    id: `cp-${Date.now()}`,
    storeId: companyState.company.id,
    storeName: companyState.company.name,
    name: document.getElementById('prodName').value.trim(),
    price: Number(document.getElementById('prodPrice').value),
    weightKg: Number(document.getElementById('prodWeight').value),
    dimensions: document.getElementById('prodDims').value.trim(),
    coverageM2: document.getElementById('prodCoverage').value.trim(),
    description: document.getElementById('prodSpecs').value.trim(),
    specs: document.getElementById('prodSpecs').value.trim(),
    delicate: document.getElementById('prodDelicate').checked,
    image: 'assets/prod-teja-zinc.jpg'
  };

  companyState.products.unshift(newProd);
  try {
    const saved = JSON.parse(localStorage.getItem('tukargo_custom_products') || '[]');
    saved.unshift(newProd);
    localStorage.setItem('tukargo_custom_products', JSON.stringify(saved));
  } catch (_) {}

  e.target.reset();
  renderCompanyProducts();
  showCompToast('Producto agregado y sincronizado con Clientes ✓');
});

// Recibir órdenes en tiempo real desde la App de Clientes
function handleClientOrder(msg) {
  if (!msg || msg.type !== 'NEW_ORDER_FOR_DRIVER' || !msg.order) return;
  const o = msg.order;
  if (companyState.orders.some((x) => x.id === o.id)) return;

  const now = new Date();
  const timeStr = now.toLocaleTimeString('es-CO', { hour: '2-digit', minute: '2-digit' });
  companyState.orders.push({
    id: o.id,
    arrivalNum: companyState.orders.length + 1,
    arrivalTime: timeStr,
    title: o.title,
    detail: o.detail,
    weightKg: o.weightKg || 20,
    pickupCode: o.pickupCode || String(Math.floor(1000 + Math.random() * 9000)),
    driverName: o.driver?.name || 'Carlos Méndez',
    driverPlate: 'MTC-319',
    status: 'Motocarro en camino a tienda'
  });
  renderCompanyOrders();
  showCompToast(`Nueva orden #${companyState.orders.length} recibida`);
}

if (compSyncChannel) {
  compSyncChannel.onmessage = (e) => {
    handleClientOrder(e.data);
    if (e.data?.type === 'ORDER_STEP_UPDATE') {
      const target = companyState.orders.find((o) => o.id === e.data.orderId);
      if (target) {
        if (e.data.step === 1) target.status = 'Motocarro en camino a tienda';
        else if (e.data.step === 2) target.status = 'Despachado — En camino al cliente';
        else if (e.data.step === 3) target.status = 'Entregado al cliente ✓';
        renderCompanyOrders();
      }
    }
  };
}
window.addEventListener('storage', (e) => {
  if (e.key === 'tukargo_new_order' && e.newValue) {
    try { handleClientOrder(JSON.parse(e.newValue)); } catch (_) {}
  }
});

if (location.search.includes('autologin=1')) {
  enterDashboard();
} else {
  renderCompanyOrders();
  renderCompanyProducts();
}
