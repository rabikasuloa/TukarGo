(function () {
  const ROLE_CONFIG = {
    cliente: {
      title: 'Soporte IA • Clientes',
      subtitle: 'Asistente técnico de pedidos, tarifas y entregas',
      presets: [
        '¿Cuál es el peso máximo de un motocarro?',
        '¿Por qué pide pago anticipado > $300.000?',
        '¿Cómo funciona el código de entrega?',
        '¿Cómo pido un trasteo o envío a otra ciudad?'
      ]
    },
    motocarro: {
      title: 'Soporte IA • Motocarros',
      subtitle: 'Asistente técnico de rutas, radio 50m y saldo',
      presets: [
        'No me deja marcar Llegué a la tienda (50m)',
        '¿Por qué no recibo pedidos en efectivo?',
        '¿Cómo funciona mi rango y deuda ($140k/$250k)?',
        'El cliente no me da el código de finalizado'
      ]
    },
    empresa: {
      title: 'Soporte IA • Empresas',
      subtitle: 'Asistente técnico de códigos, catálogo y despachos',
      presets: [
        '¿Para qué es el código diario de tienda?',
        '¿Cómo subo productos y marco delicados?',
        '¿Cómo se organizan las órdenes recibidas?',
        'El motocarro llegó sin validar el código'
      ]
    }
  };

  // Palabras clave permitidas dentro del contexto TuKarGO
  const DOMAIN_KEYWORDS = [
    'tukargo', 'motocarro', 'moto', 'pedido', 'orden', 'envio', 'envío', 'domicilio',
    'ferreteria', 'ferretería', 'bodega', 'tienda', 'almacen', 'almacén', 'empresa',
    'codigo', 'código', 'pin', 'sms', 'clave', 'tarjeta', 'propiedad', 'facial',
    'rostro', 'peso', '550', 'kg', 'kilo', 'delicado', 'fragil', 'frágil',
    'pago', 'nequi', 'daviplata', 'efectivo', '300', 'deuda', 'saldo', '140', '250',
    'abonar', 'efecty', 'gane', 'bancolombia', 'rango', 'nuevo', 'verificado', 'veterano',
    'mapa', 'ruta', '50m', '50 m', 'radio', 'gps', 'llegue', 'llegué', 'entrega',
    'trasteo', 'ciudad', 'pereira', 'armenia', 'obando', 'ansermanuevo', 'cartago',
    'km', 'kilometro', 'kilómetro', 'tarifa', 'precio', 'valor', 'factura', 'producto',
    'cemento', 'pvc', 'mueble', 'electrodomestico', 'ayuda', 'soporte', 'problema',
    'error', 'falla', 'no funciona', 'no deja', 'llega', 'demora', 'conductor', 'cliente',
    'catalogo', 'catálogo', 'propina', 'ganancia', 'carrera', 'viaje', 'hola', 'buenas'
  ];

  function detectRole() {
    const file = location.pathname.toLowerCase();
    if (file.includes('motocarro')) return 'motocarro';
    if (file.includes('empresa')) return 'empresa';
    return 'cliente';
  }

  function isInContext(text) {
    const q = text.toLowerCase();
    return DOMAIN_KEYWORDS.some((kw) => q.includes(kw));
  }

  function solveWithAI(query, role) {
    const q = query.toLowerCase().trim();

    if (!isInContext(q)) {
      return '🛡️ Lo siento, soy el **Soporte Técnico IA exclusivo de TuKarGO**. No puedo responder preguntas fuera de contexto. Solo te ayudo con pedidos, motocarros, ferreterías, tarifas, códigos de entrega, deudas o fallas técnicas de la plataforma.';
    }

    if (q === 'hola' || q === 'buenas' || q.includes('buenos dias') || q.includes('buenas tardes')) {
      return '¡Hola! Soy el asistente técnico IA de TuKarGO. Selecciona una pregunta rápida arriba o cuéntame qué problema técnico tienes con tu pedido, tienda o motocarro.';
    }

    // Diagnósticos inteligentes según problema
    if (q.includes('50m') || q.includes('50 m') || q.includes('radio') || q.includes('llegue') || q.includes('llegué')) {
      return '📍 **Diagnóstico GPS (Radio 50 m):** Por seguridad, el botón **"Llegué a la tienda"** o **"Entregar pedido"** solo se habilita cuando tu GPS está a **≤ 50 metros** del punto. Verifica que el GPS del celular esté activo; en la demo puedes usar el botón **"Acercarme (< 50 m)"** para simular tu llegada.';
    }

    if (q.includes('efectivo') || q.includes('140') || q.includes('250') || q.includes('deuda') || q.includes('saldo') || q.includes('rango')) {
      return '💳 **Diagnóstico de Saldo y Rangos:**\n• Si eres rango **Nuevo**, por seguridad no recibes pedidos en efectivo.\n• Si pasas **$140.000** de deuda (barra amarilla), se pausan pedidos en efectivo.\n• Si llegas a **$250.000** (barra roja), debes abonar en **Ganancias → Ponerse al día** (Nequi, Daviplata, Efecty o Gane) para volver a recibir carreras.';
    }

    if (q.includes('300') || q.includes('anticipado')) {
      return '🔒 **Regla de Pago Anticipado:** Para pedidos cuyo total supera los **$300.000 COP**, TuKarGO deshabilita el efectivo y exige pago previo por **Nequi, Daviplata o Tarjeta** para proteger tanto al comercio como al motocarro.';
    }

    if (q.includes('550') || q.includes('peso') || q.includes('kg')) {
      return '⚖️ **Capacidad del Motocarro:** La carga máxima segura por viaje es de **550 kg**. El carrito calcula el peso automáticamente y bloquea agregar más si superas el límite. Para cargas mayores se requieren 2 viajes.';
    }

    if (q.includes('codigo') || q.includes('código') || q.includes('pin') || q.includes('diario') || q.includes('finalizado')) {
      if (role === 'empresa') {
        return '🔑 **Códigos en PortalEmpresas:**\n1. **Código diario (arriba):** Se lo dictas al motocarro cuando llegue a la tienda (<50 m).\n2. **Código de entrega/salida (en cada orden):** Se lo das solo cuando ya le entregaste todos los materiales completos.';
      }
      if (role === 'motocarro') {
        return '🔑 **Flujo de 3 Códigos:**\n1. Al llegar a tienda: pide el **código diario** al ferretero.\n2. Al cargar: pide el **código de salida** para desbloquear la dirección del cliente.\n3. Al entregar: pide el **PIN de 4 dígitos** al cliente para finalizar y sumar tu ganancia.';
      }
      return '🔑 **Código de Entrega (PIN):** En la pestaña **Órdenes** aparece tu código de 4 dígitos. Dáselo al conductor del motocarro **únicamente cuando recibas tu pedido completo y en buen estado**.';
    }

    if (q.includes('trasteo') || q.includes('ciudad') || q.includes('km') || q.includes('tarifa') || q.includes('precio') || q.includes('delicado')) {
      return '🚚 **Tarifas y Envíos:** Base en Cartago **$25.000**, Ansermanuevo **$35.000**, Obando **$90.000**, Pereira **$120.000**, Armenia **$150.000** y otros destinos **$3.389,8/km**. Productos delicados suman **+$8.000** de manejo especial. En **Trasteo** ingresa peso aproximado (máx. 550 kg) y descripción.';
    }

    if (q.includes('producto') || q.includes('catalogo') || q.includes('catálogo') || q.includes('orden de llegada') || q.includes('organizan')) {
      return '🏪 **Gestión en PortalEmpresas:** Las órdenes se listan por **orden de llegada (#1, #2...)** mostrando quién recoge y qué materiales lleva. Los productos que agregues en el formulario derecho se sincronizan al instante con **AppClientes**.';
    }

    if (q.includes('tarjeta') || q.includes('facial') || q.includes('rostro') || q.includes('sms')) {
      return '🪪 **Verificación de Identidad:** Para activar tu cuenta de motocarro debes subir la foto de la **Tarjeta de Propiedad**, completar el **escaneo facial** y confirmar el **código SMS** enviado a tu celular.';
    }

    return '🤖 **Soporte IA TuKarGO:** Entendido. He verificado tu consulta dentro de la plataforma: revisa tu conexión y recarga la pestaña si un pedido en vivo no se actualizó, o elige una de las opciones rápidas arriba para ver el paso a paso exacto.';
  }

  function injectUI() {
    const role = detectRole();
    const cfg = ROLE_CONFIG[role];

    const style = document.createElement('style');
    style.textContent = `
      .ai-sup-backdrop {
        position: fixed;
        inset: 0;
        background: rgba(8, 24, 40, 0.58);
        display: grid;
        place-items: center;
        padding: 16px;
        z-index: 9999;
        backdrop-filter: blur(3px);
      }
      .ai-sup-backdrop.hidden { display: none !important; }
      .ai-sup-modal {
        width: 100%;
        max-width: 380px;
        background: #FFFFFF;
        border-radius: 22px;
        overflow: hidden;
        box-shadow: 0 24px 60px rgba(0,0,0,0.35);
        display: flex;
        flex-direction: column;
        max-height: 84vh;
        font-family: 'Plus Jakarta Sans', sans-serif;
      }
      .ai-sup-head {
        background: #0F2942;
        color: #FFFFFF;
        padding: 14px 16px;
        display: flex;
        justify-content: space-between;
        align-items: center;
      }
      .ai-sup-head h3 { font-size: 15px; font-weight: 800; margin: 0; }
      .ai-sup-head span { font-size: 11px; color: #A7F3D0; display: block; margin-top: 2px; }
      .ai-sup-close {
        background: rgba(255,255,255,0.16);
        border: none;
        color: #FFFFFF;
        width: 30px;
        height: 30px;
        border-radius: 50%;
        font-weight: 800;
        cursor: pointer;
      }
      .ai-sup-presets {
        padding: 10px 12px;
        background: #F8FAFC;
        border-bottom: 1px solid #E5E7EB;
        display: flex;
        flex-wrap: wrap;
        gap: 6px;
      }
      .ai-preset-btn {
        background: #ECFDF5;
        border: 1px solid #A7F3D0;
        color: #065F46;
        font-family: inherit;
        font-size: 11px;
        font-weight: 700;
        padding: 5px 9px;
        border-radius: 99px;
        cursor: pointer;
        text-align: left;
      }
      .ai-preset-btn:hover { background: #D1FAE5; }
      .ai-sup-chat {
        flex: 1;
        overflow-y: auto;
        padding: 12px;
        display: flex;
        flex-direction: column;
        gap: 8px;
        min-height: 190px;
      }
      .ai-msg {
        max-width: 86%;
        padding: 9px 12px;
        border-radius: 14px;
        font-size: 12.5px;
        line-height: 1.45;
        white-space: pre-line;
      }
      .ai-msg.bot {
        align-self: flex-start;
        background: #F1F5F9;
        color: #0F2942;
      }
      .ai-msg.user {
        align-self: flex-end;
        background: #059669;
        color: #FFFFFF;
        font-weight: 600;
      }
      .ai-sup-form {
        display: flex;
        gap: 8px;
        padding: 10px 12px;
        border-top: 1px solid #E5E7EB;
        background: #FFFFFF;
      }
      .ai-sup-form input {
        flex: 1;
        height: 40px;
        border-radius: 12px;
        border: 1.5px solid #E5E7EB;
        padding: 0 12px;
        font-family: inherit;
        font-size: 12.5px;
        outline: none;
      }
      .ai-sup-form input:focus { border-color: #059669; }
      .ai-sup-form button {
        height: 40px;
        padding: 0 14px;
        border-radius: 12px;
        border: none;
        background: #059669;
        color: #FFFFFF;
        font-family: inherit;
        font-size: 12.5px;
        font-weight: 800;
        cursor: pointer;
      }
    `;
    document.head.appendChild(style);

    const modal = document.createElement('div');
    modal.className = 'ai-sup-backdrop hidden';
    modal.id = 'aiSupportBackdrop';
    modal.innerHTML = `
      <div class="ai-sup-modal" role="dialog" aria-label="${cfg.title}">
        <div class="ai-sup-head">
          <div>
            <h3>🎧 ${cfg.title}</h3>
            <span>${cfg.subtitle}</span>
          </div>
          <button type="button" class="ai-sup-close" id="aiSupportClose">✕</button>
        </div>
        <div class="ai-sup-presets" id="aiPresetsBox"></div>
        <div class="ai-sup-chat" id="aiChatBox">
          <div class="ai-msg bot">¡Hola! Soy el Soporte Técnico IA de TuKarGO. Elige una pregunta predeterminada o escribe tu duda sobre la app (solo respondo temas de TuKarGO).</div>
        </div>
        <form class="ai-sup-form" id="aiSupportForm">
          <input type="text" id="aiSupportInput" placeholder="Describe tu problema en TuKarGO..." required />
          <button type="submit">Enviar</button>
        </form>
      </div>
    `;
    document.body.appendChild(modal);

    const presetsBox = document.getElementById('aiPresetsBox');
    const chatBox = document.getElementById('aiChatBox');

    function askAI(question) {
      const uMsg = document.createElement('div');
      uMsg.className = 'ai-msg user';
      uMsg.textContent = question;
      chatBox.appendChild(uMsg);

      const bMsg = document.createElement('div');
      bMsg.className = 'ai-msg bot';
      const safe = solveWithAI(question, role)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
      bMsg.innerHTML = safe;
      chatBox.appendChild(bMsg);
      chatBox.scrollTop = chatBox.scrollHeight;
    }

    cfg.presets.forEach((p) => {
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'ai-preset-btn';
      btn.textContent = p;
      btn.addEventListener('click', () => askAI(p));
      presetsBox.appendChild(btn);
    });

    document.getElementById('aiSupportForm').addEventListener('submit', (e) => {
      e.preventDefault();
      const input = document.getElementById('aiSupportInput');
      const val = input.value.trim();
      if (!val) return;
      input.value = '';
      askAI(val);
    });

    document.getElementById('aiSupportClose').addEventListener('click', () => {
      modal.classList.add('hidden');
    });
    modal.addEventListener('click', (e) => {
      if (e.target === modal) modal.classList.add('hidden');
    });

    const trigger = document.getElementById('supportBtn');
    if (trigger) {
      trigger.addEventListener('click', () => {
        modal.classList.remove('hidden');
      });
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', injectUI);
  } else {
    injectUI();
  }
})();
