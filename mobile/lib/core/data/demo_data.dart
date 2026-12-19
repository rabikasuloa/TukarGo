import '../models/order.dart';

/// Código de entrega fijo del modo demostración (sin API). Permite que el
/// pedido de un celular se cierre en el otro leyendo el código en voz alta.
const String demoDeliveryCode = '4829';

/// Solicitudes de ejemplo para la bandeja del motocarrero cuando no hay API.
/// Nombres, direcciones y precios son de muestra (ver docs/ESCENARIO_DEMO.md).
List<Order> demoRequests() {
  final now = DateTime.now();
  Order build({
    required String id,
    required String customer,
    required String phone,
    required OrderKind kind,
    String? store,
    List<OrderItem> items = const [],
    required String pickup,
    required String dropoff,
    required double weight,
    String description = '',
    required String payment,
    int tip = 0,
    required int subtotal,
    required int delivery,
    int handling = 0,
    required int minutesAgo,
  }) =>
      Order(
        id: id,
        userId: phone,
        customerName: customer,
        customerPhone: phone,
        kind: kind,
        storeName: store,
        items: items,
        pickupAddress: pickup,
        dropoffAddress: dropoff,
        weightKg: weight,
        description: description,
        paymentMethod: payment,
        tip: tip,
        subtotal: subtotal,
        deliveryFee: delivery,
        handlingFee: handling,
        total: subtotal + delivery + handling + tip,
        status: OrderStatus.published,
        deliveryCode: demoDeliveryCode,
        createdAt: now.subtract(Duration(minutes: minutesAgo)),
      );

  return [
    build(
      id: 'demo-0001',
      customer: 'Carlos Pérez',
      phone: '3105550101',
      kind: OrderKind.hardware,
      store: 'Ferretería El Constructor',
      items: const [
        OrderItem(productId: 'p1', name: 'Cemento Gris 50 kg', qty: 4, weightKg: 50, unitPrice: 32500),
        OrderItem(productId: 'p3', name: 'Varilla Corrugada 3/8" x 6m', qty: 2, weightKg: 7, unitPrice: 24000),
        OrderItem(productId: 'p4', name: 'Pintura Vinilo Blanco 5 Gal', qty: 1, weightKg: 24, unitPrice: 145000),
      ],
      pickup: 'Cra 5 # 12-40, Centro, Cartago',
      dropoff: 'Calle 12 # 5-30, Alfonso López, Cartago',
      weight: 238,
      payment: 'Nequi',
      tip: 5000,
      subtotal: 323000,
      delivery: 33000,
      handling: 8000,
      minutesAgo: 1,
    ),
    build(
      id: 'demo-0002',
      customer: 'María Gómez',
      phone: '3105550102',
      kind: OrderKind.hardware,
      store: 'Depósito y Ferretería La 14',
      items: const [
        OrderItem(productId: 'p9', name: 'Teja Zinc Ondulada 3.05m', qty: 6, weightKg: 12, unitPrice: 42000),
        OrderItem(productId: 'p8', name: 'Arena de Río Lavada', qty: 2, weightKg: 40, unitPrice: 9500),
      ],
      pickup: 'Calle 14 # 8-22, Cartago',
      dropoff: 'Carrera 8 # 31-10, Zaragoza, Cartago',
      weight: 152,
      payment: 'Efectivo contraentrega',
      subtotal: 271000,
      delivery: 37420,
      minutesAgo: 12,
    ),
    build(
      id: 'demo-0003',
      customer: 'José Ríos',
      phone: '3105550103',
      kind: OrderKind.move,
      pickup: 'Carrera 6 # 9-14, Centro, Cartago',
      dropoff: 'Calle 25 # 4-40, Santa Ana, Cartago',
      weight: 120,
      description: 'Lavadora, mesa de comedor con 4 sillas y un televisor',
      payment: 'Efectivo contraentrega',
      tip: 5000,
      subtotal: 0,
      delivery: 33000,
      minutesAgo: 6,
    ),
    build(
      id: 'demo-0004',
      customer: 'Luz Marina Ospina',
      phone: '3105550104',
      kind: OrderKind.furniture,
      store: 'Muebles del Valle',
      items: const [
        OrderItem(productId: 'pm3', name: 'Colchón Semidoble Ortopédico', qty: 1, weightKg: 30, unitPrice: 520000),
      ],
      pickup: 'Av. Bolívar # 15-10, Cartago',
      dropoff: 'Calle 16 # 2-25, Centro, Cartago',
      weight: 30,
      payment: 'Nequi',
      subtotal: 520000,
      delivery: 25340,
      minutesAgo: 3,
    ),
  ];
}
