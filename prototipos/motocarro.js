const syncChannel = typeof BroadcastChannel !== 'undefined' ? new BroadcastChannel('tukargo_sync') : null;
const CASH_DEBT_LIMIT = 140000;
const TOTAL_DEBT_LIMIT = 250000;

const RANKS_CONFIG = {
  nuevo: {
    name: 'Nuevo',
    ratingRange: '3.8 – 4.4 ★',
    tripsRange: '0 – 15',
    domiCap: 'Domis estándar',
    allowCash: false,
    badge: 'Sin efectivo'
  },
  verificado: {
    name: 'Verificado',
    ratingRange: '4.5 – 4.7 ★',
    tripsRange: '16 – 50',
    domiCap: 'Mejores domis',
    allowCash: true,
    badge: 'Efectivo activo ✓'
  },
  veterano: {
    name: 'Veterano',
    ratingRange: '4.8 – 5.0 ★',
    tripsRange: '+50 entregas',
    domiCap: 'Domis VIP / Top',
    allowCash: true,
    badge: 'Prioridad VIP ★'
  }
};

const driverState = {
  online: true,
  rank: 'verificado',
  earnings: 0,
  appOwesDriver: 0,
  debt: 0,
  tripsCount: 0,
  assignedOffer: null,
  driver: {
    name: 'Jhonatan Ruiz',
    initials: 'JR',
    plate: 'MTC-482',
    phone: '315 890 1234'
  },
  requests: [],
  activeTrip: null,
  history: []
};

function formatCOP(val) {
  return '$' + Math.round(val).toLocaleString('es-CO');
}

function playDriverBeep(kind = 'new') {
  try {
    const AudioCtx = window.AudioContext || window.webkitAudioContext;
    if (!AudioCtx) return;
    const ctx = new AudioCtx();
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = 'triangle';
    if (kind === 'new') {
      osc.frequency.setValueAtTime(660, ctx.currentTime);
      osc.frequency.setValueAtTime(880, ctx.currentTime + 0.1);
    } else {
      osc.frequency.setValueAtTime(523.25, ctx.currentTime);
      osc.frequency.setValueAtTime(783.99, ctx.currentTime + 0.1);
    }
    gain.gain.setValueAtTime(0.25, ctx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.25);
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start();
    osc.stop(ctx.currentTime + 0.26);
  } catch (_) {}
}

let drvToastTimer = null;
function showDrvToast(msg) {
  const el = document.getElementById('drvToast');
  el.textContent = msg;
  el.classList.remove('hidden');
  clearTimeout(drvToastTimer);
  drvToastTimer = setTimeout(() => el.classList.add('hidden'), 2500);
}

function broadcastStep(orderId, step) {
  const payload = { type: 'ORDER_STEP_UPDATE', orderId, step, driver: driverState.driver };
  if (syncChannel) syncChannel.postMessage(payload);
  localStorage.setItem('tukargo_last_event', JSON.stringify({ ...payload, ts: Date.now() }));
}

function getCollectedAmount(order) {
  if (typeof order.totalCollected === 'number' && order.totalCollected > 0) {
    return order.totalCollected;
  }
  const match = String(order.detail || '').match(/Total\s+\$([\d.,]+)/i);
  if (match) {
    const parsed = Number(match[1].replace(/\./g, '').replace(/,/g, ''));
    if (!Number.isNaN(parsed) && parsed > 0) return parsed;
  }
  return order.payToDriver;
}

function getAvailableRequestsForDebt() {
  if (driverState.debt >= TOTAL_DEBT_LIMIT) return [];
  const rankCfg = RANKS_CONFIG[driverState.rank];
  if (!rankCfg.allowCash || driverState.debt >= CASH_DEBT_LIMIT) {
    return driverState.requests.filter((r) => !r.paymentMethod.toLowerCase().includes('efectivo'));
  }
  return driverState.requests;
}

function renderRankCard() {
  const cfg = RANKS_CONFIG[driverState.rank];
  document.getElementById('rankTitleLabel').textContent = cfg.name;
  document.getElementById('rankRatingRange').textContent = cfg.ratingRange;
  document.getElementById('rankTripsRange').textContent = cfg.tripsRange;
  document.getElementById('rankDomiCap').textContent = cfg.domiCap;

  const badge = document.getElementById('rankCashBadge');
  badge.textContent = cfg.badge;
  badge.classList.toggle('no-cash', !cfg.allowCash);

  document.querySelectorAll('.rank-btn').forEach((btn) => {
    btn.classList.toggle('active', btn.dataset.rank === driverState.rank);
  });
}

function renderDebtProgress() {
  const debt = driverState.debt;
  const totalPct = Math.min(100, (debt / TOTAL_DEBT_LIMIT) * 100);

  document.getElementById('debtAmountLabel').textContent = formatCOP(debt);
  const topDebtEl = document.getElementById('todayDebt');
  if (topDebtEl) {
    topDebtEl.textContent = formatCOP(debt);
    topDebtEl.style.color =
      debt >= TOTAL_DEBT_LIMIT ? '#DC2626' : debt >= CASH_DEBT_LIMIT ? '#D97706' : '#059669';
  }

  const bar = document.getElementById('unifiedLimitBar');
  bar.style.width = `${totalPct}%`;
  bar.className = 'debt-bar-fill';

  const pill = document.getElementById('debtStatusPill');
  pill.className = 'debt-status-pill';

  if (debt >= TOTAL_DEBT_LIMIT) {
    bar.classList.add('danger');
    pill.textContent = 'Límite';
    pill.classList.add('blocked');
  } else if (debt >= CASH_DEBT_LIMIT) {
    bar.classList.add('warn');
    pill.textContent = 'Sin efectivo';
    pill.classList.add('warn');
  } else {
    pill.textContent = 'Al día';
  }
}

function renderStats() {
  document.getElementById('todayEarnings').textContent = formatCOP(driverState.earnings);
  document.getElementById('todayTrips').textContent = driverState.tripsCount;

  const visibleReqs = getAvailableRequestsForDebt();
  const badge = document.getElementById('reqBadge');
  badge.textContent = visibleReqs.length;
  badge.classList.toggle('hidden', visibleReqs.length === 0);
  renderRankCard();
  renderDebtProgress();
}

function renderRequests() {
  const container = document.getElementById('driverRadarMapContainer');
  if (!container) return;

  const trip = driverState.activeTrip;
  const offer = driverState.assignedOffer;
  const hasOffer = Boolean(offer);

  let statusText = 'Buscando pedidos cercanos en Cartago...';
  if (!driverState.online) statusText = 'Estás desconectado';
  else if (driverState.debt >= TOTAL_DEBT_LIMIT) statusText = 'Cuenta pausada por límite ($250.000)';
  else if (trip) {
    statusText =
      trip.step >= 4
        ? `En camino al cliente • ${trip.distanceToTargetM} m`
        : `Hacia ${trip.title} • ${trip.distanceToTargetM} m`;
  } else if (hasOffer) {
    statusText = `¡Pedido asignado! ${offer.title}`;
  }

  // Coordenadas en el mapa según estado
  let motoX = 165;
  let motoY = 176;
  let showPickupPin = false;
  let showDropoffPin = false;
  let pendingRoute = '';
  let traveledRoute = '';
  let radiusCx = 0;
  let radiusCy = 0;
  let inZone = false;

  if (trip) {
    inZone = trip.distanceToTargetM <= 50;
    showPickupPin = true;
    showDropoffPin = trip.step >= 4;

    if (trip.step === 1) {
      motoX = inZone ? 115 : 68;
      motoY = inZone ? 112 : 264;
      pendingRoute = 'M68 264 L115 264 L115 88';
      traveledRoute = inZone ? 'M68 264 L115 264 L115 112' : 'M68 264';
      radiusCx = 115;
      radiusCy = 88;
    } else if (trip.step === 2 || trip.step === 3) {
      motoX = 115;
      motoY = 88;
      pendingRoute = 'M68 264 L115 264 L115 88';
      traveledRoute = 'M68 264 L115 264 L115 88';
      radiusCx = 115;
      radiusCy = 88;
      inZone = true;
    } else if (trip.step >= 4) {
      motoX = inZone ? 220 : 220;
      motoY = inZone ? 242 : 132;
      pendingRoute = 'M115 88 L220 88 L220 264';
      traveledRoute = inZone
        ? 'M68 264 L115 264 L115 88 L220 88 L220 242'
        : 'M68 264 L115 264 L115 88 L220 88 L220 132';
      radiusCx = 220;
      radiusCy = 264;
    }
  } else if (hasOffer) {
    motoX = 115;
    motoY = 264;
    showPickupPin = true;
    pendingRoute = 'M115 264 L115 88';
  }

  let footerHtml = '';
  if (!trip && driverState.online && driverState.debt < TOTAL_DEBT_LIMIT && !hasOffer) {
    footerHtml = `<button type="button" class="sim-assign-pill" id="simAssignBtn">Simular asignación automática</button>`;
  } else if (trip) {
    if (trip.step === 1) {
      footerHtml = `
        <div class="trip-floating-footer">
          <div style="display:flex;justify-content:space-between;align-items:center;font-size:12px;">
            <strong style="color:#0F2942;">📍 ${trip.title}</strong>
            <span style="color:${inZone ? '#059669' : '#64748B'};font-weight:800;">${trip.distanceToTargetM} m (Radio ≤ 50m)</span>
          </div>
          <div style="display:flex;gap:8px;margin-top:8px;">
            ${
              !inZone
                ? `<button type="button" class="sim-btn" id="simApproachBtn" style="margin-top:0;height:38px;flex:1;">Acercarme (&lt; 50m)</button>`
                : ''
            }
            <button type="button" class="cta-btn" id="arrivedStoreBtn" style="margin-top:0;height:38px;flex:1;font-size:12.5px;${!inZone ? 'opacity:0.45;cursor:not-allowed;' : ''}" ${!inZone ? 'disabled' : ''}>Llegué a la tienda</button>
          </div>
        </div>
      `;
    } else if (trip.step === 2 || trip.step === 3) {
      footerHtml = `
        <div class="trip-floating-footer">
          <div style="display:flex;justify-content:space-between;align-items:center;font-size:12px;">
            <strong style="color:#0F2942;">📦 En ${trip.title}</strong>
            <button type="button" class="link-btn" id="reopenStepSheetBtn">Ingresar código</button>
          </div>
        </div>
      `;
    } else if (trip.step === 4) {
      footerHtml = `
        <div class="trip-floating-footer">
          <div style="display:flex;justify-content:space-between;align-items:center;font-size:12px;">
            <strong style="color:#0F2942;">🏠 ${trip.dropoffAddress.split(',')[0]}</strong>
            <span style="color:${inZone ? '#059669' : '#64748B'};font-weight:800;">${trip.distanceToTargetM} m (Radio ≤ 50m)</span>
          </div>
          <div style="display:flex;gap:8px;margin-top:8px;">
            ${
              !inZone
                ? `<button type="button" class="sim-btn" id="simApproachClientBtn" style="margin-top:0;height:38px;flex:1;">Llegar al cliente (&lt; 50m)</button>`
                : ''
            }
            <button type="button" class="cta-btn" id="openFinalPinBtn" style="margin-top:0;height:38px;flex:1;font-size:12.5px;${!inZone ? 'opacity:0.45;cursor:not-allowed;' : ''}" ${!inZone ? 'disabled' : ''}>Entregar pedido</button>
          </div>
        </div>
      `;
    }
  }

  container.innerHTML = `
    <div class="radar-map-frame">
      <div class="radar-status-bar">
        <span style="display:inline-flex;align-items:center;gap:7px;">
          <span class="pulse-dot" style="background:${driverState.online && driverState.debt < TOTAL_DEBT_LIMIT ? '#10B981' : '#EF4444'}"></span>
          <span>${statusText}</span>
        </span>
      </div>

      <svg viewBox="0 0 330 340" xmlns="http://www.w3.org/2000/svg">
        <rect width="330" height="340" fill="#E6ECF3"/>
        <rect x="20" y="20" width="85" height="58" rx="6" fill="#DCE4EE"/>
        <rect x="125" y="20" width="85" height="58" rx="6" fill="#D1FAE5"/>
        <rect x="230" y="20" width="80" height="58" rx="6" fill="#DCE4EE"/>
        <rect x="20" y="98" width="85" height="68" rx="6" fill="#DCE4EE"/>
        <rect x="125" y="98" width="85" height="68" rx="6" fill="#DCE4EE"/>
        <rect x="230" y="98" width="80" height="68" rx="6" fill="#DCE4EE"/>
        <rect x="20" y="186" width="85" height="68" rx="6" fill="#D1FAE5"/>
        <rect x="125" y="186" width="85" height="68" rx="6" fill="#DCE4EE"/>
        <rect x="230" y="186" width="80" height="68" rx="6" fill="#DCE4EE"/>

        <g stroke="#CBD5E1" stroke-width="16" stroke-linecap="round" fill="none">
          <path d="M0 88 H330 M0 176 H330 M0 264 H330 M115 0 V340 M220 0 V340"/>
        </g>
        <g stroke="#FFFFFF" stroke-width="11" stroke-linecap="round" fill="none">
          <path d="M0 88 H330 M0 176 H330 M0 264 H330 M115 0 V340 M220 0 V340"/>
        </g>

        <text x="55" y="91" font-size="7" font-weight="700" fill="#64748B">Cll 10</text>
        <text x="155" y="179" font-size="7" font-weight="700" fill="#64748B">Cll 14</text>
        <text x="118" y="310" font-size="7" font-weight="700" fill="#64748B">Cra 5</text>
        <text x="223" y="310" font-size="7" font-weight="700" fill="#64748B">Cra 8</text>

        ${pendingRoute ? `<path d="${pendingRoute}" fill="none" stroke="#94A3B8" stroke-width="5" stroke-dasharray="6 5" stroke-linecap="round" stroke-linejoin="round"/>` : ''}
        ${traveledRoute ? `<path d="${traveledRoute}" fill="none" stroke="#059669" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>` : ''}

        ${
          trip
            ? `<circle cx="${radiusCx}" cy="${radiusCy}" r="26" fill="${inZone ? 'rgba(5, 150, 105, 0.16)' : 'rgba(15, 41, 66, 0.08)'}" stroke="${inZone ? '#059669' : '#64748B'}" stroke-width="1.5" stroke-dasharray="3 3"/>`
            : ''
        }

        ${
          showPickupPin
            ? `
              <g transform="translate(115, 88)">
                <circle r="8" fill="#0F2942" stroke="#FFFFFF" stroke-width="2.5"/>
                <rect x="-36" y="-25" width="72" height="15" rx="7.5" fill="#0F2942"/>
                <text y="-15" text-anchor="middle" font-size="8" font-weight="700" fill="#FFFFFF">Tienda</text>
              </g>
            `
            : ''
        }

        ${
          showDropoffPin
            ? `
              <g transform="translate(220, 264)">
                <circle r="8" fill="#10B981" stroke="#FFFFFF" stroke-width="2.5"/>
                <rect x="-36" y="-25" width="72" height="15" rx="7.5" fill="#065F46"/>
                <text y="-15" text-anchor="middle" font-size="8" font-weight="700" fill="#FFFFFF">Entrega</text>
              </g>
            `
            : ''
        }

        <!-- Mi Motocarro -->
        <g transform="translate(${motoX}, ${motoY})">
          <circle class="moto-radar" r="22" fill="rgba(5, 150, 105, 0.3)"/>
          <circle r="13" fill="#059669" stroke="#FFFFFF" stroke-width="3"/>
          <path d="M-5 2.5 H5 V-1 L2.5 -4.5 H-3.5 L-5 -1 Z" fill="#FFFFFF"/>
          <rect x="-32" y="16" width="64" height="14" rx="7" fill="#065F46"/>
          <text y="25.5" text-anchor="middle" font-size="7.5" font-weight="800" fill="#FFFFFF">Mi Motocarro</text>
        </g>
      </svg>

      ${footerHtml}
    </div>
  `;

  document.getElementById('simAssignBtn')?.addEventListener('click', () => {
    const pool = getAvailableRequestsForDebt();
    if (pool.length === 0) {
      showDrvToast('No hay pedidos compatibles disponibles');
      return;
    }
    assignOrderToDriver(pool[0]);
  });

  document.getElementById('simApproachBtn')?.addEventListener('click', () => {
    trip.distanceToTargetM = 18;
    playDriverBeep('ok');
    renderRequests();
    showDrvToast('Dentro del radio de 50 m ✓');
  });

  document.getElementById('arrivedStoreBtn')?.addEventListener('click', () => {
    if (trip.distanceToTargetM > 50) return;
    trip.step = 2;
    playDriverBeep('ok');
    renderRequests();
    openTripCodeSheet();
  });

  document.getElementById('reopenStepSheetBtn')?.addEventListener('click', openTripCodeSheet);

  document.getElementById('simApproachClientBtn')?.addEventListener('click', () => {
    trip.distanceToTargetM = 15;
    playDriverBeep('ok');
    renderRequests();
    showDrvToast('En la zona del cliente (< 50 m) ✓');
  });

  document.getElementById('openFinalPinBtn')?.addEventListener('click', () => {
    if (trip.distanceToTargetM > 50) return;
    openTripCodeSheet();
  });
}

function assignOrderToDriver(order) {
  if (!driverState.online || driverState.debt >= TOTAL_DEBT_LIMIT || driverState.activeTrip) return;
  driverState.assignedOffer = order;
  playDriverBeep('new');
  renderRequests();

  const collected = getCollectedAmount(order);
  const owedIfCash = order.paymentMethod.toLowerCase().includes('efectivo')
    ? Math.max(0, collected - order.payToDriver)
    : 0;

  drvSheetContent.innerHTML = `
    <div style="display:flex;justify-content:space-between;align-items:center;">
      <span style="background:#ECFDF5;color:#059669;font-size:11px;font-weight:800;padding:4px 10px;border-radius:99px;">
        🔔 Viaje asignado para ti
      </span>
      <strong style="font-size:19px;color:#059669;font-weight:800;">${formatCOP(order.payToDriver)}</strong>
    </div>

    <h3 style="font-size:17px;font-weight:800;color:#0F2942;margin-top:10px;">${order.title}</h3>
    <p style="font-size:12.5px;color:#6B7280;margin-top:2px;">📍 Recoger en: ${order.pickupAddress}</p>

    <div class="req-items-box" style="margin-top:10px;">
      📦 ${order.detail}<br/>
      ⚖️ Peso: <strong>${order.weightKg} / 550 kg</strong> • 💳 ${order.paymentMethod}
      ${
        owedIfCash > 0
          ? `<br/>💵 Cobras al cliente: <strong>${formatCOP(collected)}</strong> → Saldo a deber: <strong>${formatCOP(owedIfCash)}</strong>`
          : ''
      }
    </div>

    <div style="display:grid;grid-template-columns:1fr 1.6fr;gap:10px;margin-top:14px;">
      <button type="button" class="pay-debt-btn" id="rejectOfferBtn" style="height:48px;border-color:#CBD5E1;color:#64748B;">Rechazar</button>
      <button type="button" class="cta-btn" id="acceptOfferBtn" style="margin-top:0;height:48px;">Aceptar viaje</button>
    </div>
  `;

  drvModalBackdrop.classList.remove('hidden');

  document.getElementById('rejectOfferBtn').addEventListener('click', () => {
    const rejected = driverState.assignedOffer;
    driverState.assignedOffer = null;
    if (rejected) {
      const idx = driverState.requests.findIndex((r) => r.id === rejected.id);
      if (idx !== -1) {
        driverState.requests.push(driverState.requests.splice(idx, 1)[0]);
      }
    }
    closeDrvModal();
    renderRequests();
    showDrvToast('Viaje rechazado • Buscando otro...');
  });

  document.getElementById('acceptOfferBtn').addEventListener('click', () => {
    driverState.assignedOffer = null;
    closeDrvModal();
    acceptRequest(order.id);
  });
}

function acceptRequest(reqId) {
  const idx = driverState.requests.findIndex((r) => r.id === reqId);
  if (idx === -1) return;
  const req = driverState.requests.splice(idx, 1)[0];
  try {
    const pending = JSON.parse(localStorage.getItem('tukargo_pending_orders') || '[]');
    localStorage.setItem(
      'tukargo_pending_orders',
      JSON.stringify(pending.filter((o) => o.id !== reqId))
    );
  } catch (_) {}
  driverState.activeTrip = {
    ...req,
    storeCode: req.storeCode || '3104',
    pickupCode: req.pickupCode || '6520',
    step: 1, // 1: Yendo a tienda, 2: Código tienda, 3: Código salida pedido, 4: Yendo a cliente + código final
    distanceToTargetM: 220
  };
  playDriverBeep('ok');
  broadcastStep(req.id, 1);
  renderStats();
  renderRequests();
  renderActiveTrip();
  switchDriverTab('requests');
  showDrvToast('Carrera aceptada • Dirígete a la tienda');
}

function buildDriverMapSVG(trip) {
  const showDropoff = trip.step >= 4;
  const inZone = trip.distanceToTargetM <= 50;
  let motoX = 48;
  let motoY = 126;
  let traveled = 'M48 126';

  if (trip.step === 1 && inZone) {
    motoX = 112; motoY = 62;
    traveled = 'M48 126 L48 62 L112 62';
  } else if (trip.step === 2 || trip.step === 3) {
    motoX = 128; motoY = 62;
    traveled = 'M48 126 L48 62 L128 62';
  } else if (trip.step === 4) {
    motoX = inZone ? 270 : 218;
    motoY = inZone ? 118 : 62;
    traveled = inZone
      ? 'M48 126 L48 62 L218 62 L218 118 L270 118'
      : 'M48 126 L48 62 L218 62';
  }

  return `
    <div class="tracking-map" style="height:175px;">
      <div class="map-eta-pill">
        <span class="pulse-dot"></span>
        <span>${showDropoff ? `A ${trip.distanceToTargetM} m del cliente` : `A ${trip.distanceToTargetM} m de la tienda`}</span>
      </div>
      <svg viewBox="0 0 330 165" xmlns="http://www.w3.org/2000/svg">
        <rect width="330" height="165" fill="#E6ECF3"/>
        <rect x="60" y="18" width="56" height="34" rx="5" fill="#DCE4EE"/>
        <rect x="140" y="18" width="66" height="34" rx="5" fill="#D1FAE5"/>
        <rect x="230" y="18" width="84" height="34" rx="5" fill="#DCE4EE"/>
        <rect x="60" y="72" width="56" height="38" rx="5" fill="#DCE4EE"/>
        <rect x="140" y="72" width="66" height="38" rx="5" fill="#DCE4EE"/>
        <rect x="230" y="72" width="84" height="38" rx="5" fill="#DCE4EE"/>

        <g stroke="#CBD5E1" stroke-width="14" stroke-linecap="round" fill="none">
          <path d="M0 62 H330 M0 118 H330 M48 0 V165 M128 0 V165 M218 0 V165"/>
        </g>
        <g stroke="#FFFFFF" stroke-width="10" stroke-linecap="round" fill="none">
          <path d="M0 62 H330 M0 118 H330 M48 0 V165 M128 0 V165 M218 0 V165"/>
        </g>

        <!-- Ruta hacia tienda (siempre visible) -->
        <path d="M48 126 L48 62 L128 62" fill="none" stroke="#94A3B8" stroke-width="4" stroke-dasharray="5 5"/>
        ${
          showDropoff
            ? `<path d="M128 62 L218 62 L218 118 L286 118" fill="none" stroke="#94A3B8" stroke-width="4" stroke-dasharray="5 5"/>`
            : ''
        }
        <path d="${traveled}" fill="none" stroke="#059669" stroke-width="4.5" stroke-linejoin="round" stroke-linecap="round"/>

        <!-- Radio de 50m alrededor del punto objetivo -->
        <circle cx="${showDropoff ? 286 : 128}" cy="${showDropoff ? 118 : 62}" r="24" fill="${inZone ? 'rgba(5, 150, 105, 0.16)' : 'rgba(15, 41, 66, 0.08)'}" stroke="${inZone ? '#059669' : '#64748B'}" stroke-width="1.5" stroke-dasharray="3 3"/>

        <!-- Pin Tienda -->
        <g transform="translate(128, 62)">
          <circle r="7" fill="#0F2942" stroke="#FFFFFF" stroke-width="2"/>
          <rect x="-34" y="-23" width="68" height="14" rx="7" fill="#0F2942"/>
          <text y="-13.5" text-anchor="middle" font-size="7.5" font-weight="700" fill="#FFFFFF">Tienda</text>
        </g>

        <!-- Pin Entrega (solo visible tras validar código de salida) -->
        ${
          showDropoff
            ? `<g transform="translate(286, 118)">
                <circle r="7" fill="#10B981" stroke="#FFFFFF" stroke-width="2"/>
                <rect x="-34" y="11" width="68" height="14" rx="7" fill="#065F46"/>
                <text y="20.5" text-anchor="middle" font-size="7.5" font-weight="700" fill="#FFFFFF">Entrega</text>
              </g>`
            : ''
        }

        <!-- Motocarro -->
        <g transform="translate(${motoX}, ${motoY})">
          <circle class="moto-radar" r="15" fill="rgba(5, 150, 105, 0.35)"/>
          <circle r="10" fill="#059669" stroke="#FFFFFF" stroke-width="2.5"/>
          <path d="M-4 2 H4 V-1 L2 -4 H-3 L-4 -1 Z" fill="#FFFFFF"/>
        </g>
      </svg>
    </div>
  `;
}

function openTripCodeSheet() {
  const trip = driverState.activeTrip;
  if (!trip) return;

  if (trip.step === 2) {
    drvSheetContent.innerHTML = `
      <h3 style="font-size:17px;font-weight:800;color:#0F2942;">1. Confirmar tienda</h3>
      <p style="font-size:12.5px;color:#6B7280;margin-top:3px;">Ingresa el código de <strong>${trip.title}</strong></p>
      <div class="pin-verify-card" style="margin-top:12px;">
        <div class="pin-input-row">
          <input type="text" id="sheetStoreCode" maxlength="4" placeholder="0000" inputmode="numeric" />
          <button type="button" id="sheetVerifyStoreBtn">Validar tienda</button>
        </div>
        <p style="font-size:11px;color:#6B7280;margin-top:6px;">(Código de tienda demo: <strong>${trip.storeCode}</strong>)</p>
      </div>
    `;
    drvModalBackdrop.classList.remove('hidden');
    document.getElementById('sheetVerifyStoreBtn').addEventListener('click', () => {
      const val = document.getElementById('sheetStoreCode').value.trim();
      if (val !== trip.storeCode) {
        showDrvToast('Código de tienda incorrecto');
        return;
      }
      trip.step = 3;
      playDriverBeep('ok');
      renderRequests();
      openTripCodeSheet(); // Pasa directo al código de salida en la ventana emergente
    });
  } else if (trip.step === 3) {
    drvSheetContent.innerHTML = `
      <h3 style="font-size:17px;font-weight:800;color:#0F2942;">2. Salir con el pedido</h3>
      <p style="font-size:12.5px;color:#6B7280;margin-top:3px;">📦 ${trip.detail}</p>
      <div class="pin-verify-card" style="margin-top:12px;background:#ECFDF5;border-color:#A7F3D0;">
        <label for="sheetPickupCode">Código de salida (desbloquea dirección de entrega):</label>
        <div class="pin-input-row">
          <input type="text" id="sheetPickupCode" maxlength="4" placeholder="0000" inputmode="numeric" />
          <button type="button" id="sheetVerifyPickupBtn">Salir con pedido</button>
        </div>
        <p style="font-size:11px;color:#047857;margin-top:6px;">(Código de salida demo: <strong>${trip.pickupCode}</strong>)</p>
      </div>
    `;
    drvModalBackdrop.classList.remove('hidden');
    document.getElementById('sheetVerifyPickupBtn').addEventListener('click', () => {
      const val = document.getElementById('sheetPickupCode').value.trim();
      if (val !== trip.pickupCode) {
        showDrvToast('Código de salida incorrecto');
        return;
      }
      trip.step = 4;
      trip.distanceToTargetM = 340;
      playDriverBeep('ok');
      closeDrvModal();
      broadcastStep(trip.id, 2);
      renderRequests();
      showDrvToast('¡Ruta de entrega visible en el mapa!');
    });
  } else if (trip.step === 4) {
    drvSheetContent.innerHTML = `
      <h3 style="font-size:17px;font-weight:800;color:#0F2942;">3. Entregar pedido</h3>
      <p style="font-size:12.5px;color:#6B7280;margin-top:3px;">📍 ${trip.dropoffAddress}</p>
      <div class="pin-verify-card" style="margin-top:12px;">
        <label for="sheetFinalPin">Código de finalizado que entrega el cliente:</label>
        <div class="pin-input-row">
          <input type="text" id="sheetFinalPin" maxlength="4" placeholder="0000" inputmode="numeric" />
          <button type="button" id="sheetVerifyFinalBtn">Finalizar entrega</button>
        </div>
        <p style="font-size:11px;color:#6B7280;margin-top:6px;">(Código del cliente: <strong>${trip.deliveryCode}</strong>)</p>
      </div>
    `;
    drvModalBackdrop.classList.remove('hidden');
    document.getElementById('sheetVerifyFinalBtn').addEventListener('click', () => {
      const val = document.getElementById('sheetFinalPin').value.trim();
      if (val !== String(trip.deliveryCode)) {
        showDrvToast('Código de finalizado incorrecto');
        return;
      }
      driverState.earnings += trip.payToDriver;
      if (trip.paymentMethod.toLowerCase().includes('efectivo')) {
        const collected = getCollectedAmount(trip);
        const netOwed = Math.max(0, collected - trip.payToDriver);
        if (driverState.appOwesDriver >= netOwed) {
          driverState.appOwesDriver -= netOwed;
        } else {
          const remainder = netOwed - driverState.appOwesDriver;
          driverState.appOwesDriver = 0;
          driverState.debt += remainder;
        }
      } else {
        if (driverState.debt > 0) {
          if (trip.payToDriver >= driverState.debt) {
            driverState.appOwesDriver += trip.payToDriver - driverState.debt;
            driverState.debt = 0;
          } else {
            driverState.debt -= trip.payToDriver;
          }
        } else {
          driverState.appOwesDriver += trip.payToDriver;
        }
      }
      driverState.tripsCount += 1;
      driverState.history.unshift({
        title: `${trip.title} → ${trip.dropoffAddress.split(',')[0]}`,
        detail: `${trip.detail} • ${trip.weightKg} kg`,
        amount: trip.payToDriver
      });
      broadcastStep(trip.id, 3);
      driverState.activeTrip = null;
      playDriverBeep('ok');
      closeDrvModal();
      renderStats();
      renderRequests();
      renderHistory();
      showDrvToast(`¡Entrega finalizada! +${formatCOP(trip.payToDriver)}`);
    });
  }
}

function renderActiveTrip() {
  renderRequests();
}

function renderHistory() {
  const list = document.getElementById('historyList');
  list.innerHTML = '';
  driverState.history.forEach((h) => {
    const el = document.createElement('div');
    el.className = 'order-card';
    el.innerHTML = `
      <div class="order-header">
        <div>
          <h4>${h.title}</h4>
          <p>${h.detail}</p>
        </div>
        <strong style="color:#059669;font-size:14px;">+${formatCOP(h.amount)}</strong>
      </div>
    `;
    list.appendChild(el);
  });
}

function switchDriverTab(tab) {
  document.querySelectorAll('[data-dtab]').forEach((b) => b.classList.toggle('active', b.dataset.dtab === tab));
  document.querySelectorAll('#driverContent .tab-view').forEach((v) => v.classList.toggle('active', v.id === `dtab-${tab}`));
}

document.querySelectorAll('[data-dtab]').forEach((b) => {
  b.addEventListener('click', () => switchDriverTab(b.dataset.dtab));
});

document.getElementById('onlineToggleBtn').addEventListener('click', () => {
  driverState.online = !driverState.online;
  const btn = document.getElementById('onlineToggleBtn');
  btn.classList.toggle('online', driverState.online);
  btn.classList.toggle('offline', !driverState.online);
  document.getElementById('onlineLabel').textContent = driverState.online ? 'En línea' : 'Desconectado';
  renderRequests();
});

let pendingOtpCode = '';
let smsBannerTimer = null;
let cardUploaded = false;
let faceVerified = false;

const drvTabLoginBtn = document.getElementById('drvTabLoginBtn');
const drvTabRegBtn = document.getElementById('drvTabRegBtn');
const driverLoginForm = document.getElementById('driverLoginForm');
const driverRegisterForm = document.getElementById('driverRegisterForm');
const driverOtpForm = document.getElementById('driverOtpForm');

function enterDriverDashboard() {
  document.getElementById('smsBanner').classList.add('hidden');
  document.getElementById('drvAvatar').textContent = driverState.driver.initials;
  document.getElementById('drvHeaderName').textContent = driverState.driver.name;
  document.getElementById('drvHeaderPlate').textContent = `Motocarro ${driverState.driver.plate} • 550 kg`;
  document.getElementById('vehDriver').textContent = driverState.driver.name;
  document.getElementById('vehPlate').textContent = driverState.driver.plate;

  document.getElementById('driverAuthScreen').classList.add('hidden');
  document.getElementById('driverShell').classList.remove('hidden');
  playDriverBeep('ok');
}

if (location.search.includes('autologin=1')) {
  enterDriverDashboard();
}

drvTabLoginBtn.addEventListener('click', () => {
  drvTabLoginBtn.classList.add('active');
  drvTabRegBtn.classList.remove('active');
  driverLoginForm.classList.remove('hidden');
  driverRegisterForm.classList.add('hidden');
  driverOtpForm.classList.add('hidden');
});

drvTabRegBtn.addEventListener('click', () => {
  drvTabRegBtn.classList.add('active');
  drvTabLoginBtn.classList.remove('active');
  driverRegisterForm.classList.remove('hidden');
  driverLoginForm.classList.add('hidden');
  driverOtpForm.classList.add('hidden');
});

document.getElementById('drvQuickDemoBtn').addEventListener('click', () => {
  enterDriverDashboard();
  showDrvToast('Bienvenido Jhonatan Ruiz ✓');
});

// Foto de Tarjeta de Propiedad
document.getElementById('uploadCardBtn').addEventListener('click', () => {
  document.getElementById('regCardFile').click();
});
document.getElementById('regCardFile').addEventListener('change', (e) => {
  if (e.target.files && e.target.files[0]) {
    cardUploaded = true;
    document.getElementById('cardStatus').textContent = `✓ Tarjeta cargada: ${e.target.files[0].name}`;
    document.getElementById('cardStatus').classList.remove('hidden');
    playDriverBeep('ok');
  }
});
document.getElementById('simCardBtn').addEventListener('click', () => {
  cardUploaded = true;
  document.getElementById('cardStatus').textContent = '✓ Tarjeta de propiedad verificada';
  document.getElementById('cardStatus').classList.remove('hidden');
  playDriverBeep('ok');
  showDrvToast('Foto de tarjeta de propiedad capturada ✓');
});

// Reconocimiento Facial
document.getElementById('startFaceBtn').addEventListener('click', async () => {
  const oval = document.getElementById('faceOval');
  const icon = document.getElementById('faceIcon');
  const video = document.getElementById('faceVideo');
  const status = document.getElementById('faceStatus');
  const btn = document.getElementById('startFaceBtn');

  oval.classList.add('scanning');
  btn.textContent = 'Escaneando rostro...';
  btn.disabled = true;

  let stream = null;
  try {
    if (navigator.mediaDevices?.getUserMedia) {
      stream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: 'user' } });
      video.srcObject = stream;
      video.classList.remove('hidden');
      icon.classList.add('hidden');
    }
  } catch (_) {}

  setTimeout(() => {
    if (stream) {
      stream.getTracks().forEach((t) => t.stop());
      video.classList.add('hidden');
      icon.classList.remove('hidden');
    }
    oval.classList.remove('scanning');
    oval.classList.add('verified');
    icon.textContent = '✓';
    faceVerified = true;
    status.classList.remove('hidden');
    btn.textContent = '✓ Rostro verificado';
    btn.disabled = false;
    playDriverBeep('ok');
    showDrvToast('Reconocimiento facial exitoso ✓');
  }, 1100);
});

function sendSmsVerificationCode(phone) {
  pendingOtpCode = String(Math.floor(1000 + Math.random() * 9000));
  document.getElementById('otpPhoneTarget').textContent = phone;
  document.getElementById('smsText').textContent = `Tu código de verificación es ${pendingOtpCode}`;
  const banner = document.getElementById('smsBanner');
  banner.classList.remove('hidden');
  playDriverBeep('new');
  clearTimeout(smsBannerTimer);
  smsBannerTimer = setTimeout(() => banner.classList.add('hidden'), 8000);
}

driverLoginForm.addEventListener('submit', (e) => {
  e.preventDefault();
  const idVal = document.getElementById('drvLoginId').value.trim();
  driverState.driver.phone = idVal;
  driverLoginForm.classList.add('hidden');
  driverOtpForm.classList.remove('hidden');
  document.getElementById('drvOtpInput').value = '';
  sendSmsVerificationCode(idVal);
});

driverRegisterForm.addEventListener('submit', (e) => {
  e.preventDefault();
  if (!cardUploaded) {
    showDrvToast('Falta subir la foto de la tarjeta de propiedad');
    return;
  }
  if (!faceVerified) {
    showDrvToast('Falta completar el reconocimiento facial');
    return;
  }

  const name = document.getElementById('drvName').value.trim();
  const plate = document.getElementById('drvPlate').value.trim().toUpperCase();
  const phone = document.getElementById('drvPhone').value.trim();
  const initials = name.split(/\s+/).slice(0, 2).map((w) => w[0]?.toUpperCase() || '').join('') || 'MC';

  driverState.driver.name = name;
  driverState.driver.plate = plate;
  driverState.driver.phone = phone;
  driverState.driver.initials = initials;

  driverRegisterForm.classList.add('hidden');
  driverOtpForm.classList.remove('hidden');
  document.getElementById('drvOtpInput').value = '';
  sendSmsVerificationCode(phone);
});

document.getElementById('resendOtpBtn').addEventListener('click', () => {
  sendSmsVerificationCode(driverState.driver.phone);
  showDrvToast('Nuevo código SMS enviado');
});

document.getElementById('backToDriverFormBtn').addEventListener('click', () => {
  driverOtpForm.classList.add('hidden');
  driverLoginForm.classList.remove('hidden');
  drvTabLoginBtn.classList.add('active');
  drvTabRegBtn.classList.remove('active');
  document.getElementById('smsBanner').classList.add('hidden');
});

document.getElementById('driverOtpForm').addEventListener('submit', (e) => {
  e.preventDefault();
  const entered = document.getElementById('drvOtpInput').value.trim();
  if (entered !== pendingOtpCode) {
    showDrvToast('Código incorrecto. Revisa el SMS.');
    return;
  }

  document.getElementById('smsBanner').classList.add('hidden');
  document.getElementById('drvAvatar').textContent = driverState.driver.initials;
  document.getElementById('drvHeaderName').textContent = driverState.driver.name;
  document.getElementById('drvHeaderPlate').textContent = `Motocarro ${driverState.driver.plate} • 550 kg`;
  document.getElementById('vehDriver').textContent = driverState.driver.name;
  document.getElementById('vehPlate').textContent = driverState.driver.plate;

  document.getElementById('driverAuthScreen').classList.add('hidden');
  document.getElementById('driverShell').classList.remove('hidden');
  playDriverBeep('ok');
  showDrvToast('Identidad confirmada ✓');
});

document.getElementById('drvLogoutBtn').addEventListener('click', () => {
  document.getElementById('driverShell').classList.add('hidden');
  document.getElementById('driverOtpForm').classList.add('hidden');
  document.getElementById('driverLoginForm').classList.remove('hidden');
  document.getElementById('driverAuthScreen').classList.remove('hidden');
});

// Escuchar pedidos nuevos desde la App de Clientes en otra ventana y asignarlos directo
function handleIncomingSync(msg) {
  if (!msg || msg.type !== 'NEW_ORDER_FOR_DRIVER' || !msg.order) return;
  const exists = driverState.requests.some((r) => r.id === msg.order.id);
  if (exists) return;
  const liveOrder = { ...msg.order, isLive: true };
  driverState.requests.unshift(liveOrder);
  renderStats();
  if (driverState.online && !driverState.activeTrip && driverState.debt < TOTAL_DEBT_LIMIT) {
    const rankCfg = RANKS_CONFIG[driverState.rank];
    const isCash = liveOrder.paymentMethod.toLowerCase().includes('efectivo');
    if ((!isCash || (rankCfg.allowCash && driverState.debt < CASH_DEBT_LIMIT))) {
      assignOrderToDriver(liveOrder);
      return;
    }
  }
  renderRequests();
}

if (syncChannel) {
  syncChannel.onmessage = (e) => handleIncomingSync(e.data);
}
window.addEventListener('storage', (e) => {
  if (e.key === 'tukargo_new_order' && e.newValue) {
    try { handleIncomingSync(JSON.parse(e.newValue)); } catch (_) {}
  }
});

const drvModalBackdrop = document.getElementById('drvModalBackdrop');
const drvSheetContent = document.getElementById('drvSheetContent');

function closeDrvModal() {
  drvModalBackdrop.classList.add('hidden');
}

drvModalBackdrop.addEventListener('click', (e) => {
  if (e.target === drvModalBackdrop) closeDrvModal();
});

function buildPayPointsMapSVG() {
  return `
    <div class="tracking-map" style="height:165px;margin-top:8px;">
      <div class="map-eta-pill">
        <span class="pulse-dot"></span>
        <span>3 puntos de pago cerca en Cartago</span>
      </div>
      <svg viewBox="0 0 330 165" xmlns="http://www.w3.org/2000/svg">
        <rect width="330" height="165" fill="#E6ECF3"/>
        <rect x="60" y="18" width="56" height="34" rx="5" fill="#DCE4EE"/>
        <rect x="140" y="18" width="66" height="34" rx="5" fill="#D1FAE5"/>
        <rect x="230" y="18" width="84" height="34" rx="5" fill="#DCE4EE"/>
        <rect x="60" y="72" width="56" height="38" rx="5" fill="#DCE4EE"/>
        <rect x="140" y="72" width="66" height="38" rx="5" fill="#DCE4EE"/>
        <rect x="230" y="72" width="84" height="38" rx="5" fill="#DCE4EE"/>

        <g stroke="#CBD5E1" stroke-width="14" stroke-linecap="round" fill="none">
          <path d="M0 62 H330 M0 118 H330 M48 0 V165 M128 0 V165 M218 0 V165"/>
        </g>
        <g stroke="#FFFFFF" stroke-width="10" stroke-linecap="round" fill="none">
          <path d="M0 62 H330 M0 118 H330 M48 0 V165 M128 0 V165 M218 0 V165"/>
        </g>

        <!-- Tu ubicación -->
        <g transform="translate(48, 118)">
          <circle class="moto-radar" r="14" fill="rgba(5, 150, 105, 0.35)"/>
          <circle r="8" fill="#059669" stroke="#FFFFFF" stroke-width="2"/>
          <text y="19" text-anchor="middle" font-size="7" font-weight="800" fill="#065F46">Tú</text>
        </g>

        <!-- Efecty Centro -->
        <g transform="translate(128, 62)">
          <circle r="7" fill="#F59E0B" stroke="#FFFFFF" stroke-width="2"/>
          <rect x="-32" y="-22" width="64" height="13" rx="6.5" fill="#0F2942"/>
          <text y="-13" text-anchor="middle" font-size="7" font-weight="700" fill="#FFFFFF">Efecty (350m)</text>
        </g>

        <!-- Gane / SuperGIROS -->
        <g transform="translate(218, 62)">
          <circle r="7" fill="#2563EB" stroke="#FFFFFF" stroke-width="2"/>
          <rect x="-30" y="-22" width="60" height="13" rx="6.5" fill="#0F2942"/>
          <text y="-13" text-anchor="middle" font-size="7" font-weight="700" fill="#FFFFFF">Gane (500m)</text>
        </g>

        <!-- Corresponsal Bancolombia -->
        <g transform="translate(278, 118)">
          <circle r="7" fill="#059669" stroke="#FFFFFF" stroke-width="2"/>
          <rect x="-42" y="10" width="84" height="13" rx="6.5" fill="#0F2942"/>
          <text y="19" text-anchor="middle" font-size="7" font-weight="700" fill="#FFFFFF">Bancolombia (1.8km)</text>
        </g>
      </svg>
    </div>
  `;
}

function openDebtPaymentModal(amount, title) {
  let selectedDigital = 'Nequi';

  drvSheetContent.innerHTML = `
    <div style="display:flex;justify-content:space-between;align-items:center;">
      <div>
        <h3 style="font-size:17px;font-weight:800;color:#0F2942;">${title}</h3>
        <p style="font-size:12.5px;color:#6B7280;">Valor a abonar: <strong style="color:#059669;">${formatCOP(amount)}</strong></p>
      </div>
      <button type="button" id="closeDrvModalBtn" style="border:none;background:#F1F5F9;width:32px;height:32px;border-radius:50%;font-weight:800;cursor:pointer;">✕</button>
    </div>

    <div class="pay-modal-tabs">
      <button type="button" class="pay-modal-tab active" id="mTabDigital">Pago digital</button>
      <button type="button" class="pay-modal-tab" id="mTabPhysical">Mapa puntos físicos</button>
    </div>

    <div id="mPanelDigital">
      <p style="font-size:12px;color:#4B5563;margin-bottom:8px;font-weight:600;">Elige tu medio de pago instantáneo:</p>
      <div class="payment-options" id="drvPayOptions">
        <button type="button" class="pay-opt active" data-dpay="Nequi">📱 Nequi</button>
        <button type="button" class="pay-opt" data-dpay="Daviplata">📲 Daviplata</button>
        <button type="button" class="pay-opt" data-dpay="PSE">🏦 PSE</button>
        <button type="button" class="pay-opt" data-dpay="Bancolombia">💳 Bancolombia</button>
      </div>
      <div class="convenio-box">
        Cuenta TuKarGO: <strong>310 000 8899</strong> • Referencia: <strong>${driverState.driver.plate}</strong>
      </div>
      <button type="button" class="cta-btn" id="confirmDigitalPayBtn" style="margin-top:14px;height:48px;">
        Pagar ${formatCOP(amount)} ahora
      </button>
    </div>

    <div id="mPanelPhysical" class="hidden">
      ${buildPayPointsMapSVG()}
      <div class="pay-points-list" style="margin-top:10px;">
        <div class="pay-point-item">
          <div><strong>Efecty Centro Cartago</strong><span>Cra 4 # 11-32 • Convenio #10452</span></div>
          <span class="point-dist">350 m</span>
        </div>
        <div class="pay-point-item">
          <div><strong>Gane / SuperGIROS Cartago</strong><span>Calle 12 # 5-18 • Convenio TuKarGO</span></div>
          <span class="point-dist">500 m</span>
        </div>
        <div class="pay-point-item">
          <div><strong>Corresponsal Bancolombia</strong><span>C.C. Nuestro Cartago • Local 14</span></div>
          <span class="point-dist">1.8 km</span>
        </div>
      </div>
      <button type="button" class="cta-btn" id="confirmPhysicalPayBtn" style="margin-top:12px;height:48px;">
        Ya pagué en punto físico (${formatCOP(amount)})
      </button>
    </div>
  `;

  drvModalBackdrop.classList.remove('hidden');

  document.getElementById('closeDrvModalBtn').addEventListener('click', closeDrvModal);

  const mTabDigital = document.getElementById('mTabDigital');
  const mTabPhysical = document.getElementById('mTabPhysical');
  const mPanelDigital = document.getElementById('mPanelDigital');
  const mPanelPhysical = document.getElementById('mPanelPhysical');

  mTabDigital.addEventListener('click', () => {
    mTabDigital.classList.add('active');
    mTabPhysical.classList.remove('active');
    mPanelDigital.classList.remove('hidden');
    mPanelPhysical.classList.add('hidden');
  });

  mTabPhysical.addEventListener('click', () => {
    mTabPhysical.classList.add('active');
    mTabDigital.classList.remove('active');
    mPanelPhysical.classList.remove('hidden');
    mPanelDigital.classList.add('hidden');
  });

  drvSheetContent.querySelectorAll('#drvPayOptions .pay-opt').forEach((btn) => {
    btn.addEventListener('click', () => {
      drvSheetContent.querySelectorAll('#drvPayOptions .pay-opt').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      selectedDigital = btn.dataset.dpay;
    });
  });

  function applyPayment(methodLabel) {
    driverState.debt = Math.max(0, driverState.debt - amount);
    playDriverBeep('ok');
    closeDrvModal();
    renderStats();
    renderRequests();
    showDrvToast(`Pago de ${formatCOP(amount)} vía ${methodLabel} confirmado ✓`);
  }

  document.getElementById('confirmDigitalPayBtn').addEventListener('click', () => applyPayment(selectedDigital));
  document.getElementById('confirmPhysicalPayBtn').addEventListener('click', () => applyPayment('Punto físico'));
}

document.getElementById('payPartialDebtBtn').addEventListener('click', () => {
  if (driverState.debt === 0) {
    showDrvToast('No tienes deuda pendiente');
    return;
  }
  const amount = Math.min(30000, driverState.debt);
  openDebtPaymentModal(amount, 'Abonar a tu cuenta');
});

document.getElementById('payFullDebtBtn').addEventListener('click', () => {
  if (driverState.debt === 0) {
    showDrvToast('Tu deuda ya está en $0');
    return;
  }
  openDebtPaymentModal(driverState.debt, 'Ponerse al día');
});

function loadPendingOrdersFromStorage() {
  try {
    const pending = JSON.parse(localStorage.getItem('tukargo_pending_orders') || '[]');
    pending.reverse().forEach((ord) => {
      if (ord && ord.id && !driverState.requests.some((r) => r.id === ord.id)) {
        driverState.requests.unshift({ ...ord, isLive: true });
      }
    });
  } catch (_) {}
}

document.querySelectorAll('.rank-btn').forEach((btn) => {
  btn.addEventListener('click', () => {
    driverState.rank = btn.dataset.rank;
    playDriverBeep('ok');
    renderStats();
    renderRequests();
    const cfg = RANKS_CONFIG[driverState.rank];
    showDrvToast(`Rango ${cfg.name} (${cfg.domiCap})`);
  });
});

loadPendingOrdersFromStorage();
renderStats();
renderRequests();
renderActiveTrip();
renderHistory();
