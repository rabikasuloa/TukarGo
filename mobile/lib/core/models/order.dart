enum OrderKind { hardware, furniture, move }

/// Estados de un pedido. El valor `wire` es el que viaja por el API y lo
/// comparten la app Cliente y la app Motocarrero.
enum OrderStatus {
  published('published', 'Buscando motocarro'),
  accepted('accepted', 'Motocarro asignado'),
  pickingUp('picking_up', 'Recogiendo el pedido'),
  inTransit('in_transit', 'En camino a la entrega'),
  delivered('delivered', 'Entregado'),
  cancelled('cancelled', 'Cancelado');

  const OrderStatus(this.wire, this.label);

  final String wire;
  final String label;

  static OrderStatus fromWire(String s) =>
      values.firstWhere((e) => e.wire == s, orElse: () => published);

  OrderStatus? get next => switch (this) {
        OrderStatus.published => OrderStatus.accepted,
        OrderStatus.accepted => OrderStatus.pickingUp,
        OrderStatus.pickingUp => OrderStatus.inTransit,
        OrderStatus.inTransit => OrderStatus.delivered,
        _ => null,
      };

  bool get isActive =>
      this != OrderStatus.delivered && this != OrderStatus.cancelled;
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.qty,
    required this.weightKg,
    required this.unitPrice,
  });

  final String productId;
  final String name;
  final int qty;
  final double weightKg;
  final int unitPrice;

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productId: j['product_id'] as String,
        name: j['name'] as String,
        qty: (j['qty'] as num).toInt(),
        weightKg: (j['weight_kg'] as num).toDouble(),
        unitPrice: (j['unit_price'] as num).round(),
      );

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'name': name,
        'qty': qty,
        'weight_kg': weightKg,
        'unit_price': unitPrice,
      };
}

class Driver {
  const Driver({required this.name, required this.plate});

  final String name;
  final String plate;

  factory Driver.fromJson(Map<String, dynamic> j) =>
      Driver(name: j['name'] as String, plate: (j['plate'] ?? '') as String);

  Map<String, dynamic> toJson() => {'name': name, 'plate': plate};
}

class Order {
  const Order({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.kind,
    required this.items,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.weightKg,
    required this.description,
    required this.paymentMethod,
    required this.tip,
    required this.subtotal,
    required this.deliveryFee,
    required this.handlingFee,
    required this.total,
    required this.status,
    required this.createdAt,
    this.storeName,
    this.driver,
    this.deliveryCode,
  });

  final String id;
  final String userId;
  final String customerName;
  final String customerPhone;
  final OrderKind kind;
  final String? storeName;
  final List<OrderItem> items;
  final String pickupAddress;
  final String dropoffAddress;
  final double weightKg;
  final String description;
  final String paymentMethod;
  final int tip;
  final int subtotal;
  final int deliveryFee;
  final int handlingFee;
  final int total;
  final OrderStatus status;
  final Driver? driver;

  /// Código de 4 dígitos que solo conoce el cliente (el API no lo envía a los motocarreros).
  final String? deliveryCode;
  final DateTime createdAt;

  String get title => storeName ?? 'Trasteo';

  bool get isCash => paymentMethod.toLowerCase().contains('efectivo');

  /// Lo que gana el motocarrero: todo menos el valor de los productos.
  int get driverPay => total - subtotal;

  /// Lo que cobra al cliente en la puerta (solo si paga en efectivo).
  int get cashToCollect => isCash ? total : 0;

  /// Lo que debe girar a la tienda por los productos que cobró en efectivo.
  int get owedToStore => isCash ? subtotal : 0;

  String get summary {
    if (items.isEmpty) return description;
    return items.map((i) => '${i.qty} x ${i.name}').join(', ');
  }

  Order copyWith({
    OrderStatus? status,
    Driver? driver,
    String? id,
    String? deliveryCode,
  }) =>
      Order(
        id: id ?? this.id,
        userId: userId,
        customerName: customerName,
        customerPhone: customerPhone,
        kind: kind,
        storeName: storeName,
        items: items,
        pickupAddress: pickupAddress,
        dropoffAddress: dropoffAddress,
        weightKg: weightKg,
        description: description,
        paymentMethod: paymentMethod,
        tip: tip,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        handlingFee: handlingFee,
        total: total,
        status: status ?? this.status,
        driver: driver ?? this.driver,
        deliveryCode: deliveryCode ?? this.deliveryCode,
        createdAt: createdAt,
      );

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as String,
        userId: j['user_id'] as String,
        customerName: (j['customer_name'] ?? '') as String,
        customerPhone: (j['customer_phone'] ?? '') as String,
        kind: OrderKind.values.byName(j['kind'] as String),
        storeName: j['store_name'] as String?,
        items: ((j['items'] ?? []) as List)
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        pickupAddress: j['pickup_address'] as String,
        dropoffAddress: j['dropoff_address'] as String,
        weightKg: (j['weight_kg'] as num).toDouble(),
        description: (j['description'] ?? '') as String,
        paymentMethod: (j['payment_method'] ?? '') as String,
        tip: (j['tip'] as num).round(),
        subtotal: (j['subtotal'] as num).round(),
        deliveryFee: (j['delivery_fee'] as num).round(),
        handlingFee: (j['handling_fee'] as num).round(),
        total: (j['total'] as num).round(),
        status: OrderStatus.fromWire(j['status'] as String),
        driver: j['driver'] == null
            ? null
            : Driver.fromJson(j['driver'] as Map<String, dynamic>),
        deliveryCode: j['delivery_code'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'kind': kind.name,
        'store_name': storeName,
        'items': items.map((e) => e.toJson()).toList(),
        'pickup_address': pickupAddress,
        'dropoff_address': dropoffAddress,
        'weight_kg': weightKg,
        'description': description,
        'payment_method': paymentMethod,
        'tip': tip,
        'subtotal': subtotal,
        'delivery_fee': deliveryFee,
        'handling_fee': handlingFee,
        'total': total,
        'status': status.wire,
        'driver': driver?.toJson(),
        'created_at': createdAt.toUtc().toIso8601String(),
      };
}
