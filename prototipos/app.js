const MAX_WEIGHT_KG = 550;
const BASE_DELIVERY_MIN = 25000;
const RATE_PER_KM_OTHER = 3389.8;
const DELICATE_SURCHARGE = 8000;
const PREPAY_THRESHOLD = 300000;

const STORES_DATA = {
  ferreteria: [
    {
      id: 'f1',
      name: 'Ferretería El Constructor',
      address: 'Cra 5 # 12-40, Centro, Cartago',
      distance: '1.2 km',
      distanceKm: 1.2,
      rating: '4.8',
      eta: '20-30 min',
      badge: 'Motocarro listo',
      items: 'Cemento, varillas, tubos PVC y herramientas',
      image: 'assets/ferreteria1.jpg',
      products: [
        {
          id: 'p1',
          name: 'Cemento Gris Argos 50 kg',
          description: 'Cemento Portland uso general para morteros, pisos, placas y mampostería.',
          coverageM2: '1.5 m² (pañete 2cm)',
          dimensions: '60 x 40 x 15 cm',
          weightKg: 50,
          specs: 'Resistencia 28 MPa • Norma NTC 121',
          price: 32500,
          image: 'assets/prod-cemento.jpg'
        },
        {
          id: 'p2',
          name: 'Tubo PVC Sanitario 1/2" x 6m',
          description: 'Tubería rígida de PVC para conducción de agua fría a presión en obra.',
          coverageM2: '6 metros lineales',
          dimensions: '600 x 2.1 cm',
          weightKg: 4,
          specs: 'Presión 250 PSI • Unión soldada',
          price: 18900,
          image: 'assets/prod-tubo-pvc.jpg'
        },
        {
          id: 'p3',
          name: 'Varilla Corrugada 3/8" x 6m',
          description: 'Acero de refuerzo corrugado para columnas, vigas y losas estructurales.',
          coverageM2: '6 metros lineales',
          dimensions: '600 x 0.95 cm',
          weightKg: 7,
          specs: 'Grado 60 • Sismo resistente NTC 2289',
          price: 24000,
          image: 'assets/prod-varilla.jpg'
        },
        {
          id: 'p4',
          name: 'Pintura Vinilo Blanco 5 Gal',
          description: 'Pintura acrílica lavable de alto cubrimiento para muros interiores y fachadas.',
          coverageM2: '45 a 55 m² (2 manos)',
          dimensions: '38 x 30 x 30 cm',
          weightKg: 24,
          delicate: true,
          specs: 'Tipo 1 • Secado rápido 1 hora',
          price: 145000,
          image: 'assets/prod-pintura.jpg'
        },
        {
          id: 'p5',
          name: 'Martillo Carpintero Stanley',
          description: 'Martillo de uña curva con cabeza de acero forjado y mango ergonómico.',
          coverageM2: 'No aplica (Herramienta)',
          dimensions: '33 x 13 x 3 cm',
          weightKg: 1,
          specs: 'Cabeza 16 oz • Mango fibra de vidrio',
          price: 29500,
          image: 'assets/prod-martillo.jpg'
        }
      ]
    },
    {
      id: 'f2',
      name: 'Depósito y Ferretería La 14',
      address: 'Calle 14 # 8-22, Cartago',
      distance: '2.8 km',
      distanceKm: 2.8,
      rating: '4.7',
      eta: '25-35 min',
      badge: 'Motocarro listo',
      items: 'Arena, ladrillo, tejas y alambre',
      image: 'assets/ferreteria2.jpg',
      products: [
        {
          id: 'p7',
          name: 'Ladrillo Farol x 50 und',
          description: 'Bloque cerámico liviano ideal para muros divisorios y fachadas.',
          coverageM2: '3.8 m² por paquete',
          dimensions: '30 x 20 x 10 cm (c/u)',
          weightKg: 110,
          specs: 'Arcilla cocida • 13 und/m²',
          price: 68000,
          image: 'assets/prod-ladrillo.jpg'
        },
        {
          id: 'p8',
          name: 'Arena de Río Lavada',
          description: 'Agregado fino limpio para mezcla de revoque, pega de ladrillo y concretos.',
          coverageM2: '1.2 m² (mortero 2cm)',
          dimensions: '65 x 42 x 18 cm',
          weightKg: 40,
          specs: 'Granulometría 0-4 mm • Libre de arcilla',
          price: 9500,
          image: 'assets/prod-arena.jpg'
        },
        {
          id: 'p9',
          name: 'Teja Zinc Ondulada 3.05m',
          description: 'Lámina metálica galvanizada resistente a la corrosión para cubiertas.',
          coverageM2: '2.15 m² útiles',
          dimensions: '305 x 80 cm',
          weightKg: 12,
          specs: 'Calibre 34 • Acero galvanizado',
          price: 42000,
          image: 'assets/prod-teja-zinc.jpg'
        }
      ]
    },
    {
      id: 'f3',
      name: 'Ferretería Cartago Centro',
      address: 'Cra 4 # 10-55, Centro, Cartago',
      distance: '3.6 km',
      distanceKm: 3.6,
      rating: '4.9',
      eta: '30-40 min',
      badge: 'Carga pesada',
      items: 'Perfiles metálicos, cemento y eléctricos',
      image: 'assets/ferreteria3.jpg',
      products: [
        {
          id: 'p11',
          name: 'Perfil Metálico C 100x50x6m',
          description: 'Correa estructural metálica para cubiertas, pérgolas y estructuras livianas.',
          coverageM2: '6 metros lineales',
          dimensions: '600 x 10 x 5 cm',
          weightKg: 28,
          specs: 'Calibre 16 (1.5 mm) • Acero A36',
          price: 89000,
          image: 'assets/prod-perfil.jpg'
        },
        {
          id: 'p12',
          name: 'Rollo Cable Eléctrico #12 (100m)',
          description: 'Conductor de cobre aislado THHN/THWN para instalaciones residenciales.',
          coverageM2: '100 metros lineales',
          dimensions: '32 x 32 x 12 cm',
          weightKg: 6,
          specs: '600V • 90°C • Certificado RETIE',
          price: 138000,
          image: 'assets/prod-cable.jpg'
        },
        {
          id: 'p13',
          name: 'Pulidora Angular 4 1/2"',
          description: 'Herramienta eléctrica de alto rendimiento para corte y desbaste de metal.',
          coverageM2: 'No aplica (Herramienta)',
          dimensions: '31 x 12 x 10 cm',
          weightKg: 3,
          delicate: true,
          specs: '850W • 11.000 RPM • 110V',
          price: 185000,
          image: 'assets/prod-pulidora.jpg'
        }
      ]
    }
  ],
  cielorrasos: [
    {
      id: 'c1',
      name: 'Bodega PVC & Cielorrasos del Valle',
      address: 'Calle 16 # 6-30, Cartago',
      distance: '1.4 km',
      distanceKm: 1.4,
      rating: '4.9',
      eta: '25-35 min',
      badge: 'Láminas 5.95m',
      items: 'Láminas PVC, tejas termoacústicas y perfilería',
      image: 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=700&q=80',
      products: [
        {
          id: 'pc1',
          name: 'Lámina Cielorraso PVC Blanco x 10 und',
          description: 'Paquete de láminas machihembradas de PVC lavables, inmunes a humedad y comején.',
          coverageM2: '14.87 m² por paquete',
          dimensions: '5.95 m x 25 cm x 7 mm',
          weightKg: 32,
          specs: 'Espesor 7 mm • Autoextinguible',
          price: 215000,
          image: 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pc2',
          name: 'Teja Termoacústica PVC 3.60m',
          description: 'Teja tricapa en UPVC que reduce el calor y el ruido de la lluvia hasta un 40%.',
          coverageM2: '3.60 m² por lámina',
          dimensions: '360 x 105 cm',
          weightKg: 14,
          specs: 'Espesor 2.5 mm • Protección UV',
          price: 78000,
          image: 'https://images.unsplash.com/photo-1513467535987-fd81bc7d62f8?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pc3',
          name: 'Perfil Omega Galvanizado x 10 und',
          description: 'Estructura metálica liviana para instalación de cielorrasos en PVC y drywall.',
          coverageM2: '15 m² aprox. de soporte',
          dimensions: '244 x 6.5 x 2.2 cm',
          weightKg: 12,
          specs: 'Calibre 26 • Acero galvanizado',
          price: 64000,
          image: 'https://images.unsplash.com/photo-1504328345606-18bbc8c9d7d1?auto=format&fit=crop&w=500&q=80'
        }
      ]
    },
    {
      id: 'c2',
      name: 'Tejas y Láminas Cartago',
      address: 'Av. Santa Ana # 11-18, Cartago',
      distance: '2.9 km',
      distanceKm: 2.9,
      rating: '4.8',
      eta: '30-40 min',
      badge: 'Motocarro largo',
      items: 'Teja española PVC, drywall y aislamiento',
      image: 'https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=700&q=80',
      products: [
        {
          id: 'pc5',
          name: 'Teja Colonial PVC Terracota 3.0m',
          description: 'Teja tipo española en PVC liviano, estética clásica sin filtraciones.',
          coverageM2: '2.85 m² útiles',
          dimensions: '300 x 105 cm',
          weightKg: 13,
          specs: 'Espesor 2.5 mm • Alta durabilidad',
          price: 92000,
          image: 'https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pc6',
          name: 'Panel Drywall Estándar 1.22x2.44m',
          description: 'Placa de yeso laminado para muros divisorios y cielorrasos lisos.',
          coverageM2: '2.98 m² por lámina',
          dimensions: '244 x 122 x 1.27 cm',
          weightKg: 22,
          specs: 'Espesor 1/2" (12.7 mm) • Borde rebajado',
          price: 44000,
          image: 'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=500&q=80'
        }
      ]
    },
    {
      id: 'c3',
      name: 'Distribuidora CieloFácil PVC',
      address: 'Cra 7 # 18-45, Zaragoza, Cartago',
      distance: '4.1 km',
      distanceKm: 4.1,
      rating: '4.7',
      eta: '35-45 min',
      badge: 'Mayorista PVC',
      items: 'Cielorraso PVC madera, cornisas y teja traslúcida',
      image: 'https://images.unsplash.com/photo-1600566753376-12c8ab7fb75b?auto=format&fit=crop&w=700&q=80',
      products: [
        {
          id: 'pc7',
          name: 'Lámina PVC Tipo Madera x 10 und',
          description: 'Acabado decorativo tipo roble para salas, locales y aleros.',
          coverageM2: '14.87 m² por paquete',
          dimensions: '5.95 m x 25 cm x 7 mm',
          weightKg: 33,
          specs: 'Laminado brillante • Fácil limpieza',
          price: 255000,
          image: 'https://images.unsplash.com/photo-1600566753376-12c8ab7fb75b?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pc8',
          name: 'Teja Traslúcida Policarbonato 3.60m',
          description: 'Teja transparente con filtro UV para iluminación natural en patios.',
          coverageM2: '3.20 m² útiles',
          dimensions: '360 x 100 cm',
          weightKg: 6,
          delicate: true,
          specs: 'Transmisión luz 85% • Antigranizo',
          price: 86000,
          image: 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?auto=format&fit=crop&w=500&q=80'
        }
      ]
    }
  ],
  electrodomesticos: [
    {
      id: 'e1',
      name: 'Alkomprar Cartago',
      address: 'Cra 4 # 11-60, Centro, Cartago',
      distance: '1.1 km',
      distanceKm: 1.1,
      rating: '4.9',
      eta: '25-35 min',
      badge: 'Entrega segura',
      items: 'Neveras, lavadoras, televisores y estufas',
      image: 'https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=700&q=80',
      products: [
        {
          id: 'pe1',
          name: 'Nevera No Frost 360L Inox',
          description: 'Refrigerador con compresor Inverter, dispensador de agua y bandeja templada.',
          coverageM2: 'Espacio piso: 0.48 m²',
          dimensions: '176 x 67 x 71 cm',
          weightKg: 68,
          delicate: true,
          specs: '360 Litros • Eficiencia A • 110V',
          price: 1890000,
          image: 'https://images.unsplash.com/photo-1571175443880-49e1d25b2bc5?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pe2',
          name: 'Lavadora Carga Superior 18 kg',
          description: 'Lavadora automática digital con 10 programas y lavado rápido.',
          coverageM2: 'Espacio piso: 0.42 m²',
          dimensions: '104 x 63 x 66 cm',
          weightKg: 52,
          delicate: true,
          specs: 'Capacidad 18 kg (39 lb) • Tina Inox',
          price: 1450000,
          image: 'https://images.unsplash.com/photo-1626806787461-102c1bfaaea1?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pe3',
          name: 'Smart TV 65" 4K UHD',
          description: 'Televisor LED 4K con sistema operativo Smart, HDR10 y WiFi integrado.',
          coverageM2: 'Pared requerida: 1.2 m²',
          dimensions: '145 x 84 x 8 cm',
          weightKg: 24,
          delicate: true,
          specs: '65 pulgadas • 3 HDMI • 2 USB',
          price: 2190000,
          image: 'https://images.unsplash.com/photo-1593359677879-a4bb92f829d1?auto=format&fit=crop&w=500&q=80'
        }
      ]
    },
    {
      id: 'e2',
      name: 'ElectroHogar del Norte',
      address: 'Calle 10 # 7-15, Cartago',
      distance: '2.2 km',
      distanceKm: 2.2,
      rating: '4.8',
      eta: '30-40 min',
      badge: 'Motocarro carpa',
      items: 'Aires acondicionados, estufas y sonido',
      image: 'https://images.unsplash.com/photo-1584568694244-14fbdf83bd30?auto=format&fit=crop&w=700&q=80',
      products: [
        {
          id: 'pe4',
          name: 'Estufa de Piso 4 Puestos + Horno',
          description: 'Estufa a gas natural con encendido eléctrico y gratinador.',
          coverageM2: 'Espacio piso: 0.36 m²',
          dimensions: '92 x 60 x 60 cm',
          weightKg: 42,
          specs: 'Gas Natural • Horno 65L • Acero Inox',
          price: 940000,
          image: 'https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pe5',
          name: 'Aire Acondicionado Inverter 12.000 BTU',
          description: 'Minisplit silencioso de bajo consumo para habitaciones medianas.',
          coverageM2: 'Climatiza 16 a 22 m²',
          dimensions: '80 x 29 x 20 cm',
          weightKg: 36,
          specs: '12.000 BTU • Gas R410A • 220V',
          price: 1620000,
          image: 'https://images.unsplash.com/photo-1631545806609-4b113677c5f1?auto=format&fit=crop&w=500&q=80'
        }
      ]
    },
    {
      id: 'e3',
      name: 'Alkosto / Ktronix Express Cartago',
      address: 'Centro Comercial Nuestro Cartago',
      distance: '3.8 km',
      distanceKm: 3.8,
      rating: '4.9',
      eta: '35-45 min',
      badge: 'Carga protegida',
      items: 'Nevecones, congeladores y cabinas de audio',
      image: 'https://images.unsplash.com/photo-1545454675-3531b543be5d?auto=format&fit=crop&w=700&q=80',
      products: [
        {
          id: 'pe6',
          name: 'Cabina de Sonido Profesional 15"',
          description: 'Bafle activo Bluetooth con trípode, micrófono y batería recargable.',
          coverageM2: 'Cobertura sonora: 80 m²',
          dimensions: '70 x 44 x 38 cm',
          weightKg: 19,
          specs: '450W RMS • Bluetooth • USB/SD',
          price: 780000,
          image: 'https://images.unsplash.com/photo-1545454675-3531b543be5d?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pe7',
          name: 'Congelador Horizontal 290L',
          description: 'Congelador dual para comercio o hogar con canastilla removible.',
          coverageM2: 'Espacio piso: 0.72 m²',
          dimensions: '85 x 112 x 64 cm',
          weightKg: 54,
          specs: '290 Litros • Función Dual • 110V',
          price: 1390000,
          image: 'https://images.unsplash.com/photo-1584568694244-14fbdf83bd30?auto=format&fit=crop&w=500&q=80'
        }
      ]
    }
  ],
  muebleria: [
    {
      id: 'm1',
      name: 'Muebles del Valle',
      address: 'Av. Bolívar # 15-10, Cartago',
      distance: '1.6 km',
      distanceKm: 1.6,
      rating: '4.9',
      eta: '35-45 min',
      badge: 'Carga voluminosa',
      items: 'Salas, comedores y colchones',
      image: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=700&q=80',
      products: [
        {
          id: 'pm1',
          name: 'Sofá 3 Puestos Tela Gris',
          description: 'Sofá moderno tapizado en tela antifluido con estructura en madera sajo.',
          coverageM2: 'Espacio sala: 1.9 m²',
          dimensions: '210 x 88 x 82 cm',
          weightKg: 65,
          specs: 'Espuma D26 • Patas madera roble',
          price: 980000,
          image: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pm2',
          name: 'Mesa de Centro Roble',
          description: 'Mesa auxiliar rectangular en madera maciza con repisa inferior.',
          coverageM2: 'Espacio piso: 0.7 m²',
          dimensions: '110 x 60 x 45 cm',
          weightKg: 22,
          specs: 'Madera Roble • Acabado mate',
          price: 240000,
          image: 'https://images.unsplash.com/photo-1533090481720-856c6e3c1fdc?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pm3',
          name: 'Colchón Semidoble Ortopédico',
          description: 'Colchón firme con resortes Bonnell y acolchado pillow top.',
          coverageM2: 'Área: 2.28 m² (120x190)',
          dimensions: '190 x 120 x 26 cm',
          weightKg: 30,
          specs: 'Firmeza Media-Alta • Garantía 5 años',
          price: 520000,
          image: 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=500&q=80'
        }
      ]
    },
    {
      id: 'm2',
      name: 'Carpintería y Hogar Zaragoza',
      address: 'Cra 4 # 22-18, Zaragoza, Cartago',
      distance: '2.4 km',
      distanceKm: 2.4,
      rating: '4.7',
      eta: '40-50 min',
      badge: 'Motocarro carpa',
      items: 'Camas, clósets y escritorios',
      image: 'https://images.unsplash.com/photo-1538688525198-9b88f6f53126?auto=format&fit=crop&w=700&q=80',
      products: [
        {
          id: 'pm4',
          name: 'Escritorio Home Office 120cm',
          description: 'Escritorio amplio con estructura metálica y superficie melamínica.',
          coverageM2: 'Espacio piso: 0.72 m²',
          dimensions: '120 x 60 x 75 cm',
          weightKg: 28,
          specs: 'Soporta 60 kg • Fácil armado',
          price: 310000,
          image: 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pm5',
          name: 'Base Cama Doble Madera',
          description: 'Base cama dividida tapizada en lino gris con patas antideslizantes.',
          coverageM2: 'Área: 2.66 m² (140x190)',
          dimensions: '190 x 140 x 32 cm',
          weightKg: 45,
          specs: 'Madera pino inmunizada • 2 cuerpos',
          price: 360000,
          image: 'https://images.unsplash.com/photo-1540518614846-7ede433c4574?auto=format&fit=crop&w=500&q=80'
        }
      ]
    },
    {
      id: 'm3',
      name: 'Diseños & Salas El Parque',
      address: 'Calle 11 # 5-40, Cartago',
      distance: '3.2 km',
      distanceKm: 3.2,
      rating: '4.8',
      eta: '35-45 min',
      badge: 'Muebles hogar',
      items: 'Comedores 4 puestos y poltronas',
      image: 'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=700&q=80',
      products: [
        {
          id: 'pm6',
          name: 'Comedor 4 Puestos Madera & Vidrio',
          description: 'Juego de comedor con 4 sillas acolchadas y cubierta en vidrio templado.',
          coverageM2: 'Espacio comedor: 2.4 m²',
          dimensions: '120 x 80 x 76 cm',
          weightKg: 58,
          delicate: true,
          specs: 'Vidrio 10 mm • 4 sillas tapizadas',
          price: 1150000,
          image: 'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=500&q=80'
        },
        {
          id: 'pm7',
          name: 'Poltrona Decorativa Terciopelo',
          description: 'Silla individual ergonómica ideal para sala o habitación principal.',
          coverageM2: 'Espacio piso: 0.64 m²',
          dimensions: '80 x 78 x 82 cm',
          weightKg: 18,
          specs: 'Tela terciopelo • Patas doradas',
          price: 490000,
          image: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=500&q=80'
        }
      ]
    }
  ]
};

const TRACKING_STEPS = [
  { label: 'Orden confirmada por tienda', eta: 'Asignando...' },
  { label: 'Motocarro recogiendo tu pedido', eta: 'Recogiendo (3 min)' },
  { label: 'En camino hacia tu dirección', eta: 'Llega en 7 min' },
  { label: 'Pedido entregado', eta: 'Completado' }
];

const MOTOCARRO_POSITIONS = [
  { x: 48, y: 126 },
  { x: 128, y: 62 },
  { x: 218, y: 62 },
  { x: 286, y: 118 }
];

const ROUTE_PATHS_BY_STEP = [
  'M48 126',
  'M48 126 L48 62 L128 62',
  'M48 126 L48 62 L218 62',
  'M48 126 L48 62 L218 62 L218 118 L286 118'
];

const state = {
  user: {
    name: 'Don Carlos',
    phone: '312 456 7890',
    email: 'carlos@tukargo.co',
    city: 'Cartago'
  },
  userAddress: 'Calle 10 # 4-15, Barrio El Ciprés, Cartago',
  category: 'ferreteria',
  paymentMethod: 'Efectivo contraentrega',
  tipAmount: 0,
  tripMode: 'local',
  cityBaseFee: 25000,
  otherKm: 0,
  intercityName: 'Cartago',
  orders: [
    {
      id: 'ord-1',
      title: 'Ferretería El Constructor',
      detail: '3x Cemento Gris Argos 50 kg, 2x Tubo PVC 1/2" • Efectivo',
      pickupLabel: 'El Constructor',
      pickupAddress: 'Cra 5 # 12-40, Centro, Cartago',
      dropoffLabel: 'Barrio El Ciprés',
      dropoffAddress: 'Calle 10 # 4-15, Barrio El Ciprés, Cartago',
      step: 1,
      deliveryCode: '4829',
      driver: {
        name: 'Jhonatan Ruiz',
        initials: 'JR',
        plate: 'Motocarro MTC-482 • 4.9 ★'
      }
    }
  ]
};

let activeStore = null;
let cartQuantities = {};

const locValue = document.getElementById('locValue');
const profileAddressLabel = document.getElementById('profileAddressLabel');
const catChips = document.querySelectorAll('.cat-chip');
const storesView = document.getElementById('storesView');
const trasteoView = document.getElementById('trasteoView');
const storesList = document.getElementById('storesList');
const sectionTitle = document.getElementById('sectionTitle');
const sectionCount = document.getElementById('sectionCount');
const trasteoForm = document.getElementById('trasteoForm');
const navItems = document.querySelectorAll('.nav-item');
const tabViews = document.querySelectorAll('.tab-view');
const searchInput = document.getElementById('searchInput');
const searchResults = document.getElementById('searchResults');
const ordersList = document.getElementById('ordersList');
const ordersBadge = document.getElementById('ordersBadge');
const modalBackdrop = document.getElementById('modalBackdrop');
const sheetContent = document.getElementById('sheetContent');
const imageLightbox = document.getElementById('imageLightbox');

function formatCOP(value) {
  return '$' + Math.round(value).toLocaleString('es-CO');
}

function syncAddressLabels() {
  const short = state.userAddress.split(',').slice(0, 2).join(', ');
  locValue.textContent = `${short} ▾`;
  if (profileAddressLabel) profileAddressLabel.textContent = state.userAddress;

  const initials = state.user.name
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map((w) => w[0]?.toUpperCase() || '')
    .join('');

  document.getElementById('profileAvatar').textContent = initials || 'TK';
  document.getElementById('profileName').textContent = state.user.name;
  document.getElementById('profileCity').textContent = `${state.user.city}, Colombia`;
  document.getElementById('profilePhoneLabel').textContent = state.user.phone;
  document.getElementById('profileEmailLabel').textContent = state.user.email;
}

function calculateDeliveryFee(distanceKm, totalWeight) {
  let base = state.cityBaseFee;
  let distExtra = 0;

  if (state.tripMode === 'local') {
    distExtra = distanceKm > 1.5 ? Math.round((distanceKm - 1.5) * RATE_PER_KM_OTHER) : 0;
  } else if (state.tripMode === 'km') {
    base = BASE_DELIVERY_MIN + Math.round(Math.max(0, state.otherKm) * RATE_PER_KM_OTHER);
  }

  let weightExtra = 0;
  if (totalWeight > 400) weightExtra = 22000;
  else if (totalWeight > 250) weightExtra = 15000;
  else if (totalWeight > 100) weightExtra = 8000;

  return base + distExtra + weightExtra;
}

function createStoreCard(store) {
  const card = document.createElement('article');
  card.className = 'store-card';
  card.innerHTML = `
    <div class="store-cover">
      <img src="${store.image}" alt="${store.name}" loading="lazy" />
      <span class="store-badge">${store.badge}</span>
    </div>
    <div class="store-body">
      <div class="store-top">
        <h3 class="store-name">${store.name}</h3>
        <span class="rating-pill">
          <svg width="13" height="13" viewBox="0 0 24 24"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
          ${store.rating}
        </span>
      </div>
      <div class="store-meta">
        <span>${store.distance}</span>
        <span>•</span>
        <span class="store-eta">Motocarro: ${store.eta}</span>
      </div>
    </div>
  `;
  card.addEventListener('click', () => openStoreDetail(store));
  return card;
}

function renderCategory() {
  if (state.category === 'trasteo') {
    storesView.classList.add('hidden');
    trasteoView.classList.remove('hidden');
    return;
  }

  trasteoView.classList.add('hidden');
  storesView.classList.remove('hidden');

  const items = STORES_DATA[state.category];
  const titles = {
    ferreteria: 'Ferreterías cerca de ti',
    cielorrasos: 'Bodegas de Cielorraso en PVC',
    electrodomesticos: 'Almacenes y Electrodomésticos',
    muebleria: 'Mueblerías disponibles'
  };
  sectionTitle.textContent = titles[state.category] || 'Comercios disponibles';
  sectionCount.textContent = `${items.length} disponibles`;

  storesList.innerHTML = '';
  items.forEach((store) => storesList.appendChild(createStoreCard(store)));
}

function openSheet(html) {
  sheetContent.innerHTML = html;
  modalBackdrop.classList.remove('hidden');
}

function closeSheet() {
  modalBackdrop.classList.add('hidden');
}

function openLightbox(prod) {
  document.getElementById('lightboxImg').src = prod.image;
  document.getElementById('lightboxTitle').textContent = prod.name;
  document.getElementById('lightboxDesc').textContent = prod.description;
  document.getElementById('lightboxSpecs').innerHTML = `
    <div class="spec-box"><span>Cobertura / Área</span><strong>${prod.coverageM2}</strong></div>
    <div class="spec-box"><span>Peso</span><strong>${prod.weightKg} kg</strong></div>
    <div class="spec-box"><span>Medidas</span><strong>${prod.dimensions}</strong></div>
    <div class="spec-box"><span>Ficha técnica</span><strong>${prod.specs}</strong></div>
  `;
  imageLightbox.classList.remove('hidden');
}

function calculateDriverBonus(distanceKm, totalWeight) {
  if (state.tripMode !== 'local') return 12000;
  if (totalWeight > 150 || distanceKm > 2.5) return 5000;
  return 2000;
}

function getCartTotals() {
  if (!activeStore) return { totalQty: 0, subtotal: 0, totalWeight: 0, hasDelicate: false };
  let totalQty = 0;
  let subtotal = 0;
  let totalWeight = 0;
  let hasDelicate = false;

  activeStore.products.forEach((p) => {
    const q = cartQuantities[p.id] || 0;
    totalQty += q;
    subtotal += q * p.price;
    totalWeight += q * p.weightKg;
    if (q > 0 && p.delicate) hasDelicate = true;
  });

  return { totalQty, subtotal, totalWeight: Math.round(totalWeight * 10) / 10, hasDelicate };
}

function updateCartBarAndWeight() {
  const { totalQty, subtotal, totalWeight } = getCartTotals();
  const cartBar = document.getElementById('cartBar');
  const pct = Math.min(100, (totalWeight / MAX_WEIGHT_KG) * 100);
  const fill = document.getElementById('weightBarFill');

  document.getElementById('weightMeterLabel').textContent = `${totalWeight} / ${MAX_WEIGHT_KG} kg`;
  fill.style.width = `${pct}%`;
  fill.classList.toggle('full', totalWeight >= MAX_WEIGHT_KG);

  cartBar.classList.toggle('hidden', totalQty === 0);
  document.getElementById('cartItemsLabel').textContent = `${totalQty} ${totalQty === 1 ? 'producto' : 'productos'} • ${totalWeight} kg`;
  document.getElementById('cartTotalLabel').textContent = formatCOP(subtotal);
}

function renderProductsList() {
  const productsList = document.getElementById('productsList');
  document.getElementById('productsCount').textContent = `${activeStore.products.length} productos`;
  productsList.innerHTML = '';

  activeStore.products.forEach((prod) => {
    const qty = cartQuantities[prod.id] || 0;
    const row = document.createElement('div');
    row.className = 'product-card';
    row.innerHTML = `
      <img class="product-thumb" src="${prod.image}" alt="${prod.name}" />
      <div class="product-info">
        <h4>${prod.name}</h4>
        <div class="product-specs-mini">${prod.weightKg} kg • ${prod.dimensions}</div>
        <div class="product-specs-mini">Cubre: ${prod.coverageM2}</div>
        ${prod.delicate ? `<span class="delicate-tag">Delicado (+$8.000 envío)</span>` : ''}
        <div class="product-price">${formatCOP(prod.price)}</div>
        <button class="ficha-link" type="button">Ver descripción y ficha técnica</button>
      </div>
      <div class="qty-control ${qty > 0 ? 'has-items' : ''}">
        <button class="qty-btn minus" type="button" aria-label="Quitar ${prod.name}">-</button>
        <span class="qty-value">${qty}</span>
        <button class="qty-btn plus" type="button" aria-label="Agregar ${prod.name}">+</button>
      </div>
    `;

    row.querySelector('.product-thumb').addEventListener('click', () => openLightbox(prod));
    row.querySelector('.ficha-link').addEventListener('click', () => openLightbox(prod));

    row.querySelector('.minus').addEventListener('click', () => {
      if ((cartQuantities[prod.id] || 0) > 0) {
        cartQuantities[prod.id] -= 1;
        renderProductsList();
        updateCartBarAndWeight();
      }
    });

    row.querySelector('.plus').addEventListener('click', () => {
      const { totalWeight } = getCartTotals();
      if (totalWeight + prod.weightKg > MAX_WEIGHT_KG) {
        openSheet(`
          <div style="text-align:center;padding:8px 0;">
            <h3 style="font-size:17px;font-weight:800;color:#DC2626;">Límite de capacidad (550 kg)</h3>
            <p style="font-size:13px;color:#6B7280;margin-top:6px;">
              Con este producto superarías el máximo permitido de <strong>550 kg</strong> para un motocarro (llevas ${totalWeight} kg).
            </p>
            <button class="cta-btn" id="closeLimitBtn" style="margin-top:14px;">Entendido</button>
          </div>
        `);
        document.getElementById('closeLimitBtn').addEventListener('click', closeSheet);
        return;
      }
      cartQuantities[prod.id] = (cartQuantities[prod.id] || 0) + 1;
      renderProductsList();
      updateCartBarAndWeight();
    });

    productsList.appendChild(row);
  });
}

function openStoreDetail(store) {
  activeStore = store;
  cartQuantities = {};

  document.getElementById('storeDetailHeader').innerHTML = `
    <div class="detail-hero">
      <img src="${store.image}" alt="${store.name}" />
      <h2>${store.name}</h2>
      <p>${store.address} • ${store.distance} • ${store.rating} ★</p>
    </div>
  `;

  renderProductsList();
  updateCartBarAndWeight();

  tabViews.forEach((view) => view.classList.toggle('active', view.id === 'tab-store-detail'));
  document.getElementById('appContent').scrollTop = 0;
}

function refreshInvoiceTotals() {
  if (!activeStore) return;
  const { subtotal, totalWeight, hasDelicate } = getCartTotals();
  const deliveryFee = calculateDeliveryFee(activeStore.distanceKm, totalWeight);
  const driverBonus = calculateDriverBonus(activeStore.distanceKm, totalWeight);
  const delicateFee = hasDelicate ? DELICATE_SURCHARGE : 0;
  const total = subtotal + deliveryFee + driverBonus + delicateFee + state.tipAmount;

  document.getElementById('invoiceWeight').textContent = `${totalWeight} kg`;
  document.getElementById('invoiceSubtotal').textContent = formatCOP(subtotal);
  document.getElementById('invoiceDelivery').textContent = formatCOP(deliveryFee);
  document.getElementById('invoiceDriverBonus').textContent = formatCOP(driverBonus);
  document.getElementById('delicateRow').classList.toggle('hidden', !hasDelicate);
  document.getElementById('invoiceDelicate').textContent = formatCOP(delicateFee);
  document.getElementById('invoiceTip').textContent = formatCOP(state.tipAmount);
  document.getElementById('invoiceTotal').textContent = formatCOP(total);

  const requiresPrepay = total > PREPAY_THRESHOLD;
  document.getElementById('prepayNotice').classList.toggle('hidden', !requiresPrepay);
  const cashBtn = document.querySelector('#paymentOptions .pay-opt[data-pay="Efectivo contraentrega"]');
  if (cashBtn) {
    cashBtn.classList.toggle('disabled', requiresPrepay);
    cashBtn.disabled = requiresPrepay;
    if (requiresPrepay && state.paymentMethod === 'Efectivo contraentrega') {
      const nequiBtn = document.querySelector('#paymentOptions .pay-opt[data-pay="Nequi"]');
      document.querySelectorAll('#paymentOptions .pay-opt').forEach((b) => b.classList.remove('active'));
      if (nequiBtn) nequiBtn.classList.add('active');
      state.paymentMethod = 'Nequi';
    }
  }
  document.querySelector('#confirmOrderBtn span').textContent = requiresPrepay
    ? 'Pagar anticipado y enlazar Motocarro'
    : 'Confirmar y enlazar Motocarro';
}

function openCartView() {
  if (!activeStore) return;

  document.getElementById('checkoutPickupAddr').textContent = `${activeStore.name} — ${activeStore.address}`;
  document.getElementById('checkoutDropoffAddr').textContent = state.userAddress;
  document.getElementById('checkoutAddrInput').value = state.userAddress;
  document.getElementById('checkoutAddrInput').classList.add('hidden');

  const invoiceItems = document.getElementById('invoiceItems');
  invoiceItems.innerHTML = '';
  activeStore.products.forEach((p) => {
    const q = cartQuantities[p.id] || 0;
    if (q > 0) {
      const div = document.createElement('div');
      div.className = 'invoice-row';
      div.innerHTML = `<span>${q}x ${p.name}</span><strong>${formatCOP(q * p.price)}</strong>`;
      invoiceItems.appendChild(div);
    }
  });

  refreshInvoiceTotals();

  document.getElementById('cartBar').classList.add('hidden');
  tabViews.forEach((view) => view.classList.toggle('active', view.id === 'tab-cart'));
  document.getElementById('appContent').scrollTop = 0;
}

function generateDeliveryCode() {
  return String(Math.floor(1000 + Math.random() * 9000));
}

function buildTrackingMapSVG(order) {
  const pos = MOTOCARRO_POSITIONS[order.step] || MOTOCARRO_POSITIONS[0];
  const traveledPath = ROUTE_PATHS_BY_STEP[order.step] || ROUTE_PATHS_BY_STEP[0];
  const stepInfo = TRACKING_STEPS[order.step];
  return `
    <div class="tracking-map">
      <div class="map-eta-pill">
        <span class="pulse-dot"></span>
        <span>${stepInfo.eta}</span>
      </div>
      <svg viewBox="0 0 330 165" xmlns="http://www.w3.org/2000/svg">
        <!-- Base urbana y manzanas -->
        <rect width="330" height="165" fill="#E6ECF3"/>
        <rect x="60" y="18" width="56" height="34" rx="5" fill="#DCE4EE"/>
        <rect x="140" y="18" width="66" height="34" rx="5" fill="#D1FAE5"/>
        <rect x="230" y="18" width="84" height="34" rx="5" fill="#DCE4EE"/>
        <rect x="60" y="72" width="56" height="38" rx="5" fill="#DCE4EE"/>
        <rect x="140" y="72" width="66" height="38" rx="5" fill="#DCE4EE"/>
        <rect x="230" y="72" width="84" height="38" rx="5" fill="#DCE4EE"/>
        <rect x="60" y="130" width="56" height="28" rx="5" fill="#DCE4EE"/>
        <rect x="140" y="130" width="66" height="28" rx="5" fill="#D1FAE5"/>

        <!-- Calles y carreras (borde + calzada blanca) -->
        <g stroke="#CBD5E1" stroke-width="14" stroke-linecap="round" fill="none">
          <path d="M0 62 H330 M0 118 H330 M48 0 V165 M128 0 V165 M218 0 V165"/>
        </g>
        <g stroke="#FFFFFF" stroke-width="10" stroke-linecap="round" fill="none">
          <path d="M0 62 H330 M0 118 H330 M48 0 V165 M128 0 V165 M218 0 V165"/>
        </g>

        <!-- Nombres de calles de Cartago -->
        <text x="86" y="65" font-size="6.5" font-weight="700" fill="#64748B">Cll 10</text>
        <text x="168" y="121" font-size="6.5" font-weight="700" fill="#64748B">Cll 14</text>
        <text x="131" y="152" font-size="6.5" font-weight="700" fill="#64748B">Cra 5</text>
        <text x="221" y="152" font-size="6.5" font-weight="700" fill="#64748B">Cra 8</text>

        <!-- Ruta completa por las calles (pendiente) -->
        <path d="M48 126 L48 62 L218 62 L218 118 L286 118" fill="none" stroke="#94A3B8" stroke-width="4" stroke-dasharray="5 5" stroke-linejoin="round" stroke-linecap="round"/>

        <!-- Ruta ya recorrida por el motocarro -->
        <path d="${traveledPath}" fill="none" stroke="#059669" stroke-width="4.5" stroke-linejoin="round" stroke-linecap="round"/>

        <!-- Pin Tienda / Recogida -->
        <g transform="translate(128, 62)">
          <circle r="7" fill="#0F2942" stroke="#FFFFFF" stroke-width="2"/>
          <rect x="-34" y="-23" width="68" height="14" rx="7" fill="#0F2942"/>
          <text y="-13.5" text-anchor="middle" font-size="7.5" font-weight="700" fill="#FFFFFF">${order.pickupLabel}</text>
        </g>

        <!-- Pin Destino / Entrega -->
        <g transform="translate(286, 118)">
          <circle r="7" fill="#10B981" stroke="#FFFFFF" stroke-width="2"/>
          <rect x="-36" y="11" width="72" height="14" rx="7" fill="#065F46"/>
          <text y="20.5" text-anchor="middle" font-size="7.5" font-weight="700" fill="#FFFFFF">${order.dropoffLabel}</text>
        </g>

        <!-- Motocarro en vivo con radar -->
        <g transform="translate(${pos.x}, ${pos.y})">
          <circle class="moto-radar" r="16" fill="rgba(5, 150, 105, 0.35)"/>
          <circle r="11" fill="#059669" stroke="#FFFFFF" stroke-width="2.5"/>
          <path d="M-4 2 H4 V-1 L2 -4 H-3 L-4 -1 Z" fill="#FFFFFF"/>
        </g>
      </svg>
    </div>
  `;
}

function renderOrders() {
  ordersList.innerHTML = '';
  state.orders.forEach((order) => {
    const isDelivered = order.step === TRACKING_STEPS.length - 1;
    const el = document.createElement('div');
    el.className = 'order-card';

    const stepsHtml = TRACKING_STEPS.map((s, idx) => {
      const cls =
        idx < order.step || isDelivered ? 'done' : idx === order.step ? 'current' : '';
      const icon = idx < order.step || isDelivered ? '✓' : idx + 1;
      return `
        <div class="track-step ${cls}">
          <span class="track-dot">${icon}</span>
          <span>${s.label}</span>
        </div>
      `;
    }).join('');

    el.innerHTML = `
      <div class="order-header">
        <div>
          <h4>${order.title}</h4>
          <p>${order.detail}</p>
        </div>
        <span class="order-status ${isDelivered ? 'delivered' : ''}">${isDelivered ? 'Entregado' : 'En curso'}</span>
      </div>

      <div style="margin-top:8px;font-size:11.5px;color:#4B5563;line-height:1.4;">
        <div><strong>Recogida:</strong> ${order.pickupAddress}</div>
        <div><strong>Entrega:</strong> ${order.dropoffAddress}</div>
      </div>

      ${buildTrackingMapSVG(order)}

      <div class="tracking-steps">${stepsHtml}</div>

      <div class="driver-box">
        <div class="driver-info">
          <div class="driver-avatar">${order.driver.initials}</div>
          <div>
            <div class="driver-name">${order.driver.name}</div>
            <div class="driver-plate">${order.driver.plate}</div>
          </div>
        </div>
        <span style="font-size:12px;font-weight:800;color:#0F2942;">En vivo</span>
      </div>

      <div class="delivery-pin-box ${isDelivered ? 'verified' : ''}">
        <div class="pin-texts">
          <strong>${isDelivered ? '✓ Entrega confirmada con código' : 'Código de entrega para el motocarro'}</strong>
          <span>${isDelivered ? 'El conductor validó tu pedido completo.' : 'Dáselo al conductor solo cuando recibas tu pedido completo.'}</span>
        </div>
        <div class="pin-digits">${isDelivered ? `✓ ${order.deliveryCode}` : order.deliveryCode}</div>
      </div>

      ${
        !isDelivered
          ? `<button class="sim-btn" data-advance="${order.id}" type="button">Simular avance del motocarro →</button>`
          : ''
      }
    `;
    ordersList.appendChild(el);
  });

  ordersList.querySelectorAll('[data-advance]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const target = state.orders.find((o) => o.id === btn.dataset.advance);
      if (target && target.step < TRACKING_STEPS.length - 1) {
        target.step += 1;
        if (target.step === TRACKING_STEPS.length - 1) {
          SoundFX.tukargo('¡TuKarGO! Tu pedido ha llegado');
          showToast('🎉 ¡TuKarGO! Tu pedido ha llegado');
        } else {
          SoundFX.motocarro();
          showToast('Motocarro avanzó en la ruta');
        }
        renderOrders();
      }
    });
  });

  ordersBadge.textContent = state.orders.length;
  ordersBadge.classList.toggle('hidden', state.orders.length === 0);
}

function renderSearch(query = '') {
  const allStores = [
    ...STORES_DATA.ferreteria,
    ...STORES_DATA.cielorrasos,
    ...STORES_DATA.electrodomesticos,
    ...STORES_DATA.muebleria
  ];
  const q = query.trim().toLowerCase();
  const filtered = allStores.filter(
    (s) => s.name.toLowerCase().includes(q) || s.items.toLowerCase().includes(q)
  );
  searchResults.innerHTML = '';
  filtered.forEach((s) => searchResults.appendChild(createStoreCard(s)));
}

function switchTab(tabName) {
  document.getElementById('cartBar').classList.add('hidden');
  navItems.forEach((btn) =>
    btn.classList.toggle('active', btn.dataset.tab === tabName)
  );
  tabViews.forEach((view) =>
    view.classList.toggle('active', view.id === `tab-${tabName}`)
  );
  if (tabName === 'search') renderSearch(searchInput.value);
  if (tabName === 'orders') renderOrders();
}

/* Eventos */
catChips.forEach((chip) => {
  chip.addEventListener('click', () => {
    catChips.forEach((c) => {
      c.classList.remove('active');
      c.setAttribute('aria-selected', 'false');
    });
    chip.classList.add('active');
    chip.setAttribute('aria-selected', 'true');
    state.category = chip.dataset.category;
    renderCategory();
  });
});

document.getElementById('backToHomeBtn').addEventListener('click', () => switchTab('home'));
document.getElementById('goToCartBtn').addEventListener('click', openCartView);
document.getElementById('backToStoreBtn').addEventListener('click', () => {
  tabViews.forEach((view) => view.classList.toggle('active', view.id === 'tab-store-detail'));
  updateCartBarAndWeight();
});

document.getElementById('cityTripSelect').addEventListener('change', (e) => {
  const opt = e.target.selectedOptions[0];
  state.tripMode = opt.dataset.mode;
  state.intercityName = opt.dataset.city;

  const otherKmBox = document.getElementById('otherKmBox');
  if (state.tripMode === 'km') {
    otherKmBox.classList.remove('hidden');
    state.otherKm = Number(document.getElementById('otherKmInput').value) || 20;
    document.getElementById('otherKmInput').value = state.otherKm;
    document.getElementById('checkoutDropoffAddr').textContent = `Otro destino (${state.otherKm} km)`;
    document.getElementById('checkoutAddrInput').classList.remove('hidden');
    document.getElementById('checkoutAddrInput').value = '';
    document.getElementById('checkoutAddrInput').placeholder = 'Escribe ciudad y dirección de entrega...';
  } else {
    otherKmBox.classList.add('hidden');
    state.cityBaseFee = Number(e.target.value);
    if (state.tripMode === 'city') {
      document.getElementById('checkoutDropoffAddr').textContent = `Destino en ${state.intercityName}`;
      document.getElementById('checkoutAddrInput').classList.remove('hidden');
      document.getElementById('checkoutAddrInput').value = `Centro, ${state.intercityName}`;
    } else {
      document.getElementById('checkoutDropoffAddr').textContent = state.userAddress;
      document.getElementById('checkoutAddrInput').value = state.userAddress;
      document.getElementById('checkoutAddrInput').classList.add('hidden');
    }
  }
  refreshInvoiceTotals();
});

document.getElementById('otherKmInput').addEventListener('input', (e) => {
  state.otherKm = Math.max(1, Number(e.target.value) || 0);
  refreshInvoiceTotals();
});

document.querySelectorAll('#tipOptions .tip-opt').forEach((btn) => {
  btn.addEventListener('click', () => {
    document.querySelectorAll('#tipOptions .tip-opt').forEach((b) => b.classList.remove('active'));
    btn.classList.add('active');
    state.tipAmount = Number(btn.dataset.tip);
    refreshInvoiceTotals();
  });
});

document.getElementById('toggleEditAddrBtn').addEventListener('click', () => {
  const input = document.getElementById('checkoutAddrInput');
  input.classList.toggle('hidden');
  if (!input.classList.contains('hidden')) input.focus();
});

document.getElementById('checkoutAddrInput').addEventListener('input', (e) => {
  const val = e.target.value.trim();
  if (val) document.getElementById('checkoutDropoffAddr').textContent = val;
});

document.querySelectorAll('#paymentOptions .pay-opt').forEach((btn) => {
  btn.addEventListener('click', () => {
    if (btn.disabled) return;
    document.querySelectorAll('#paymentOptions .pay-opt').forEach((b) => b.classList.remove('active'));
    btn.classList.add('active');
    state.paymentMethod = btn.dataset.pay;
  });
});

document.getElementById('confirmOrderBtn').addEventListener('click', () => {
  if (!activeStore) return;
  const chosen = activeStore.products
    .filter((p) => (cartQuantities[p.id] || 0) > 0)
    .map((p) => `${cartQuantities[p.id]}x ${p.name}`);
  if (chosen.length === 0) return;

  const deliveryAddr = document.getElementById('checkoutDropoffAddr').textContent.trim();
  const totalText = document.getElementById('invoiceTotal').textContent;
  const { totalWeight, hasDelicate, subtotal } = getCartTotals();
  const deliveryFee = calculateDeliveryFee(activeStore.distanceKm, totalWeight);
  const driverBonus = calculateDriverBonus(activeStore.distanceKm, totalWeight);
  const delicateFee = hasDelicate ? DELICATE_SURCHARGE : 0;
  const payToDriver = deliveryFee + driverBonus + delicateFee + state.tipAmount;
  const totalCollected = subtotal + payToDriver;
  const newOrder = {
    id: `ord-${Date.now()}`,
    title: activeStore.name,
    detail: `${chosen.join(', ')} • Total ${totalText} (${state.paymentMethod})`,
    pickupLabel: activeStore.name.split(' ').slice(0, 2).join(' '),
    pickupAddress: `${activeStore.name} — ${activeStore.address}`,
    dropoffLabel: state.intercityName !== 'Cartago' ? state.intercityName : deliveryAddr.split(',')[0].slice(0, 18),
    dropoffAddress: deliveryAddr,
    step: 0,
    deliveryCode: generateDeliveryCode(),
    weightKg: totalWeight,
    delicate: hasDelicate,
    payToDriver,
    totalCollected,
    paymentMethod: state.paymentMethod,
    driver: {
      name: 'Carlos Méndez',
      initials: 'CM',
      plate: 'Motocarro MTC-319 • 4.8 ★'
    }
  };

  state.orders.unshift(newOrder);
  emitOrderToDriver(newOrder);

  renderOrders();
  switchTab('orders');
});

trasteoForm.addEventListener('submit', (e) => {
  e.preventDefault();
  const pickup = document.getElementById('pickupInput').value.trim();
  const dropoff = document.getElementById('dropoffInput').value.trim();
  const weight = Number(document.getElementById('trasteoWeight').value);
  const desc = document.getElementById('trasteoDesc').value.trim();

  if (!pickup || !dropoff || !desc || !weight || weight > MAX_WEIGHT_KG) return;

  openSheet(`
    <div style="text-align:center;padding:8px 0;">
      <div style="width:52px;height:52px;border-radius:50%;background:#ECFDF5;color:#059669;display:grid;place-items:center;margin:0 auto 12px;font-weight:800;font-size:22px;">✓</div>
      <h3 style="font-size:18px;font-weight:800;color:#0F2942;">¡Buscando Motocarro!</h3>
      <p style="font-size:13px;color:#6B7280;margin-top:6px;">
        <strong>Carga (${weight} kg):</strong> ${desc}<br/>
        <strong>Recogida:</strong> ${pickup}<br/>
        <strong>Entrega:</strong> ${dropoff}
      </p>
      <button class="cta-btn" id="goOrdersBtn" style="margin-top:16px;">Ver trazabilidad en Órdenes</button>
    </div>
  `);

  const trasteoOrder = {
    id: `ord-${Date.now()}`,
    title: `Trasteo (${weight} kg)`,
    detail: desc,
    pickupLabel: 'Recogida',
    pickupAddress: pickup,
    dropoffLabel: 'Entrega',
    dropoffAddress: dropoff,
    step: 0,
    deliveryCode: generateDeliveryCode(),
    weightKg: weight,
    delicate: false,
    payToDriver: 27000 + (weight > 150 ? 8000 : 0),
    paymentMethod: 'Efectivo contraentrega',
    driver: {
      name: 'Buscando motocarro...',
      initials: 'TK',
      plate: 'Enlazando conductor cercano'
    }
  };
  state.orders.unshift(trasteoOrder);
  emitOrderToDriver(trasteoOrder);
  renderOrders();

  document.getElementById('goOrdersBtn').addEventListener('click', () => {
    closeSheet();
    trasteoForm.reset();
    switchTab('orders');
  });
});

document.getElementById('closeLightboxBtn').addEventListener('click', () => {
  imageLightbox.classList.add('hidden');
});
imageLightbox.addEventListener('click', (e) => {
  if (e.target === imageLightbox) imageLightbox.classList.add('hidden');
});

navItems.forEach((btn) =>
  btn.addEventListener('click', () => switchTab(btn.dataset.tab))
);
searchInput.addEventListener('input', (e) => renderSearch(e.target.value));
modalBackdrop.addEventListener('click', (e) => {
  if (e.target === modalBackdrop) closeSheet();
});

const authScreen = document.getElementById('authScreen');
const mainAppShell = document.getElementById('mainAppShell');
const tabLoginBtn = document.getElementById('tabLoginBtn');
const tabRegisterBtn = document.getElementById('tabRegisterBtn');
const loginForm = document.getElementById('loginForm');
const registerForm = document.getElementById('registerForm');

function enterApp() {
  syncAddressLabels();
  authScreen.classList.add('hidden');
  mainAppShell.classList.remove('hidden');
  switchTab('home');
  SoundFX.tukargo('¡TuKarGO!');
}

tabLoginBtn.addEventListener('click', () => {
  tabLoginBtn.classList.add('active');
  tabRegisterBtn.classList.remove('active');
  loginForm.classList.remove('hidden');
  registerForm.classList.add('hidden');
});

tabRegisterBtn.addEventListener('click', () => {
  tabRegisterBtn.classList.add('active');
  tabLoginBtn.classList.remove('active');
  registerForm.classList.remove('hidden');
  loginForm.classList.add('hidden');
});

loginForm.addEventListener('submit', (e) => {
  e.preventDefault();
  enterApp();
});

document.getElementById('quickDemoBtn').addEventListener('click', enterApp);

registerForm.addEventListener('submit', (e) => {
  e.preventDefault();
  const pass = document.getElementById('regPass').value;
  const passConfirm = document.getElementById('regPassConfirm').value;
  if (pass !== passConfirm) {
    openSheet(`
      <div style="text-align:center;padding:8px 0;">
        <h3 style="font-size:17px;font-weight:800;color:#DC2626;">Las contraseñas no coinciden</h3>
        <p style="font-size:13px;color:#6B7280;margin-top:6px;">Verifica que ambas contraseñas sean iguales para crear tu cuenta en TuKarGO.</p>
        <button class="cta-btn" id="closePassErr" style="margin-top:14px;">Corregir</button>
      </div>
    `);
    document.getElementById('closePassErr').addEventListener('click', closeSheet);
    return;
  }

  const city = document.getElementById('regCity').value;
  const addr = document.getElementById('regAddress').value.trim();
  state.user = {
    name: document.getElementById('regName').value.trim(),
    phone: document.getElementById('regPhone').value.trim(),
    email: document.getElementById('regEmail').value.trim(),
    city
  };
  state.userAddress = `${addr}, ${city}`;
  enterApp();
});

document.getElementById('logoutBtn').addEventListener('click', () => {
  SoundFX.tap();
  mainAppShell.classList.add('hidden');
  authScreen.classList.remove('hidden');
});

/* ===== MOTOR DE SONIDOS (Web Audio API) E INTERACCIONES ===== */
const SoundFX = (() => {
  let ctx = null;
  let enabled = true;

  function getCtx() {
    if (!ctx) {
      const AudioCtx = window.AudioContext || window.webkitAudioContext;
      if (AudioCtx) ctx = new AudioCtx();
    }
    if (ctx && ctx.state === 'suspended') ctx.resume();
    return ctx;
  }

  function tone(freq, duration, type = 'triangle', gainVal = 0.25, delay = 0) {
    if (!enabled) return;
    const c = getCtx();
    if (!c) return;
    const osc = c.createOscillator();
    const gain = c.createGain();
    osc.type = type;
    osc.frequency.setValueAtTime(freq, c.currentTime + delay);
    gain.gain.setValueAtTime(0.001, c.currentTime + delay);
    gain.gain.linearRampToValueAtTime(gainVal, c.currentTime + delay + 0.015);
    gain.gain.exponentialRampToValueAtTime(0.001, c.currentTime + delay + duration);
    osc.connect(gain);
    gain.connect(c.destination);
    osc.start(c.currentTime + delay);
    osc.stop(c.currentTime + delay + duration);
  }

  return {
    toggle() {
      enabled = !enabled;
      if (enabled) this.tukargo('¡TuKarGO!');
      else if ('speechSynthesis' in window) window.speechSynthesis.cancel();
      return enabled;
    },
    isEnabled: () => enabled,
    tap: () => tone(560, 0.06, 'sine', 0.18),
    add: () => {
      tone(587, 0.07, 'triangle', 0.25, 0);
      tone(880, 0.11, 'triangle', 0.25, 0.05);
    },
    remove: () => tone(360, 0.08, 'sine', 0.2, 0),
    success: () => {
      tone(523.25, 0.1, 'triangle', 0.28, 0);
      tone(659.25, 0.1, 'triangle', 0.28, 0.09);
      tone(783.99, 0.2, 'triangle', 0.3, 0.18);
    },
    motocarro: () => {
      tone(440, 0.09, 'sawtooth', 0.14, 0);
      tone(554.37, 0.12, 'sawtooth', 0.14, 0.12);
    },
    error: () => {
      tone(220, 0.12, 'square', 0.15, 0);
      tone(175, 0.16, 'square', 0.15, 0.12);
    },
    tukargo: (phrase = 'TuKarGO') => {
      if (!enabled) return;
      // Jingle característico de 3 notas ("Tu - Kar - GO!")
      tone(523.25, 0.11, 'triangle', 0.32, 0);
      tone(659.25, 0.11, 'triangle', 0.32, 0.11);
      tone(1046.5, 0.28, 'triangle', 0.36, 0.22);
      tone(1046.5, 0.28, 'sine', 0.22, 0.22);

      if ('speechSynthesis' in window) {
        try {
          if (window.speechSynthesis.speaking) {
            window.speechSynthesis.cancel();
          }
          const utter = new SpeechSynthesisUtterance(phrase);
          const voices = window.speechSynthesis.getVoices();
          const esVoice =
            voices.find((v) => v.lang === 'es-CO') ||
            voices.find((v) => v.lang.startsWith('es'));
          if (esVoice) utter.voice = esVoice;
          utter.lang = 'es-CO';
          utter.volume = 1.0;
          utter.rate = 1.0;
          utter.pitch = 1.1;
          window.speechSynthesis.speak(utter);
        } catch (err) {
          console.warn('SpeechSynthesis no disponible:', err);
        }
      }
    }
  };
})();

let toastTimer = null;
function showToast(msg) {
  const pill = document.getElementById('toastPill');
  if (!pill) return;
  pill.textContent = msg;
  pill.classList.remove('hidden');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => pill.classList.add('hidden'), 2200);
}

function pulseCartBar() {
  const bar = document.getElementById('cartBar');
  if (!bar) return;
  bar.classList.remove('pop-anim');
  void bar.offsetWidth;
  bar.classList.add('pop-anim');
}

document.getElementById('soundToggleBtn').addEventListener('click', () => {
  const on = SoundFX.toggle();
  document.getElementById('soundIcon').textContent = on ? '🔊' : '🔇';
  showToast(on ? 'Sonidos activados' : 'Sonidos silenciados');
});

document.getElementById('notifBtn').addEventListener('click', () => {
  SoundFX.tap();
  document.getElementById('notifDot').classList.add('hidden');
  openSheet(`
    <h3 style="font-size:17px;font-weight:800;color:#0F2942;">Notificaciones</h3>
    <div style="margin-top:12px;display:flex;flex-direction:column;gap:10px;">
      <div style="padding:10px 12px;border-radius:12px;background:#ECFDF5;border:1px solid #A7F3D0;">
        <strong style="font-size:13px;color:#065F46;">Motocarro MTC-482 en camino</strong>
        <p style="font-size:12px;color:#047857;margin-top:2px;">Jhonatan Ruiz está recogiendo tu pedido en Ferretería El Constructor.</p>
      </div>
      <div style="padding:10px 12px;border-radius:12px;background:#F7F8FA;">
        <strong style="font-size:13px;color:#0F2942;">Bienvenido a TuKarGO</strong>
        <p style="font-size:12px;color:#6B7280;margin-top:2px;">Envíos hasta 550 kg en Cartago y el Norte del Valle.</p>
      </div>
    </div>
    <button class="cta-btn" id="closeNotifSheet" style="margin-top:14px;height:46px;">Cerrar</button>
  `);
  document.getElementById('closeNotifSheet').addEventListener('click', () => {
    SoundFX.tap();
    closeSheet();
  });
});

document.getElementById('locationBtn').addEventListener('click', () => {
  SoundFX.tap();
  openSheet(`
    <h3 style="font-size:17px;font-weight:800;color:#0F2942;">Cambiar dirección de entrega</h3>
    <div class="input-box" style="margin-top:12px;">
      <input type="text" id="quickAddrInput" value="${state.userAddress}" placeholder="Escribe tu dirección..." />
    </div>
    <button class="cta-btn" id="saveQuickAddrBtn" style="margin-top:14px;height:48px;">Guardar dirección</button>
  `);
  document.getElementById('saveQuickAddrBtn').addEventListener('click', () => {
    const val = document.getElementById('quickAddrInput').value.trim();
    if (val) {
      state.userAddress = val;
      syncAddressLabels();
      SoundFX.success();
      showToast('Dirección actualizada');
    }
    closeSheet();
  });
});

// Hook global de sonidos e interacciones en clics dinámicos
document.addEventListener('click', (e) => {
  const btn = e.target.closest('button');
  if (!btn) return;
  if (btn.classList.contains('plus')) {
    SoundFX.add();
    pulseCartBar();
  } else if (btn.classList.contains('minus')) {
    SoundFX.remove();
  } else if (btn.id === 'confirmOrderBtn') {
    SoundFX.success();
  } else if (
    btn.classList.contains('cat-chip') ||
    btn.classList.contains('nav-item') ||
    btn.classList.contains('pay-opt') ||
    btn.classList.contains('tip-opt') ||
    btn.classList.contains('auth-tab') ||
    btn.classList.contains('back-btn')
  ) {
    SoundFX.tap();
  }
});

const clientSyncChannel = typeof BroadcastChannel !== 'undefined' ? new BroadcastChannel('tukargo_sync') : null;

function emitOrderToDriver(order) {
  const payload = { type: 'NEW_ORDER_FOR_DRIVER', order };
  try {
    const pending = JSON.parse(localStorage.getItem('tukargo_pending_orders') || '[]');
    pending.unshift(order);
    localStorage.setItem('tukargo_pending_orders', JSON.stringify(pending.slice(0, 10)));
  } catch (_) {}
  if (clientSyncChannel) clientSyncChannel.postMessage(payload);
  localStorage.setItem('tukargo_new_order', JSON.stringify({ ...payload, ts: Date.now() }));
}

function handleDriverSyncUpdate(msg) {
  if (!msg || msg.type !== 'ORDER_STEP_UPDATE') return;
  const target = state.orders.find((o) => o.id === msg.orderId);
  if (!target) return;
  target.step = msg.step;
  if (msg.driver) {
    target.driver = {
      name: msg.driver.name,
      initials: msg.driver.initials,
      plate: `Motocarro ${msg.driver.plate} • 4.9 ★`
    };
  }
  if (msg.step === TRACKING_STEPS.length - 1) {
    SoundFX.tukargo('¡TuKarGO! Tu pedido ha llegado');
    showToast('🎉 ¡TuKarGO! Tu pedido ha llegado');
  } else {
    SoundFX.motocarro();
    showToast('Motocarro actualizó tu pedido');
  }
  renderOrders();
}

if (clientSyncChannel) {
  clientSyncChannel.onmessage = (e) => handleDriverSyncUpdate(e.data);
}
window.addEventListener('storage', (e) => {
  if (e.key === 'tukargo_last_event' && e.newValue) {
    try { handleDriverSyncUpdate(JSON.parse(e.newValue)); } catch (_) {}
  }
});

function loadCustomStoresAndProducts() {
  try {
    const customStores = JSON.parse(localStorage.getItem('tukargo_custom_stores') || '[]');
    customStores.forEach((st) => {
      const cat = STORES_DATA[st.category];
      if (cat && !cat.some((x) => x.id === st.id)) {
        cat.unshift(st);
      }
    });

    const customProds = JSON.parse(localStorage.getItem('tukargo_custom_products') || '[]');
    customProds.forEach((prod) => {
      Object.values(STORES_DATA).forEach((catList) => {
        catList.forEach((store) => {
          if (store.id === prod.storeId || store.name === prod.storeName) {
            if (!store.products.some((p) => p.id === prod.id)) {
              store.products.unshift(prod);
            }
          }
        });
      });
    });
  } catch (_) {}
}

loadCustomStoresAndProducts();
syncAddressLabels();
renderCategory();
renderOrders();
